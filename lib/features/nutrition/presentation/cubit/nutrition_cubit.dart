import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../core/utils/hpk.dart';
import '../../../child/domain/entities/child.dart';
import '../../../child/domain/usecases/child_usecases.dart';
import '../../../pregnancy/domain/entities/pregnancy.dart';
import '../../../pregnancy/domain/usecases/pregnancy_usecases.dart';
import '../../domain/entities/food_log.dart';
import '../../domain/usecases/food_log_usecases.dart';
import '../../domain/usecases/maternal_food_log_usecases.dart';
import '../../domain/utils/nutrition_helpers.dart';
import 'nutrition_state.dart';

const String kSelectedChildStorageKey = 'dapurCerdasSelectedChildId';
const String kSelectedPregnancyStorageKey = 'dapurCerdasSelectedPregnancyId';

class NutritionCubit extends Cubit<NutritionState> {
  final GetChildrenUsecase getChildrenUsecase;
  final GetActivePregnancyUsecase getActivePregnancyUsecase;
  final GetAllPregnanciesUsecase? getAllPregnanciesUsecase;
  final GetFoodLogsUsecase getFoodLogsUsecase;
  final CreateFoodLogUsecase createFoodLogUsecase;
  final UpdateFoodLogUsecase updateFoodLogUsecase;
  final DeleteFoodLogUsecase deleteFoodLogUsecase;
  final GetMaternalFoodLogsUsecase getMaternalFoodLogsUsecase;
  final CreateMaternalFoodLogUsecase createMaternalFoodLogUsecase;
  final UpdateMaternalFoodLogUsecase updateMaternalFoodLogUsecase;
  final DeleteMaternalFoodLogUsecase deleteMaternalFoodLogUsecase;

  NutritionCubit({
    required this.getChildrenUsecase,
    required this.getActivePregnancyUsecase,
    this.getAllPregnanciesUsecase,
    required this.getFoodLogsUsecase,
    required this.createFoodLogUsecase,
    required this.updateFoodLogUsecase,
    required this.deleteFoodLogUsecase,
    required this.getMaternalFoodLogsUsecase,
    required this.createMaternalFoodLogUsecase,
    required this.updateMaternalFoodLogUsecase,
    required this.deleteMaternalFoodLogUsecase,
  }) : super(NutritionInitial());

  List<Child> _children = [];
  List<Pregnancy> _pregnancies = [];
  Child? _selectedChild;
  Pregnancy? _selectedPregnancy;
  NutritionMode _mode = NutritionMode.anak;
  NutritionPeriod _activePeriod = NutritionPeriod.harian;
  DateTime _today = dateOnly(DateTime.now());
  List<FoodLog> _rangeLogs = [];
  int _requestToken = 0;

  Future<void> loadSummary({
    String? childId,
    Child? initialChild,
    DateTime? date,
    bool preferPregnancy = false,
  }) async {
    final token = ++_requestToken;
    _today = dateOnly(date ?? DateTime.now());

    if (initialChild != null) {
      _children = [initialChild];
      _selectedChild = initialChild;
      _mode = _isLactationCandidate(initialChild)
          ? NutritionMode.menyusui
          : NutritionMode.anak;
      _emitCurrentState(isLogsLoading: true);
      await _fetchLogsAndEmit(token: token);
      _syncProfilesInBackground(
        preferredChildId: initialChild.id,
        token: token,
      );
      return;
    }

    if (!isClosed) {
      emit(const NutritionLoading(message: 'Memuat profil dan data nutrisi...'));
    }

    try {
      final savedChildId = await _readPref(kSelectedChildStorageKey);
      final savedPregnancyId = await _readPref(kSelectedPregnancyStorageKey);

      final childrenFuture = getChildrenUsecase();
      final activePregnancyFuture = getActivePregnancyUsecase();
      final allPregnanciesFuture = getAllPregnanciesUsecase?.call();

      final childrenResult = await childrenFuture;
      final activePregnancyResult = await activePregnancyFuture;
      final allPregnanciesResult = await allPregnanciesFuture;

      if (isClosed || token != _requestToken) return;

      if (childrenResult.isLeft()) {
        final message =
            childrenResult.fold((failure) => failure.message, (_) => '');
        emit(NutritionFailure(message));
        return;
      }

      _children = childrenResult.getOrElse(() => <Child>[]);
      final activePregnancy = activePregnancyResult.getOrElse(() => null);
      final allPregnancies =
          allPregnanciesResult?.getOrElse(() => <Pregnancy>[]) ?? <Pregnancy>[];

      _pregnancies = _mergePregnancies(activePregnancy, allPregnancies);

      if (_children.isEmpty && _pregnancies.isEmpty) {
        emit(NutritionNoProfile());
        return;
      }

      _selectedChild = _resolveChild(childId ?? savedChildId);
      _selectedPregnancy =
          _resolvePregnancy(savedPregnancyId, activePregnancy: activePregnancy);

      if (childId != null && _selectedChild != null) {
        _mode = _isLactationCandidate(_selectedChild!)
            ? NutritionMode.menyusui
            : NutritionMode.anak;
      } else if (preferPregnancy && _selectedPregnancy != null) {
        _mode = NutritionMode.ibu;
      } else {
        _mode = _resolveInitialMode(activePregnancy: activePregnancy);
      }

      if (_mode == NutritionMode.menyusui &&
          _selectedChild?.pregnancyId != null) {
        final linked = _findPregnancyById(_selectedChild!.pregnancyId!);
        if (linked != null) {
          _selectedPregnancy = linked;
        }
      }

      await _saveSelections();
      await _fetchLogsAndEmit(token: token);
    } catch (e) {
      if (!isClosed && token == _requestToken) {
        emit(NutritionFailure('Gagal memuat profil nutrisi: $e'));
      }
    }
  }

