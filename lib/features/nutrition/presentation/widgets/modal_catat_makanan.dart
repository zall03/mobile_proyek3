import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/hpk.dart';
import '../../../../injection_container.dart';
import '../../../recipe/domain/entities/recipe.dart';
import '../../../recipe/domain/usecases/recipe_usecases.dart';
import '../../../stock/domain/entities/ingredient.dart';
import '../../../stock/domain/usecases/get_ingredients_usecase.dart';
import '../../domain/entities/food_log.dart';
import '../../domain/utils/nutrition_helpers.dart';
import '../cubit/nutrition_cubit.dart';
import '../cubit/nutrition_state.dart';

enum _NutritionFillMethod { manual, bahan, resep }

class ModalCatatMakanan extends StatefulWidget {
  final NutritionCubit cubit;
  final FoodLog? existingLog;
  final DateTime today;
  final DateTime? minDate;
  final String? minDateErrorText;

  const ModalCatatMakanan({
    super.key,
    required this.cubit,
    this.existingLog,
    required this.today,
    this.minDate,
    this.minDateErrorText,
  });

  static Future<bool?> show(
    BuildContext context, {
    required NutritionCubit cubit,
    FoodLog? existingLog,
    required DateTime today,
    DateTime? minDate,
    String? minDateErrorText,
  }) {
    return showDialog<bool>(
      context: context,
      barrierDismissible: true,
      barrierColor: Colors.black.withValues(alpha: 0.45),
      builder: (_) => ModalCatatMakanan(
        cubit: cubit,
        existingLog: existingLog,
        today: today,
        minDate: minDate,
        minDateErrorText: minDateErrorText,
      ),
    );
  }

  @override
  State<ModalCatatMakanan> createState() => _ModalCatatMakananState();
}

class _ModalCatatMakananState extends State<ModalCatatMakanan> {
  late final TextEditingController _namaCtrl;
  late final TextEditingController _porsiCtrl;
  late final TextEditingController _kaloriCtrl;
  late final TextEditingController _proteinCtrl;
  late final TextEditingController _karboCtrl;
  late final TextEditingController _lemakCtrl;
  late final TextEditingController _seratCtrl;
  late final TextEditingController _gramBahanCtrl;
  late final TextEditingController _cariBahanCtrl;

  late DateTime _tanggalKonsumsi;
  late String _waktuMakan;
  late List<String> _waktuMakanChoices;
  _NutritionFillMethod _fillMethod = _NutritionFillMethod.manual;

  List<Ingredient> _allIngredients = [];
  List<Recipe> _allRecipes = [];
  bool _loadingCatalog = false;
  Ingredient? _pickedIngredient;
  final List<IngredientGramInput> _selectedIngredients = [];
  Recipe? _selectedRecipe;

  String? _validationError;
  String? _submitError;
  bool _submitting = false;

  bool get _isEditing => widget.existingLog != null;

  @override
  void initState() {
    super.initState();
    final log = widget.existingLog;
    _namaCtrl = TextEditingController(text: log?.namaMakanan ?? '');
    _porsiCtrl = TextEditingController(
      text: log != null ? _fmtNum(log.porsi) : '1',
    );
    _kaloriCtrl = TextEditingController(
      text: log?.kaloriKcal != null ? _fmtNum(log!.kaloriKcal!) : '',
    );
    _proteinCtrl = TextEditingController(
      text: log?.proteinG != null ? _fmtNum(log!.proteinG!) : '',
    );
    _karboCtrl = TextEditingController(
      text: log?.karbohidratG != null ? _fmtNum(log!.karbohidratG!) : '',
    );
    _lemakCtrl = TextEditingController(
      text: log?.lemakG != null ? _fmtNum(log!.lemakG!) : '',
    );
    _seratCtrl = TextEditingController(
      text: log?.seratG != null ? _fmtNum(log!.seratG!) : '',
    );
    _gramBahanCtrl = TextEditingController(text: '100');
    _cariBahanCtrl = TextEditingController();

    _tanggalKonsumsi = dateOnly(log?.tanggalKonsumsi ?? widget.today);
    final initialWaktu = log?.waktuMakan ?? 'Sarapan';
    _waktuMakanChoices = [
      ...kWaktuMakanOptions,
      if (!kWaktuMakanOptions.contains(initialWaktu)) initialWaktu,
    ];
    _waktuMakan = initialWaktu;
  }

