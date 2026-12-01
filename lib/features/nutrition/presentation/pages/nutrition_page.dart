import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../injection_container.dart';
import '../../../child/domain/entities/child.dart';
import '../../../child/presentation/pages/hpk_hub_page.dart';
import '../../domain/entities/food_log.dart';
import '../../domain/utils/nutrition_helpers.dart';
import '../cubit/nutrition_cubit.dart';
import '../cubit/nutrition_state.dart';
import '../widgets/baris_makanan.dart';
import '../widgets/empty_nutrisi.dart';
import '../widgets/error_banner.dart';
import '../widgets/grafik_mingguan.dart';
import '../widgets/header_mode.dart';
import '../widgets/insight_box.dart';
import '../widgets/kartu_akg.dart';
import '../widgets/kartu_hpk.dart';
import '../widgets/kartu_nutrisi.dart';
import '../widgets/modal_catat_makanan.dart';
import '../widgets/ringkasan_periode.dart';
import '../widgets/tab_navigasi.dart';

class NutritionPage extends StatelessWidget {
  final String? childId;
  final Child? initialChild;

  const NutritionPage({
    super.key,
    this.childId,
    this.initialChild,
  });

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<NutritionCubit>()
        ..loadSummary(
          childId: childId,
          initialChild: initialChild,
        ),
      child: const _NutritionScaffold(),
    );
  }
}

class _NutritionScaffold extends StatefulWidget {
  const _NutritionScaffold();

  @override
  State<_NutritionScaffold> createState() => _NutritionScaffoldState();
}