  Future<void> _syncProfilesInBackground({
    required String preferredChildId,
    required int token,
  }) async {
    try {
      final childrenFuture = getChildrenUsecase();
      final activePregnancyFuture = getActivePregnancyUsecase();
      final allPregnanciesFuture = getAllPregnanciesUsecase?.call();

      final childrenResult = await childrenFuture;
      final activePregnancyResult = await activePregnancyFuture;
      final allPregnanciesResult = await allPregnanciesFuture;

      if (isClosed || token != _requestToken) return;

      childrenResult.fold((_) {}, (list) {
        if (list.isNotEmpty) {
          _children = list;
          _selectedChild = _resolveChild(preferredChildId);
        }
      });

      final active = activePregnancyResult.getOrElse(() => null);
      final all =
          allPregnanciesResult?.getOrElse(() => <Pregnancy>[]) ?? <Pregnancy>[];
      _pregnancies = _mergePregnancies(active, all);
      _selectedPregnancy ??= _resolvePregnancy(null, activePregnancy: active);

      _emitCurrentState();
    } catch (_) {}
  }

  NutritionMode _resolveInitialMode({Pregnancy? activePregnancy}) {
    if (activePregnancy != null && activePregnancy.isActive) {
      return NutritionMode.ibu;
    }
    for (final p in _pregnancies) {
      if (p.isActive) {
        return NutritionMode.ibu;
      }
    }
    if (_selectedChild != null && _isLactationCandidate(_selectedChild!)) {
      return NutritionMode.menyusui;
    }
    for (final child in _children) {
      if (_isLactationCandidate(child)) {
        _selectedChild = child;
        return NutritionMode.menyusui;
      }
    }
    if (_children.isNotEmpty) {
      return NutritionMode.anak;
    }
    return NutritionMode.ibu;
  }

  bool _isLactationCandidate(Child child) {
    final months =
        calculateAgeInCalendarMonths(child.birthDate, now: _today) ??
            child.ageInMonths;
    return months >= 0 &&
        months < 6 &&
        child.pregnancyId != null &&
        child.pregnancyId!.isNotEmpty;
  }

  List<Pregnancy> _mergePregnancies(
    Pregnancy? active,
    List<Pregnancy> all,
  ) {
    final map = <String, Pregnancy>{};
    if (active != null) {
      map[active.id] = active;
    }
    for (final p in all) {
      map[p.id] = p;
    }
    return map.values.toList();
  }

  Child? _resolveChild(String? preferredId) {
    if (_children.isEmpty) return null;
    if (preferredId != null && preferredId.isNotEmpty) {
      for (final c in _children) {
        if (c.id == preferredId) return c;
      }
    }
    return _children.first;
  }

  Pregnancy? _resolvePregnancy(
    String? preferredId, {
    Pregnancy? activePregnancy,
  }) {
    if (preferredId != null && preferredId.isNotEmpty) {
      for (final p in _pregnancies) {
        if (p.id == preferredId) return p;
      }
    }
    if (activePregnancy != null) return activePregnancy;
    for (final p in _pregnancies) {
      if (p.isActive) return p;
    }
    return _pregnancies.isNotEmpty ? _pregnancies.first : null;
  }