  @override
  void dispose() {
    _namaCtrl.dispose();
    _porsiCtrl.dispose();
    _kaloriCtrl.dispose();
    _proteinCtrl.dispose();
    _karboCtrl.dispose();
    _lemakCtrl.dispose();
    _seratCtrl.dispose();
    _gramBahanCtrl.dispose();
    _cariBahanCtrl.dispose();
    super.dispose();
  }

  Future<void> _ensureCatalogLoaded() async {
    if (_loadingCatalog ||
        (_allIngredients.isNotEmpty && _allRecipes.isNotEmpty)) {
      return;
    }
    setState(() => _loadingCatalog = true);
    try {
      if (sl.isRegistered<GetIngredientsUsecase>()) {
        final ingRes = await sl<GetIngredientsUsecase>()();
        ingRes.fold((_) {}, (list) => _allIngredients = list);
      }
      if (sl.isRegistered<GetRecipesUsecase>()) {
        final recRes = await sl<GetRecipesUsecase>()();
        recRes.fold((_) {}, (list) => _allRecipes = list);
      }
    } catch (_) {}
    if (mounted) {
      setState(() => _loadingCatalog = false);
    }
  }

  void _onSwitchFillMethod(_NutritionFillMethod method) {
    setState(() {
      _fillMethod = method;
      _validationError = null;
    });
    if (method != _NutritionFillMethod.manual) {
      _ensureCatalogLoaded();
    }
  }

  void _addIngredientPortion() {
    final ing = _pickedIngredient;
    if (ing == null) {
      setState(() => _validationError = 'Pilih bahan terlebih dahulu.');
      return;
    }
    final grams = _parseNumber(_gramBahanCtrl.text);
    if (grams == null || grams <= 0) {
      setState(() => _validationError = 'Isi berat bahan dalam gram (> 0).');
      return;
    }
    setState(() {
      _validationError = null;
      _selectedIngredients.add(
        IngredientGramInput(ingredient: ing, grams: grams),
      );
      if (_namaCtrl.text.trim().isEmpty) {
        _namaCtrl.text = ing.name;
      }
      _applyCalculatedMacros(calculateFromIngredients(_selectedIngredients));
    });
  }

  void _removeIngredientAt(int index) {
    setState(() {
      _selectedIngredients.removeAt(index);
      if (_selectedIngredients.isEmpty) {
        _kaloriCtrl.clear();
        _proteinCtrl.clear();
        _karboCtrl.clear();
        _lemakCtrl.clear();
      } else {
        _applyCalculatedMacros(calculateFromIngredients(_selectedIngredients));
      }
    });
  }

  void _onPickRecipe(Recipe? recipe) {
    setState(() {
      _selectedRecipe = recipe;
      _validationError = null;
    });
    if (recipe == null) return;
    final porsi = _parseNumber(_porsiCtrl.text) ?? 1.0;
    final calc = calculateFromRecipe(recipe, _allIngredients, porsi);
    setState(() {
      if (_namaCtrl.text.trim().isEmpty) {
        _namaCtrl.text = recipe.name;
      }
      _applyCalculatedMacros(calc);
    });
  }

  void _applyCalculatedMacros(MacroInputValues values) {
    _kaloriCtrl.text = _fmtNum(values.kalori);
    _proteinCtrl.text = _fmtNum(values.protein);
    _karboCtrl.text = _fmtNum(values.karbohidrat);
    _lemakCtrl.text = _fmtNum(values.lemak);
    if (values.serat != null) {
      _seratCtrl.text = _fmtNum(values.serat!);
    }
  }