class _NutritionScaffoldState extends State<_NutritionScaffold>
    with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && mounted) {
      context.read<NutritionCubit>().checkDayRollover();
    }
  }

  String _titleFor(NutritionState state) {
    if (state is NutritionLoaded) {
      return switch (state.mode) {
        NutritionMode.ibu => 'Nutrisi Ibu',
        NutritionMode.menyusui => 'Nutrisi Ibu Menyusui',
        NutritionMode.anak => 'Nutrisi Anak',
      };
    }
    return 'Nutrisi';
  }

  Future<void> _openCreateModal(
    BuildContext context,
    NutritionLoaded state,
  ) async {
    final cubit = context.read<NutritionCubit>();
    DateTime? minDate;
    String? minDateErr;
    if (state.mode == NutritionMode.anak && state.selectedChild != null) {
      minDate = state.selectedChild!.birthDate;
      minDateErr = 'Tanggal tidak boleh sebelum tanggal lahir.';
    } else if (state.selectedPregnancy != null) {
      minDate = state.selectedPregnancy!.hphtDate;
      minDateErr = 'Tanggal tidak boleh sebelum HPHT.';
    }

    await ModalCatatMakanan.show(
      context,
      cubit: cubit,
      today: state.today,
      minDate: minDate,
      minDateErrorText: minDateErr,
    );
  }

  Future<void> _openEditModal(
    BuildContext context,
    NutritionLoaded state,
    FoodLog log,
  ) async {
    final cubit = context.read<NutritionCubit>();
    DateTime? minDate;
    String? minDateErr;
    if (state.mode == NutritionMode.anak && state.selectedChild != null) {
      minDate = state.selectedChild!.birthDate;
      minDateErr = 'Tanggal tidak boleh sebelum tanggal lahir.';
    } else if (state.selectedPregnancy != null) {
      minDate = state.selectedPregnancy!.hphtDate;
      minDateErr = 'Tanggal tidak boleh sebelum HPHT.';
    }

    await ModalCatatMakanan.show(
      context,
      cubit: cubit,
      existingLog: log,
      today: state.today,
      minDate: minDate,
      minDateErrorText: minDateErr,
    );
  }

  Future<void> _confirmDelete(
    BuildContext context,
    NutritionCubit cubit,
    FoodLog log,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(
          'Hapus catatan ini?',
          style: GoogleFonts.plusJakartaSans(
            fontSize: 16,
            fontWeight: FontWeight.w700,
            color: AppColors.primaryDeep,
          ),
        ),
        content: Text(
          'Catatan "${log.namaMakanan}" akan dihapus dan total gizi langsung diperbarui.',
          style: GoogleFonts.plusJakartaSans(
            fontSize: 13.5,
            color: AppColors.ink,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.danger,
              foregroundColor: Colors.white,
            ),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await cubit.deleteLog(log.id);
    }
  }

  Future<void> _openHub(BuildContext context) async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const HpkHubPage()),
    );
    if (context.mounted) {
      context.read<NutritionCubit>().refresh();
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<NutritionCubit, NutritionState>(
      listenWhen: (prev, curr) =>
          curr is NutritionLoaded &&
          curr.feedbackMessage != null &&
          (prev is! NutritionLoaded ||
              prev.feedbackMessage != curr.feedbackMessage),
      listener: (context, state) {
        if (state is NutritionLoaded && state.feedbackMessage != null) {
          final isErr = state.isFeedbackError;
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.feedbackMessage!),
              backgroundColor:
                  isErr ? AppColors.danger : AppColors.primaryDeep,
              duration: const Duration(seconds: 3),
            ),
          );
          context.read<NutritionCubit>().clearFeedback();
        }
      },
      builder: (context, state) {
        return Scaffold(
          backgroundColor: AppColors.bgTintLight,
          appBar: AppBar(
            backgroundColor: Colors.transparent,
            elevation: 0,
            leading: Navigator.canPop(context)
                ? IconButton(
                    icon: const Icon(
                      Icons.arrow_back_ios_new_rounded,
                      size: 20,
                      color: AppColors.primaryDeep,
                    ),
                    tooltip: 'Kembali',
                    onPressed: () => Navigator.pop(context),
                  )
                : null,
            title: Text(
              _titleFor(state),
              style: GoogleFonts.plusJakartaSans(
                fontWeight: FontWeight.w700,
                color: AppColors.primaryDeep,
              ),
            ),
          ),
          body: _buildBody(context, state),
        );
      },
    );
  }

  Widget _buildBody(BuildContext context, NutritionState state) {
    if (state is NutritionLoading || state is NutritionInitial) {
      final msg =
          state is NutritionLoading ? state.message : 'Memuat data nutrisi...';
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const CircularProgressIndicator(color: AppColors.primary),
            const SizedBox(height: 14),
            Text(
              msg,
              style: GoogleFonts.plusJakartaSans(
                fontSize: 13.5,
                fontWeight: FontWeight.w600,
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ),
      );
    }

    if (state is NutritionNoProfile) {
      return Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(vertical: 24),
          child: EmptyNutrisi(
            icon: Icons.family_restroom_rounded,
            title: 'Belum Ada Profil 1000 HPK',
            description:
                'Tambahkan profil anak atau catat kehamilan di menu Si Kecil (1000 HPK) terlebih dahulu agar catatan makanan dan acuan AKG dapat ditampilkan.',
            actionLabel: 'Buka Menu Si Kecil',
            onAction: () => _openHub(context),
          ),
        ),
      );
    }

    if (state is NutritionFailure) {
      return Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(vertical: 24),
          child: ErrorBanner(
            title: 'Gagal memuat profil nutrisi',
            message: state.message,
            onRetry: () => context.read<NutritionCubit>().refresh(),
          ),
        ),
      );
    }

    if (state is NutritionLoaded) {
      final cubit = context.read<NutritionCubit>();
      final hasSubject = state.activeSubjectId != null;

      return RefreshIndicator(
        color: AppColors.primaryDeep,
        onRefresh: () => cubit.refresh(),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1120),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(0, 6, 0, 40),
              children: [
                HeaderMode(
                  state: state,
                  onAddFood: () => _openCreateModal(context, state),
                  onSelectMode: (m) => cubit.switchMode(m),
                  onSelectChild: (c) => cubit.selectChild(c),
                  onSelectPregnancy: (p) => cubit.selectPregnancy(p),
                ),
                if (!hasSubject) ...[
                  const SizedBox(height: 20),
                  EmptyNutrisi(
                    icon: state.mode == NutritionMode.anak
                        ? Icons.child_care_rounded
                        : Icons.pregnant_woman_rounded,
                    title: state.mode == NutritionMode.anak
                        ? 'Belum Ada Profil Anak'
                        : 'Belum Ada Kehamilan Terkait',
                    description: state.mode == NutritionMode.anak
                        ? 'Tambahkan profil anak di menu Si Kecil untuk mulai mencatat asupan harian.'
                        : 'Tambahkan atau hubungkan data kehamilan di menu Si Kecil untuk mulai mencatat asupan ibu.',
                    actionLabel: 'Buka Menu Si Kecil',
                    onAction: () => _openHub(context),
                  ),
                ] else ...[
                  if (state.mode != NutritionMode.ibu &&
                      state.selectedChild != null) ...[
                    const SizedBox(height: 20),
                    Kartu1000Hpk(
                      child: state.selectedChild!,
                      today: state.today,
                      onOpenHub: () => _openHub(context),
                    ),
                  ],
                  const SizedBox(height: 20),
                  KartuAkg(
                    mode: state.mode,
                    akg: state.akgReference,
                    childAgeMonths: state.childAgeMonths,
                  ),
                  const SizedBox(height: 20),
                  TabNavigasi(
                    activePeriod: state.activePeriod,
                    onSelectPeriod: (p) => cubit.selectPeriod(p),
                  ),
                  if (state.logsError != null) ...[
                    const SizedBox(height: 16),
                    ErrorBanner(
                      message: state.logsError!,
                      onRetry: () => cubit.retryLoadLogs(),
                    ),
                  ],
                  if (state.isLogsLoading) ...[
                    const SizedBox(height: 16),
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2.2,
                              color: AppColors.primary,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Text(
                            'Memuat catatan makanan...',
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                  const SizedBox(height: 20),
                  RingkasanPeriode(
                    period: state.activePeriod,
                    mode: state.mode,
                    totals: state.activePeriodTotals,
                    akgReference: state.akgReference,
                    recordedDaysCount:
                        state.activePeriod == NutritionPeriod.mingguan
                            ? state.weeklySummary.daysWithRecords
                            : (state.activePeriod == NutritionPeriod.bulanan
                                ? state.monthlySummary.daysWithRecords
                                : null),
                  ),
                  const SizedBox(height: 20),
                  GridKartuNutrisi(
                    totals: state.activePeriodTotals,
                    akgReference: state.akgReference,
                    period: state.activePeriod,
                    mode: state.mode,
                  ),
                  const SizedBox(height: 20),
                  if (state.activePeriod == NutritionPeriod.harian)
                    _buildDailyLogsSection(context, state, cubit)
                  else if (state.activePeriod == NutritionPeriod.mingguan)
                    _buildWeeklySection(context, state, cubit)
                  else
                    _buildMonthlySection(context, state),
                  const SizedBox(height: 20),
                  const InsightBox(),
                ],
              ],
            ),
          ),
        ),
      );
    }

    return const SizedBox.shrink();
  }

  Widget _buildDailyLogsSection(
    BuildContext context,
    NutritionLoaded state,
    NutritionCubit cubit,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  'Catatan Makanan Hari Ini',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                    color: AppColors.primaryDeep,
                  ),
                ),
              ),
              TextButton.icon(
                onPressed: () => _openCreateModal(context, state),
                icon: const Icon(Icons.add_rounded, size: 18),
                label: Text(
                  'Catat makanan',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                style: TextButton.styleFrom(
                  foregroundColor: AppColors.primaryDeep,
                  minimumSize: const Size(0, 44),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        if (state.todayLogs.isEmpty)
          EmptyNutrisi(
            icon: Icons.restaurant_rounded,
            title: 'Belum ada catatan makanan hari ini',
            description: state.mode == NutritionMode.anak
                ? 'Catat makanan pertama Si Kecil hari ini secara manual, dari bahan, atau dari resep.'
                : 'Catat makanan ibu hari ini secara manual, dari bahan, atau dari resep.',
            actionLabel: 'Catat makanan',
            onAction: () => _openCreateModal(context, state),
          )
        else
          for (final log in state.todayLogs)
            BarisMakanan(
              log: log,
              onEdit: () => _openEditModal(context, state, log),
              onDelete: () => _confirmDelete(context, cubit, log),
            ),
      ],
    );
  }

  Widget _buildWeeklySection(
    BuildContext context,
    NutritionLoaded state,
    NutritionCubit cubit,
  ) {
    if (state.weeklySummary.totals.totalCount == 0) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          GrafikMingguan(
            summary: state.weeklySummary,
            onEditLog: (log) => _openEditModal(context, state, log),
            onDeleteLog: (log) => _confirmDelete(context, cubit, log),
          ),
          const SizedBox(height: 12),
          EmptyNutrisi(
            icon: Icons.calendar_view_week_rounded,
            title: 'Belum ada catatan dalam 7 hari terakhir',
            description:
                'Tambahkan catatan makanan untuk melihat grafik kalori harian dan rincian mingguan.',
            actionLabel: 'Catat makanan',
            onAction: () => _openCreateModal(context, state),
          ),
        ],
      );
    }

    return GrafikMingguan(
      summary: state.weeklySummary,
      onEditLog: (log) => _openEditModal(context, state, log),
      onDeleteLog: (log) => _confirmDelete(context, cubit, log),
    );
  }

  Widget _buildMonthlySection(
    BuildContext context,
    NutritionLoaded state,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TabelTrenBulanan(summary: state.monthlySummary),
        if (state.monthlySummary.totals.totalCount == 0) ...[
          const SizedBox(height: 16),
          EmptyNutrisi(
            icon: Icons.insights_rounded,
            title: 'Belum ada catatan bulan ini',
            description:
                'Mulai catat makanan harian untuk melihat rata-rata kalori per blok mingguan pada bulan berjalan.',
            actionLabel: 'Catat makanan',
            onAction: () => _openCreateModal(context, state),
          ),
        ],
      ],
    );
  }
}