  Pregnancy? _findPregnancyById(String id) {
    for (final p in _pregnancies) {
      if (p.id == id) return p;
    }
    return null;
  }

  Future<void> switchMode(NutritionMode newMode) async {
    if (newMode == _mode) return;
    final token = ++_requestToken;
    _mode = newMode;

    if (newMode == NutritionMode.anak &&
        _selectedChild == null &&
        _children.isNotEmpty) {
      _selectedChild = _children.first;
    } else if (newMode == NutritionMode.menyusui) {
      if (_selectedChild == null || !_isLactationCandidate(_selectedChild!)) {
        for (final c in _children) {
          if (_isLactationCandidate(c)) {
            _selectedChild = c;
            break;
          }
        }
        _selectedChild ??= _children.isNotEmpty ? _children.first : null;
      }
      if (_selectedChild?.pregnancyId != null) {
        final linked = _findPregnancyById(_selectedChild!.pregnancyId!);
        if (linked != null) {
          _selectedPregnancy = linked;
        }
      }
    } else if (newMode == NutritionMode.ibu &&
        _selectedPregnancy == null &&
        _pregnancies.isNotEmpty) {
      _selectedPregnancy = _resolvePregnancy(null);
    }

    await _saveSelections();
    _emitCurrentState(isLogsLoading: true, clearLogsError: true);
    await _fetchLogsAndEmit(token: token);
  }

  Future<void> selectChild(Child child) async {
    final token = ++_requestToken;
    _selectedChild = child;
    if (_mode == NutritionMode.ibu) {
      _mode = _isLactationCandidate(child)
          ? NutritionMode.menyusui
          : NutritionMode.anak;
    } else if (_mode == NutritionMode.menyusui &&
        !_isLactationCandidate(child)) {
      _mode = NutritionMode.anak;
    }
    if (_mode == NutritionMode.menyusui && child.pregnancyId != null) {
      final linked = _findPregnancyById(child.pregnancyId!);
      if (linked != null) {
        _selectedPregnancy = linked;
      }
    }
    await _saveSelections();
    _emitCurrentState(isLogsLoading: true, clearLogsError: true);
    await _fetchLogsAndEmit(token: token);
  }

  Future<void> selectPregnancy(Pregnancy pregnancy) async {
    final token = ++_requestToken;
    _selectedPregnancy = pregnancy;
    _mode = NutritionMode.ibu;
    await _saveSelections();
    _emitCurrentState(isLogsLoading: true, clearLogsError: true);
    await _fetchLogsAndEmit(token: token);
  }

  void selectPeriod(NutritionPeriod period) {
    if (_activePeriod == period) return;
    _activePeriod = period;
    _emitCurrentState();
  }

  Future<void> checkDayRollover({DateTime? now}) async {
    final current = dateOnly(now ?? DateTime.now());
    if (!isSameCalendarDate(current, _today)) {
      _today = current;
      final token = ++_requestToken;
      _emitCurrentState(isLogsLoading: true, clearLogsError: true);
      await _fetchLogsAndEmit(token: token);
    }
  }

  Future<void> refresh() async {
    await loadSummary(
      childId: _selectedChild?.id,
      preferPregnancy: _mode == NutritionMode.ibu,
    );
  }

  Future<void> retryLoadLogs() async {
    final token = ++_requestToken;
    _emitCurrentState(isLogsLoading: true, clearLogsError: true);
    await _fetchLogsAndEmit(token: token);
  }