  Future<void> _pickDate() async {
    final minD = widget.minDate != null
        ? dateOnly(widget.minDate!)
        : DateTime(widget.today.year - 5, 1, 1);
    final maxD = dateOnly(widget.today);
    final initial = _tanggalKonsumsi.isBefore(minD)
        ? minD
        : (_tanggalKonsumsi.isAfter(maxD) ? maxD : _tanggalKonsumsi);

    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: minD,
      lastDate: maxD,
    );
    if (picked != null && mounted) {
      setState(() {
        _tanggalKonsumsi = dateOnly(picked);
        _validationError = null;
      });
    }
  }

  Future<void> _submit() async {
    setState(() {
      _validationError = null;
      _submitError = null;
    });

    final nama = _namaCtrl.text.trim();
    if (nama.isEmpty) {
      setState(() => _validationError = 'Nama makanan wajib diisi.');
      return;
    }
    if (nama.runes.length > 120) {
      setState(
        () => _validationError = 'Nama makanan maksimal 120 karakter.',
      );
      return;
    }

    final today = dateOnly(widget.today);
    if (_tanggalKonsumsi.isAfter(today)) {
      setState(() => _validationError = 'Tanggal tidak boleh di masa depan.');
      return;
    }
    if (widget.minDate != null &&
        _tanggalKonsumsi.isBefore(dateOnly(widget.minDate!))) {
      setState(
        () => _validationError =
            widget.minDateErrorText ?? 'Tanggal sebelum batas awal subjek.',
      );
      return;
    }

    final porsi = _parseNumber(_porsiCtrl.text);
    if (porsi == null || porsi <= 0) {
      setState(() => _validationError = 'Porsi harus lebih dari nol.');
      return;
    }

    final (kalori, kalErr) = _parseOptionalMacro(_kaloriCtrl.text);
    final (protein, proErr) = _parseOptionalMacro(_proteinCtrl.text);
    final (karbo, karErr) = _parseOptionalMacro(_karboCtrl.text);
    final (lemak, lemErr) = _parseOptionalMacro(_lemakCtrl.text);
    final (serat, serErr) = _parseOptionalMacro(_seratCtrl.text);

    if (kalErr || proErr || karErr || lemErr || serErr) {
      setState(() => _validationError = 'Nilai gizi tidak boleh negatif.');
      return;
    }

    if ((kalori != null && kalori > 5000) ||
        (protein != null && protein > 500) ||
        (karbo != null && karbo > 1000) ||
        (lemak != null && lemak > 500) ||
        (serat != null && serat > 200)) {
      final confirmed = await _confirmLargeValue();
      if (!confirmed || !mounted) return;
    }

    setState(() => _submitting = true);

    final sumber = switch (_fillMethod) {
      _NutritionFillMethod.bahan => 'bahan',
      _NutritionFillMethod.resep => 'resep_ai',
      _NutritionFillMethod.manual => widget.existingLog?.sumber ?? 'manual',
    };

    final bool ok;
    if (_isEditing) {
      ok = await widget.cubit.updateLog(
        id: widget.existingLog!.id,
        namaMakanan: nama,
        tanggalKonsumsi: _tanggalKonsumsi,
        waktuMakan: _waktuMakan,
        porsi: porsi,
        kaloriKcal: kalori,
        proteinG: protein,
        karbohidratG: karbo,
        lemakG: lemak,
        seratG: serat,
      );
    } else {
      ok = await widget.cubit.createLog(
        namaMakanan: nama,
        tanggalKonsumsi: _tanggalKonsumsi,
        waktuMakan: _waktuMakan,
        porsi: porsi,
        kaloriKcal: kalori,
        proteinG: protein,
        karbohidratG: karbo,
        lemakG: lemak,
        seratG: serat,
        sumber: sumber,
        resepId: _selectedRecipe?.id,
      );
    }

    if (!mounted) return;

    if (ok) {
      Navigator.of(context).pop(true);
    } else {
      final current = widget.cubit.state;
      String errMsg = 'Gagal menyimpan catatan. Silakan coba lagi.';
      if (current is NutritionLoaded && current.feedbackMessage != null) {
        errMsg = current.feedbackMessage!;
      }
      setState(() {
        _submitting = false;
        _submitError = errMsg;
      });
    }
  }

  Future<bool> _confirmLargeValue() async {
    final res = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(
          'Periksa Nilai Gizi',
          style: GoogleFonts.plusJakartaSans(
            fontSize: 16,
            fontWeight: FontWeight.w700,
            color: AppColors.primaryDeep,
          ),
        ),
        content: Text(
          'Nilai ini tampak besar. Lanjut simpan?',
          style: GoogleFonts.plusJakartaSans(
            fontSize: 13.5,
            color: AppColors.ink,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Periksa Kembali'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primaryDeep,
              foregroundColor: Colors.white,
            ),
            child: const Text('Lanjut Simpan'),
          ),
        ],
      ),
    );
    return res ?? false;
  }

  (double?, bool) _parseOptionalMacro(String raw) {
    final trimmed = raw.trim();
    if (trimmed.isEmpty) return (null, false);
    final normalized = trimmed.replaceAll(',', '.');
    final parsed = double.tryParse(normalized);
    if (parsed == null || parsed < 0) return (null, true);
    return (parsed, false);
  }

  double? _parseNumber(String raw) {
    final trimmed = raw.trim().replaceAll(',', '.');
    if (trimmed.isEmpty) return null;
    return double.tryParse(trimmed);
  }

  String _fmtNum(double v) =>
      v == v.roundToDouble() ? v.toStringAsFixed(0) : v.toStringAsFixed(1);

  @override
  Widget build(BuildContext context) {
    final df = DateFormat('d MMMM yyyy', 'id');

    return Shortcuts(
      shortcuts: <ShortcutActivator, Intent>{
        const SingleActivator(LogicalKeyboardKey.escape): const DismissIntent(),
      },
      child: Actions(
        actions: <Type, Action<Intent>>{
          DismissIntent: CallbackAction<DismissIntent>(
            onInvoke: (_) {
              Navigator.of(context).pop(false);
              return null;
            },
          ),
        },
        child: Dialog(
          backgroundColor: Colors.white,
          surfaceTintColor: Colors.white,
          insetPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 24,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 620),
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          _isEditing
                              ? 'Ubah Catatan Makanan'
                              : 'Catat Makanan',
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 19,
                            fontWeight: FontWeight.w700,
                            color: AppColors.primaryDeep,
                          ),
                        ),
                      ),
                      IconButton(
                        onPressed: _submitting
                            ? null
                            : () => Navigator.of(context).pop(false),
                        tooltip: 'Tutup formulir',
                        constraints: const BoxConstraints(
                          minWidth: 44,
                          minHeight: 44,
                        ),
                        icon: const Icon(
                          Icons.close_rounded,
                          color: AppColors.primaryDeep,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  if (_validationError != null) ...[
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFEF2F2),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: const Color(0xFFFECACA)),
                      ),
                      child: Text(
                        _validationError!,
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w600,
                          color: const Color(0xFFB91C1C),
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),
                  ],
                  if (_submitError != null) ...[
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFEF2F2),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: const Color(0xFFFECACA)),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.error_outline_rounded,
                            size: 18,
                            color: Color(0xFFB91C1C),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              _submitError!,
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 12.5,
                                color: const Color(0xFFB91C1C),
                              ),
                            ),
                          ),
                          TextButton(
                            onPressed: _submitting ? null : _submit,
                            child: const Text('Coba lagi'),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),
                  ],
                  _FieldLabel('Nama makanan *'),
                  const SizedBox(height: 6),
                  TextField(
                    controller: _namaCtrl,
                    maxLength: 120,
                    decoration: _inputDecoration(
                      hint: 'Contoh: Bubur Hati Ayam Bayam',
                    ).copyWith(counterText: ''),
                  ),
                  const SizedBox(height: 14),
                  LayoutBuilder(
                    builder: (context, constraints) {
                      final dateField = Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const _FieldLabel('Tanggal konsumsi *'),
                          const SizedBox(height: 6),
                          InkWell(
                            onTap: _pickDate,
                            borderRadius: BorderRadius.circular(12),
                            child: Container(
                              constraints: const BoxConstraints(minHeight: 46),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 12,
                              ),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(color: AppColors.border),
                              ),
                              child: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Flexible(
                                    child: Text(
                                      df.format(_tanggalKonsumsi),
                                      overflow: TextOverflow.ellipsis,
                                      style: GoogleFonts.plusJakartaSans(
                                        fontSize: 13.5,
                                        color: AppColors.ink,
                                      ),
                                    ),
                                  ),
                                  const Icon(
                                    Icons.calendar_today_rounded,
                                    size: 16,
                                    color: AppColors.primaryDeep,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      );

                      final mealTimeField = Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const _FieldLabel('Waktu makan *'),
                          const SizedBox(height: 6),
                          DropdownButtonFormField<String>(
                            initialValue: _waktuMakan,
                            decoration: _inputDecoration(),
                            items: [
                              for (final opt in _waktuMakanChoices)
                                DropdownMenuItem(
                                  value: opt,
                                  child: Text(
                                    opt,
                                    style: GoogleFonts.plusJakartaSans(
                                      fontSize: 13.5,
                                      color: AppColors.ink,
                                    ),
                                  ),
                                ),
                            ],
                            onChanged: (val) {
                              if (val != null) {
                                setState(() => _waktuMakan = val);
                              }
                            },
                          ),
                        ],
                      );

                      if (constraints.maxWidth < 420) {
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            dateField,
                            const SizedBox(height: 14),
                            mealTimeField,
                          ],
                        );
                      }

                      return Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(child: dateField),
                          const SizedBox(width: 12),
                          Expanded(child: mealTimeField),
                        ],
                      );
                    },
                  ),
                  const SizedBox(height: 14),
                  const _FieldLabel('Jumlah porsi *'),
                  const SizedBox(height: 6),
                  TextField(
                    controller: _porsiCtrl,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    decoration: _inputDecoration(hint: '1'),
                    onChanged: (_) {
                      if (_fillMethod == _NutritionFillMethod.resep &&
                          _selectedRecipe != null) {
                        _onPickRecipe(_selectedRecipe);
                      }
                    },
                  ),
                  const SizedBox(height: 18),
                  const _FieldLabel('Cara mengisi nilai gizi'),
                  const SizedBox(height: 8),
                  _buildFillMethodTabs(),
                  const SizedBox(height: 14),
                  if (_fillMethod == _NutritionFillMethod.bahan)
                    _buildFromIngredientsSection()
                  else if (_fillMethod == _NutritionFillMethod.resep)
                    _buildFromRecipeSection(),
                  Text(
                    'Nilai Gizi (opsional, kosongkan bila belum diketahui)',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                      color: AppColors.primaryDeep,
                    ),
                  ),
                  const SizedBox(height: 10),
                  _buildMacroInputsGrid(),
                  const SizedBox(height: 22),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      OutlinedButton(
                        onPressed: _submitting
                            ? null
                            : () => Navigator.of(context).pop(false),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppColors.primaryDeep,
                          side: const BorderSide(color: AppColors.border),
                          minimumSize: const Size(96, 46),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: Text(
                          'Batal',
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      ElevatedButton(
                        onPressed: _submitting ? null : _submit,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primaryDeep,
                          foregroundColor: Colors.white,
                          minimumSize: const Size(120, 46),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: _submitting
                            ? const SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Colors.white,
                                ),
                              )
                            : Text(
                                'Simpan',
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 13.5,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildFillMethodTabs() {
    const items = [
      (_NutritionFillMethod.manual, 'Manual'),
      (_NutritionFillMethod.bahan, 'Dari Bahan'),
      (_NutritionFillMethod.resep, 'Dari Resep'),
    ];

    return Container(
      padding: const EdgeInsets.all(5),
      decoration: BoxDecoration(
        color: const Color(0xFFE6EFE8),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          for (int i = 0; i < items.length; i++) ...[
            if (i > 0) const SizedBox(width: 4),
            Expanded(
              child: Material(
                color: _fillMethod == items[i].$1
                    ? AppColors.primaryDeep
                    : Colors.transparent,
                borderRadius: BorderRadius.circular(10),
                child: InkWell(
                  onTap: () => _onSwitchFillMethod(items[i].$1),
                  borderRadius: BorderRadius.circular(10),
                  child: Container(
                    constraints: const BoxConstraints(minHeight: 40),
                    alignment: Alignment.center,
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    child: Text(
                      items[i].$2,
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: _fillMethod == items[i].$1
                            ? Colors.white
                            : AppColors.textSecondary,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildFromIngredientsSection() {
    if (_loadingCatalog) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 16),
        child: Center(
          child: CircularProgressIndicator(color: AppColors.primaryDeep),
        ),
      );
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.bgTintLighter,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Pilih satu atau beberapa bahan dan masukkan berat dalam gram. Nilai gizi dihitung otomatis per 100 g dan tetap dapat diedit.',
            style: GoogleFonts.plusJakartaSans(
              fontSize: 12,
              color: AppColors.textSecondary,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 10),
          DropdownButtonFormField<Ingredient>(
            initialValue: _pickedIngredient,
            isExpanded: true,
            decoration: _inputDecoration(hint: 'Pilih bahan makanan'),
            items: [
              for (final ing in _allIngredients)
                DropdownMenuItem(
                  value: ing,
                  child: Text(
                    '${ing.name} (${ing.caloriesPer100g.toStringAsFixed(0)} kkal/100g)',
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 13,
                      color: AppColors.ink,
                    ),
                  ),
                ),
            ],
            onChanged: (val) => setState(() => _pickedIngredient = val),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _gramBahanCtrl,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  decoration: _inputDecoration(hint: 'Berat (gram)'),
                ),
              ),
              const SizedBox(width: 10),
              ElevatedButton.icon(
                onPressed: _addIngredientPortion,
                icon: const Icon(Icons.add_rounded, size: 18),
                label: const Text('Tambah'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primaryDeep,
                  foregroundColor: Colors.white,
                  minimumSize: const Size(0, 46),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ],
          ),
          if (_selectedIngredients.isNotEmpty) ...[
            const SizedBox(height: 12),
            for (int i = 0; i < _selectedIngredients.length; i++)
              Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        '• ${_selectedIngredients[i].ingredient.name} (${_fmtNum(_selectedIngredients[i].grams)} g)',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w600,
                          color: AppColors.ink,
                        ),
                      ),
                    ),
                    IconButton(
                      onPressed: () => _removeIngredientAt(i),
                      tooltip: 'Hapus bahan',
                      icon: const Icon(
                        Icons.close_rounded,
                        size: 18,
                        color: AppColors.danger,
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ],
      ),
    );
  }

  Widget _buildFromRecipeSection() {
    if (_loadingCatalog) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 16),
        child: Center(
          child: CircularProgressIndicator(color: AppColors.primaryDeep),
        ),
      );
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.bgTintLighter,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Pilih resep tersimpan. Nilai gizi dihitung per porsi dikali jumlah porsi yang dimakan.',
            style: GoogleFonts.plusJakartaSans(
              fontSize: 12,
              color: AppColors.textSecondary,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 10),
          DropdownButtonFormField<Recipe>(
            initialValue: _selectedRecipe,
            isExpanded: true,
            decoration: _inputDecoration(hint: 'Pilih resep'),
            items: [
              for (final r in _allRecipes)
                DropdownMenuItem(
                  value: r,
                  child: Text(
                    '${r.name} (${r.servings} porsi)',
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 13,
                      color: AppColors.ink,
                    ),
                  ),
                ),
            ],
            onChanged: _onPickRecipe,
          ),
        ],
      ),
    );
  }

  Widget _buildMacroInputsGrid() {
    final fields = [
      ('Kalori (kkal)', _kaloriCtrl),
      ('Protein (g)', _proteinCtrl),
      ('Karbohidrat (g)', _karboCtrl),
      ('Lemak (g)', _lemakCtrl),
      ('Serat (g)', _seratCtrl),
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        final cols = constraints.maxWidth >= 420 ? 2 : 1;
        const gap = 10.0;
        final width = (constraints.maxWidth - gap * (cols - 1)) / cols;

        return Wrap(
          spacing: gap,
          runSpacing: gap,
          children: [
            for (final f in fields)
              SizedBox(
                width: width,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _FieldLabel(f.$1),
                    const SizedBox(height: 4),
                    TextField(
                      controller: f.$2,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      decoration: _inputDecoration(hint: 'Kosongkan bila belum ada'),
                    ),
                  ],
                ),
              ),
          ],
        );
      },
    );
  }

  InputDecoration _inputDecoration({String? hint}) {
    return InputDecoration(
      hintText: hint,
      hintStyle: GoogleFonts.plusJakartaSans(
        fontSize: 13,
        color: AppColors.textTertiary,
      ),
      isDense: true,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      filled: true,
      fillColor: Colors.white,
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppColors.border),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppColors.primaryLight, width: 2),
      ),
    );
  }
}

class _FieldLabel extends StatelessWidget {
  final String text;

  const _FieldLabel(this.text);

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: GoogleFonts.plusJakartaSans(
        fontSize: 12,
        fontWeight: FontWeight.w700,
        color: AppColors.primaryDeep,
      ),
    );
  }
}