  Future<bool> createLog({
    required String namaMakanan,
    required DateTime tanggalKonsumsi,
    required String waktuMakan,
    required double porsi,
    double? kaloriKcal,
    double? proteinG,
    double? karbohidratG,
    double? lemakG,
    double? seratG,
    String sumber = 'manual',
    int? resepId,
  }) async {
    final subjectId = _activeSubjectId();
    if (subjectId == null || subjectId.isEmpty) {
      _emitCurrentState(
        feedbackMessage: 'Pilih subjek terlebih dahulu sebelum mencatat makanan.',
        isFeedbackError: true,
      );
      return false;
    }

    _emitCurrentState(isSubmitting: true, clearFeedbackMessage: true);

    final isMaternal =
        _mode == NutritionMode.ibu || _mode == NutritionMode.menyusui;
    final result = isMaternal
        ? await createMaternalFoodLogUsecase(
            pregnancyId: subjectId,
            namaMakanan: namaMakanan,
            tanggalKonsumsi: tanggalKonsumsi,
            waktuMakan: waktuMakan,
            porsi: porsi,
            kaloriKcal: kaloriKcal,
            proteinG: proteinG,
            karbohidratG: karbohidratG,
            lemakG: lemakG,
            seratG: seratG,
            sumber: sumber,
            resepId: resepId,
          )
        : await createFoodLogUsecase(
            childId: subjectId,
            namaMakanan: namaMakanan,
            tanggalKonsumsi: tanggalKonsumsi,
            waktuMakan: waktuMakan,
            porsi: porsi,
            kaloriKcal: kaloriKcal,
            proteinG: proteinG,
            karbohidratG: karbohidratG,
            lemakG: lemakG,
            seratG: seratG,
            sumber: sumber,
            resepId: resepId,
          );

    if (isClosed) return false;

    return result.fold(
      (failure) {
        _emitCurrentState(
          isSubmitting: false,
          feedbackMessage: failure.message,
          isFeedbackError: true,
        );
        return false;
      },
      (created) {
        _rangeLogs = [created, ..._rangeLogs];
        _sortLogs();
        _emitCurrentState(
          isSubmitting: false,
          feedbackMessage: 'Catatan makanan berhasil disimpan.',
          isFeedbackError: false,
        );
        return true;
      },
    );
  }

  Future<bool> updateLog({
    required String id,
    required String namaMakanan,
    required DateTime tanggalKonsumsi,
    required String waktuMakan,
    required double porsi,
    double? kaloriKcal,
    double? proteinG,
    double? karbohidratG,
    double? lemakG,
    double? seratG,
  }) async {
    _emitCurrentState(isSubmitting: true, clearFeedbackMessage: true);

    final isMaternal =
        _mode == NutritionMode.ibu || _mode == NutritionMode.menyusui;
    final result = isMaternal
        ? await updateMaternalFoodLogUsecase(
            id: id,
            namaMakanan: namaMakanan,
            tanggalKonsumsi: tanggalKonsumsi,
            waktuMakan: waktuMakan,
            porsi: porsi,
            kaloriKcal: kaloriKcal,
            proteinG: proteinG,
            karbohidratG: karbohidratG,
            lemakG: lemakG,
            seratG: seratG,
          )
        : await updateFoodLogUsecase(
            id: id,
            namaMakanan: namaMakanan,
            tanggalKonsumsi: tanggalKonsumsi,
            waktuMakan: waktuMakan,
            porsi: porsi,
            kaloriKcal: kaloriKcal,
            proteinG: proteinG,
            karbohidratG: karbohidratG,
            lemakG: lemakG,
            seratG: seratG,
          );

    if (isClosed) return false;

    return result.fold(
      (failure) {
        _emitCurrentState(
          isSubmitting: false,
          feedbackMessage: failure.message,
          isFeedbackError: true,
        );
        return false;
      },
      (updated) {
        _rangeLogs = _rangeLogs.map((l) => l.id == id ? updated : l).toList();
        _sortLogs();
        _emitCurrentState(
          isSubmitting: false,
          feedbackMessage: 'Catatan makanan berhasil diperbarui.',
          isFeedbackError: false,
        );
        return true;
      },
    );
  }

  Future<bool> deleteLog(String id) async {
    _emitCurrentState(isSubmitting: true, clearFeedbackMessage: true);

    final isMaternal =
        _mode == NutritionMode.ibu || _mode == NutritionMode.menyusui;
    final result = isMaternal
        ? await deleteMaternalFoodLogUsecase(id)
        : await deleteFoodLogUsecase(id);

    if (isClosed) return false;

    return result.fold(
      (failure) {
        _emitCurrentState(
          isSubmitting: false,
          feedbackMessage: failure.message,
          isFeedbackError: true,
        );
        return false;
      },
      (_) {
        _rangeLogs = _rangeLogs.where((l) => l.id != id).toList();
        _emitCurrentState(
          isSubmitting: false,
          feedbackMessage: 'Catatan makanan berhasil dihapus.',
          isFeedbackError: false,
        );
        return true;
      },
    );
  }

  void clearFeedback() {
    final current = state;
    if (current is NutritionLoaded && current.feedbackMessage != null) {
      emit(current.copyWith(clearFeedbackMessage: true));
    }
  }

  String? _activeSubjectId() {
    if (_mode == NutritionMode.anak) {
      return _selectedChild?.id;
    }
    if (_mode == NutritionMode.menyusui) {
      return _selectedChild?.pregnancyId ?? _selectedPregnancy?.id;
    }
    return _selectedPregnancy?.id;
  }

  Future<void> _fetchLogsAndEmit({required int token}) async {
    if (isClosed || token != _requestToken) return;

    final subjectId = _activeSubjectId();
    if (subjectId == null || subjectId.isEmpty) {
      _rangeLogs = [];
      _emitCurrentState(isLogsLoading: false, clearLogsError: true);
      return;
    }

    final startDate = queryRangeStart(_today);
    final endDate = _today;
    final isMaternal =
        _mode == NutritionMode.ibu || _mode == NutritionMode.menyusui;

    final result = isMaternal
        ? await getMaternalFoodLogsUsecase(
            pregnancyId: subjectId,
            startDate: startDate,
            endDate: endDate,
          )
        : await getFoodLogsUsecase(
            childId: subjectId,
            startDate: startDate,
            endDate: endDate,
          );

    if (isClosed || token != _requestToken) return;

    result.fold(
      (failure) {
        _emitCurrentState(
          isLogsLoading: false,
          logsError: failure.message,
        );
      },
      (logs) {
        _rangeLogs = List<FoodLog>.of(logs);
        _sortLogs();
        _emitCurrentState(
          isLogsLoading: false,
          clearLogsError: true,
        );
      },
    );
  }

  void _sortLogs() {
    _rangeLogs.sort((a, b) {
      final dateCmp = b.tanggalKonsumsi.compareTo(a.tanggalKonsumsi);
      if (dateCmp != 0) return dateCmp;
      return b.createdAt.compareTo(a.createdAt);
    });
  }

  void _emitCurrentState({
    bool isLogsLoading = false,
    bool isSubmitting = false,
    String? logsError,
    bool clearLogsError = false,
    String? feedbackMessage,
    bool clearFeedbackMessage = false,
    bool isFeedbackError = false,
  }) {
    if (isClosed) return;

    final previous = state is NutritionLoaded ? state as NutritionLoaded : null;
    final todayLogs = _rangeLogs
        .where((l) => isSameCalendarDate(l.tanggalKonsumsi, _today))
        .toList();
    final dailyTotals = sumMacros(todayLogs);
    final weeklySummary = buildWeeklySummary(_rangeLogs, _today);
    final monthlySummary = buildMonthlySummary(_rangeLogs, _today);

    int? childAgeMonths;
    AkgReference? akgRef;
    if (_selectedChild != null &&
        (_mode == NutritionMode.anak || _mode == NutritionMode.menyusui)) {
      childAgeMonths = calculateAgeInCalendarMonths(
            _selectedChild!.birthDate,
            now: _today,
          ) ??
          _selectedChild!.ageInMonths;
      akgRef = getAkgForChildMonths(childAgeMonths);
    }

    emit(
      NutritionLoaded(
        mode: _mode,
        activePeriod: _activePeriod,
        today: _today,
        children: List.unmodifiable(_children),
        pregnancies: List.unmodifiable(_pregnancies),
        selectedChild: _selectedChild,
        selectedPregnancy: _selectedPregnancy,
        rangeLogs: List.unmodifiable(_rangeLogs),
        todayLogs: List.unmodifiable(todayLogs),
        dailyTotals: dailyTotals,
        weeklySummary: weeklySummary,
        monthlySummary: monthlySummary,
        akgReference: akgRef,
        childAgeMonths: childAgeMonths,
        isLogsLoading: isLogsLoading,
        isSubmitting: isSubmitting,
        logsError:
            clearLogsError ? null : (logsError ?? previous?.logsError),
        feedbackMessage: clearFeedbackMessage
            ? null
            : (feedbackMessage ?? previous?.feedbackMessage),
        isFeedbackError: isFeedbackError,
      ),
    );
  }

  Future<String?> _readPref(String key) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return prefs.getString(key);
    } catch (_) {
      return null;
    }
  }

  Future<void> _saveSelections() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      if (_selectedChild != null) {
        await prefs.setString(kSelectedChildStorageKey, _selectedChild!.id);
      }
      if (_selectedPregnancy != null) {
        await prefs.setString(
          kSelectedPregnancyStorageKey,
          _selectedPregnancy!.id,
        );
      }
    } catch (_) {}
  }
}
