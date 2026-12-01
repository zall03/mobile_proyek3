import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/ingredient_image.dart';
import '../../../../injection_container.dart';
import '../../../auth/presentation/pages/profile_page.dart';
import '../../../child/domain/entities/child.dart';
import '../../../child/presentation/pages/hpk_hub_page.dart';
import '../../../cooking_log/presentation/pages/cooking_history_page.dart';
import '../../../notifications/presentation/pages/notifications_page.dart';
import '../../../nutrition/presentation/pages/nutrition_page.dart';
import '../../../pregnancy/domain/entities/pregnancy.dart';
import '../../../recipe/domain/entities/recipe_audience.dart';
import '../../../recipe/presentation/pages/ai_recipe_result_page.dart';
import '../../../recipe/presentation/pages/recipe_list_page.dart';
import '../../../stock/domain/entities/stock.dart';
import '../../../stock/presentation/cubit/stock_cubit.dart';
import '../../../stock/presentation/cubit/stock_state.dart';
import '../../../stock/presentation/pages/stock_page.dart';
import '../../../stock/presentation/widgets/add_stock_sheet.dart';
import '../../domain/entities/dashboard_summary.dart';
import '../cubit/home_cubit.dart';
import '../cubit/home_state.dart';

class HomePage extends StatelessWidget {
  final String userName;

  const HomePage({super.key, required this.userName});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<HomeCubit>()..loadDashboard(),
      child: _HomeContent(userName: userName),
    );
  }
}

class _HomeContent extends StatefulWidget {
  final String userName;

  const _HomeContent({required this.userName});

  @override
  State<_HomeContent> createState() => _HomeContentState();
}

class _HomeContentState extends State<_HomeContent> {
  void _onNavTap(int index) {
    if (index == 0) {
      context.read<HomeCubit>().loadDashboard();
      return;
    }
    Widget page;
    switch (index) {
      case 1:
        page = const StockPage();
        break;
      case 3:
        page = const NutritionPage();
        break;
      case 4:
        page = const HpkHubPage();
        break;
      default:
        return;
    }
    Navigator.push(context, MaterialPageRoute(builder: (_) => page)).then((_) {
      if (!mounted) return;
      context.read<HomeCubit>().loadDashboard();
    });
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<HomeCubit, HomeState>(
      builder: (context, state) {
        return Scaffold(
          backgroundColor: AppColors.bgTintLight,
          appBar: _buildAppBar(context, state),
          body: RefreshIndicator(
            onRefresh: () => context.read<HomeCubit>().loadDashboard(),
            color: AppColors.primaryDeep,
            child: state.when(
              initial: () => _buildLoading(),
              loading: () => _buildLoading(),
              loaded: (summary, children, pregnancy) =>
                  _buildDashboard(context, summary, children, pregnancy),
              failure: (message) => _buildError(context, message),
            ),
          ),
          bottomNavigationBar: _buildBottomNav(),
        );
      },
    );
  }

  PreferredSizeWidget _buildAppBar(BuildContext context, HomeState state) {
    int expiringCount = 0;
    state.when(
      initial: () {},
      loading: () {},
      loaded: (summary, _, _) => expiringCount = summary.criticalItems.length,
      failure: (_) {},
    );
    return AppBar(
      backgroundColor: Colors.white,
      elevation: 0,
      scrolledUnderElevation: 0,
      automaticallyImplyLeading: false,
      toolbarHeight: 62,
      titleSpacing: 16,
      title: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: const BoxDecoration(
              image: DecorationImage(
                image: AssetImage('assets/images/logo.png'),
                fit: BoxFit.contain,
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Dapur Cerdas',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.playfairDisplay(
                    color: AppColors.primaryDeep,
                    fontWeight: FontWeight.w800,
                    fontSize: 17,
                    height: 1.05,
                  ),
                ),
                Text(
                  'Beranda',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.plusJakartaSans(
                    color: AppColors.textSecondary,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    height: 1.2,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      actions: [
        Stack(
          clipBehavior: Clip.none,
          children: [
            IconButton(
              tooltip: 'Notifikasi dan pengingat',
              constraints: const BoxConstraints(minWidth: 44, minHeight: 44),
              icon: const Icon(
                Icons.notifications_none_rounded,
                color: AppColors.ink,
                size: 24,
              ),
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const NotificationsPage()),
              ),
            ),
            if (expiringCount > 0)
              Positioned(
                right: 6,
                top: 6,
                child: IgnorePointer(
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 5,
                      vertical: 2,
                    ),
                    constraints: const BoxConstraints(
                      minWidth: 18,
                      minHeight: 18,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.danger,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: Colors.white, width: 1.5),
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      expiringCount > 9 ? '9+' : '$expiringCount',
                      textAlign: TextAlign.center,
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 10,
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                        height: 1,
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
        Padding(
          padding: const EdgeInsets.only(right: 12, left: 2),
          child: Semantics(
            button: true,
            label: 'Profil Pengguna',
            child: InkWell(
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const ProfilePage()),
              ),
              borderRadius: BorderRadius.circular(22),
              child: Container(
                width: 44,
                height: 44,
                alignment: Alignment.center,
                child: const CircleAvatar(
                  radius: 17,
                  backgroundColor: AppColors.surfaceAccent,
                  child: Icon(
                    Icons.person_rounded,
                    color: AppColors.primaryDeep,
                    size: 18,
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildLoading() {
    return SingleChildScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      child: SizedBox(
        height: 420,
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const CircularProgressIndicator(color: AppColors.primaryDeep),
              const SizedBox(height: 14),
              Text(
                'Memuat ringkasan dapur dan 1000 HPK...',
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildError(BuildContext context, String message) {
    return Center(
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(24),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 440),
          child: Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: AppColors.border),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.error_outline_rounded,
                  color: AppColors.danger,
                  size: 44,
                ),
                const SizedBox(height: 12),
                Text(
                  'Gagal memuat data beranda',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.plusJakartaSans(
                    fontWeight: FontWeight.w700,
                    fontSize: 16,
                    color: AppColors.primaryDeep,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  message,
                  textAlign: TextAlign.center,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 13,
                    color: AppColors.textSecondary,
                    height: 1.45,
                  ),
                ),
                const SizedBox(height: 20),
                ElevatedButton.icon(
                  onPressed: () => context.read<HomeCubit>().loadDashboard(),
                  icon: const Icon(Icons.refresh_rounded, size: 18),
                  label: const Text('Coba lagi'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primaryDeep,
                    foregroundColor: Colors.white,
                    minimumSize: const Size(140, 46),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDashboard(
    BuildContext context,
    DashboardSummary summary,
    List<Child> children,
    Pregnancy? pregnancy,
  ) {
    final firstChild = children.isNotEmpty ? children.first : null;
    final statSafe =
        (summary.totalStocks - summary.expiringCount - summary.expiredCount)
            .clamp(0, summary.totalStocks);

    return SingleChildScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 104),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 960),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _HomeHeroBand(
                userName: widget.userName,
                childName: firstChild?.name,
                childAge: firstChild == null ? null : _formatAge(firstChild),
                pregnancyTrimester: pregnancy?.trimester,
                statTotal: summary.totalStocks,
                statSafe: statSafe,
                statSoon: summary.expiringCount + summary.expiredCount,
              ),
              const SizedBox(height: 16),
              _HpkStrip(
                pregnancy: pregnancy,
                child: firstChild,
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const HpkHubPage()),
                ).then((_) {
                  if (context.mounted) {
                    context.read<HomeCubit>().loadDashboard();
                  }
                }),
              ),
              const SizedBox(height: 16),
              _FridgeAlertCard(items: summary.criticalItems),
              const SizedBox(height: 16),
              _AIRecipeBanner(
                childName: firstChild?.name,
                hasActivePregnancy: pregnancy != null,
                onOpenAiSheet: _showAiSheet,
                onOpenRecipeLibrary: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const RecipeListPage()),
                ),
              ),
              const SizedBox(height: 18),
              _InventorySection(
                summary: summary,
                onAddStock: () async {
                  final saved = await showAddStockSheet(context);
                  if (saved == true && context.mounted) {
                    context.read<HomeCubit>().loadDashboard();
                  }
                },
                onOpenStock: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const StockPage()),
                ).then((_) {
                  if (context.mounted) {
                    context.read<HomeCubit>().loadDashboard();
                  }
                }),
              ),
              const SizedBox(height: 18),
              const _DailyTipCard(),
            ],
          ),
        ),
      ),
    );
  }

  String _formatAge(Child child) {
    final m = child.ageInMonths;
    if (m < 24) return '$m bulan';
    if (m % 12 == 0) return '${m ~/ 12} tahun';
    return '${m ~/ 12} tahun ${m % 12} bulan';
  }

  Widget _buildBottomNav() {
    return BottomAppBar(
      color: Colors.white,
      surfaceTintColor: Colors.white,
      elevation: 8,
      padding: EdgeInsets.zero,
      child: SizedBox(
        height: 64,
        child: Row(
          children: [
            Expanded(
              child: _NavItem(
                icon: Icons.home_rounded,
                label: 'Beranda',
                active: true,
                onTap: () => _onNavTap(0),
              ),
            ),
            Expanded(
              child: _NavItem(
                icon: Icons.inventory_2_outlined,
                label: 'Stok Kulkas',
                active: false,
                onTap: () => _onNavTap(1),
              ),
            ),
            Expanded(
              child: _NavItem(
                icon: Icons.show_chart_rounded,
                label: 'Nutrisi',
                active: false,
                onTap: () => _onNavTap(3),
              ),
            ),
            Expanded(
              child: _NavItem(
                icon: Icons.face_rounded,
                label: 'Si Kecil',
                active: false,
                onTap: () => _onNavTap(4),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showAiSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => BlocProvider(
        create: (_) => sl<StockCubit>()..loadStocks(),
        child: const _AiSheetBody(),
      ),
    );
  }

}

class _HomeHeroBand extends StatelessWidget {
  final String userName;
  final String? childName;
  final String? childAge;
  final int? pregnancyTrimester;
  final int statTotal;
  final int statSafe;
  final int statSoon;

  const _HomeHeroBand({
    required this.userName,
    this.childName,
    this.childAge,
    this.pregnancyTrimester,
    required this.statTotal,
    required this.statSafe,
    required this.statSoon,
  });

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    const weekdays = [
      'Senin',
      'Selasa',
      'Rabu',
      'Kamis',
      'Jumat',
      'Sabtu',
      'Minggu',
    ];
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'Mei',
      'Jun',
      'Jul',
      'Agu',
      'Sep',
      'Okt',
      'Nov',
      'Des',
    ];
    final dateLabel =
        '${weekdays[now.weekday - 1]}, ${now.day} ${months[now.month - 1]}';

    final String targetPhrase;
    if (childName != null) {
      targetPhrase = '$childName ($childAge)';
    } else if (pregnancyTrimester != null) {
      targetPhrase = 'kehamilan Bunda (Trimester $pregnancyTrimester)';
    } else {
      targetPhrase = 'keluarga';
    }

    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppColors.primaryDeep, AppColors.primaryMedium],
        ),
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(20),
          bottom: Radius.circular(28),
        ),
      ),
      padding: const EdgeInsets.all(20),
      child: Stack(
        children: [
          const Positioned(
            right: -18,
            top: -18,
            child: IgnorePointer(
              child: Icon(
                Icons.eco_rounded,
                size: 120,
                color: Colors.white10,
              ),
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Wrap(
                spacing: 10,
                runSpacing: 8,
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Text(
                    'Halo, $userName!',
                    style: GoogleFonts.playfairDisplay(
                      fontSize: 26,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                      height: 1.15,
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.18),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      dateLabel,
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text.rich(
                TextSpan(
                  children: [
                    TextSpan(
                      text: 'Mari penuhi gizi harian ',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 13.5,
                        color: Colors.white.withValues(alpha: 0.9),
                        height: 1.4,
                      ),
                    ),
                    TextSpan(
                      text: targetPhrase,
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                    TextSpan(
                      text: ' hari ini.',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 13.5,
                        color: Colors.white.withValues(alpha: 0.9),
                        height: 1.4,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),
              Row(
                children: [
                  Expanded(
                    child: _HeroStatTile(
                      label: 'Total Bahan',
                      value: '$statTotal',
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _HeroStatTile(
                      label: 'Aman',
                      value: '$statSafe',
                      emphasize: true,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _HeroStatTile(
                      label: 'Perlu Diolah',
                      value: '$statSoon',
                      warn: statSoon > 0,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _HeroStatTile extends StatelessWidget {
  final String label;
  final String value;
  final bool emphasize;
  final bool warn;

  const _HeroStatTile({
    required this.label,
    required this.value,
    this.emphasize = false,
    this.warn = false,
  });

  @override
  Widget build(BuildContext context) {
    final bg = emphasize
        ? Colors.white.withValues(alpha: 0.96)
        : (warn
            ? const Color(0xFFFEF3C7)
            : Colors.white.withValues(alpha: 0.16));
    final valueColor = emphasize
        ? AppColors.primaryDeep
        : (warn ? const Color(0xFF92400E) : Colors.white);
    final labelColor = emphasize
        ? AppColors.textSecondary
        : (warn
            ? const Color(0xFF78350F)
            : Colors.white.withValues(alpha: 0.9));

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 10),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              value,
              style: GoogleFonts.plusJakartaSans(
                fontSize: 20,
                fontWeight: FontWeight.w800,
                color: valueColor,
                height: 1.1,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: GoogleFonts.plusJakartaSans(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: labelColor,
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final Color iconBg;
  final String title;
  final Widget? trailing;

  const _SectionHeader({
    required this.icon,
    required this.iconColor,
    required this.iconBg,
    required this.title,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 32,
          height: 32,
          decoration: BoxDecoration(
            color: iconBg,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, size: 17, color: iconColor),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            title,
            style: GoogleFonts.plusJakartaSans(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: AppColors.primaryDeep,
            ),
          ),
        ),
        if (trailing != null) trailing!,
      ],
    );
  }
}

class _AiSheetBody extends StatefulWidget {
  const _AiSheetBody();

  @override
  State<_AiSheetBody> createState() => _AiSheetBodyState();
}

class _AiSheetBodyState extends State<_AiSheetBody> {
  final Set<int> _selected = {};
  RecipeAudience _audience = RecipeAudience.family;
  int _servings = 2;

  void _toggle(int id) {
    setState(() {
      if (!_selected.add(id)) {
        _selected.remove(id);
      }
    });
  }

  void _buildRecipe(BuildContext context) {
    Navigator.pop(context);
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => AiRecipeResultPage(
          ingredientIds: _selected.toList(),
          audience: _audience,
          servings: _servings,
        ),
      ),
    );
  }

  void _goToStock(BuildContext context) {
    Navigator.pop(context);
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const StockPage()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: FractionallySizedBox(
        heightFactor: 0.88,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 680),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 10),
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppColors.border,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 8, 0),
                child: Row(
                  children: [
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: AppColors.accentOrangeBg,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Icon(
                        Icons.soup_kitchen_rounded,
                        size: 20,
                        color: AppColors.calorieIcon,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Racik Resep dengan AI',
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                              color: AppColors.primaryDeep,
                            ),
                          ),
                          Text(
                            'Pilih bahan dari kulkasmu untuk diracik menjadi resep.',
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 12.5,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      onPressed: () => Navigator.pop(context),
                      tooltip: 'Tutup',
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
              ),
              const SizedBox(height: 12),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Untuk siapa?',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                        color: AppColors.ink,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: RecipeAudience.values
                          .map(
                            (audience) => _AiOptionPill(
                              label: audience.label,
                              selected: _audience == audience,
                              onTap: () {
                                setState(() {
                                  _audience = audience;
                                });
                              },
                            ),
                          )
                          .toList(),
                    ),
                    if (_audience != RecipeAudience.family &&
                        _audience.restrictions.isNotEmpty) ...[
                      const SizedBox(height: 10),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: AppColors.accentOrangeBg,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: const Color(0xFFFED7AA)),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Pantangan otomatis',
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: const Color(0xFF9A3412),
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              _audience.restrictions.join(' • '),
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 12,
                                height: 1.4,
                                color: const Color(0xFF9A3412),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 12),
              Expanded(
                child: BlocBuilder<StockCubit, StockState>(
                  builder: (context, state) {
                    if (state is StockLoading) {
                      return Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const CircularProgressIndicator(
                              color: AppColors.primaryDeep,
                            ),
                            const SizedBox(height: 12),
                            Text(
                              'Memuat stok bahan kulkas...',
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      );
                    }
                    if (state is StockFailure) {
                      return _AiSheetError(
                        message: state.message,
                        onRetry: () => context.read<StockCubit>().loadStocks(),
                      );
                    }
                    if (state is StockLoaded) {
                      if (state.stocks.isEmpty) {
                        return _AiSheetEmpty(
                          onAddStock: () => _goToStock(context),
                        );
                      }
                      final groups = <String, Map<int, String>>{};
                      final order = <String, int>{};
                      for (final stock in state.stocks) {
                        final raw = stock.ingredient.categoryName;
                        final label = (raw == null || raw.isEmpty)
                            ? 'Lainnya'
                            : raw;
                        groups
                            .putIfAbsent(label, () => {})
                            .putIfAbsent(
                              stock.ingredient.id,
                              () => stock.ingredient.name,
                            );
                        order.putIfAbsent(
                          label,
                          () => stock.ingredient.categoryId,
                        );
                      }
                      final labels = groups.keys.toList()
                        ..sort((a, b) {
                          if (a == 'Lainnya') return 1;
                          if (b == 'Lainnya') return -1;
                          return order[a]!.compareTo(order[b]!);
                        });
                      return SingleChildScrollView(
                        padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            for (final label in labels)
                              Padding(
                                padding: const EdgeInsets.only(bottom: 16),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        Text(
                                          label,
                                          style: GoogleFonts.plusJakartaSans(
                                            fontSize: 13,
                                            fontWeight: FontWeight.w700,
                                            color: AppColors.ink,
                                          ),
                                        ),
                                        const SizedBox(width: 6),
                                        Text(
                                          '(${groups[label]!.length} bahan)',
                                          style: GoogleFonts.plusJakartaSans(
                                            fontSize: 12,
                                            color: AppColors.textTertiary,
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 10),
                                    Wrap(
                                      spacing: 8,
                                      runSpacing: 8,
                                      children: [
                                        for (final entry
                                            in groups[label]!.entries)
                                          _AiSelectChip(
                                            label: entry.value,
                                            selected: _selected.contains(
                                              entry.key,
                                            ),
                                            onTap: () => _toggle(entry.key),
                                          ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                          ],
                        ),
                      );
                    }
                    return const SizedBox.shrink();
                  },
                ),
              ),
              const SizedBox(height: 8),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (_selected.isNotEmpty) ...[
                      Text(
                        '${_selected.length} bahan terpilih',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w700,
                          color: AppColors.primaryDeep,
                        ),
                      ),
                      const SizedBox(height: 8),
                    ],
                    Text(
                      'Jumlah porsi',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                        color: AppColors.ink,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [1, 2, 3, 4, 5]
                          .map(
                            (p) => _AiOptionPill(
                              label: '$p porsi',
                              selected: _servings == p,
                              onTap: () {
                                setState(() {
                                  _servings = p;
                                });
                              },
                            ),
                          )
                          .toList(),
                    ),
                    const SizedBox(height: 14),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: _selected.isEmpty
                            ? null
                            : () => _buildRecipe(context),
                        icon: const Icon(Icons.soup_kitchen_rounded, size: 18),
                        label: Text(
                          _selected.isEmpty
                              ? 'Pilih minimal 1 bahan di atas'
                              : 'Buat Resep Sekarang',
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primaryDeep,
                          foregroundColor: Colors.white,
                          disabledBackgroundColor: const Color(0xFFE5E7EB),
                          disabledForegroundColor: AppColors.textTertiary,
                          minimumSize: const Size.fromHeight(48),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AiOptionPill extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _AiOptionPill({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      child: Material(
        color: selected ? AppColors.surfaceAccent : Colors.white,
        borderRadius: BorderRadius.circular(12),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(12),
          child: Container(
            constraints: const BoxConstraints(minHeight: 44),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: selected ? AppColors.primaryDeep : AppColors.border,
                width: selected ? 1.5 : 1,
              ),
            ),
            child: Text(
              label,
              style: GoogleFonts.plusJakartaSans(
                fontSize: 12.5,
                fontWeight: selected ? FontWeight.w700 : FontWeight.w600,
                color: selected ? AppColors.primaryDeep : AppColors.ink,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _AiSheetError extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  const _AiSheetError({required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.error_outline_rounded,
              color: AppColors.danger,
              size: 40,
            ),
            const SizedBox(height: 12),
            Text(
              'Gagal memuat stok kulkas',
              style: GoogleFonts.plusJakartaSans(
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: AppColors.primaryDeep,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              message,
              textAlign: TextAlign.center,
              style: GoogleFonts.plusJakartaSans(
                fontSize: 12.5,
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: onRetry,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primaryDeep,
                foregroundColor: Colors.white,
                minimumSize: const Size(120, 44),
              ),
              child: const Text('Coba Lagi'),
            ),
          ],
        ),
      ),
    );
  }
}

class _AiSheetEmpty extends StatelessWidget {
  final VoidCallback onAddStock;

  const _AiSheetEmpty({required this.onAddStock});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.kitchen_outlined,
              color: AppColors.textSecondary,
              size: 44,
            ),
            const SizedBox(height: 12),
            Text(
              'Kulkas masih kosong',
              style: GoogleFonts.plusJakartaSans(
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: AppColors.primaryDeep,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'Tambahkan dulu bahan di stok kulkas agar AI bisa meracik resep.',
              textAlign: TextAlign.center,
              style: GoogleFonts.plusJakartaSans(
                fontSize: 12.5,
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: onAddStock,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primaryDeep,
                foregroundColor: Colors.white,
                minimumSize: const Size(140, 44),
              ),
              child: const Text('Tambah Stok'),
            ),
          ],
        ),
      ),
    );
  }
}

class _AiSelectChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _AiSelectChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      child: Material(
        color: selected ? AppColors.primaryDeep : AppColors.bgTintLighter,
        borderRadius: BorderRadius.circular(14),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(14),
          child: Container(
            constraints: const BoxConstraints(minHeight: 44),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: selected ? AppColors.primaryDeep : AppColors.border,
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  selected ? Icons.check_circle : Icons.add_circle_outline,
                  size: 16,
                  color: selected ? Colors.white : AppColors.textSecondary,
                ),
                const SizedBox(width: 6),
                Text(
                  label,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                    color: selected ? Colors.white : AppColors.ink,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool active;
  final VoidCallback onTap;

  const _NavItem({
    required this.icon,
    required this.label,
    required this.active,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final color = active ? AppColors.primaryDeep : AppColors.textTertiary;
    return Semantics(
      button: true,
      selected: active,
      label: label,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          constraints: const BoxConstraints(minHeight: 48),
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
          alignment: Alignment.center,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 22, color: color),
              const SizedBox(height: 3),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  label,
                  maxLines: 1,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 12,
                    fontWeight: active ? FontWeight.w700 : FontWeight.w600,
                    color: color,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _HpkStrip extends StatelessWidget {
  final Pregnancy? pregnancy;
  final Child? child;
  final VoidCallback onTap;

  const _HpkStrip({
    required this.pregnancy,
    required this.child,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final int day;
    final double progress;
    final String categoryLabel;
    final String title;
    final String caption;

    if (pregnancy != null) {
      day = pregnancy!.hpkDay;
      progress = pregnancy!.hpkProgress;
      categoryLabel = '1000 HPK · Kehamilan';
      title = pregnancy!.motherName.isNotEmpty
          ? pregnancy!.motherName
          : 'Kehamilan Bunda';
      caption =
          'Minggu ke-${pregnancy!.ageInWeeks} · Trimester ${pregnancy!.trimester}';
    } else if (child != null) {
      day = child!.hpkDay;
      progress = child!.hpkProgress;
      categoryLabel = '1000 HPK · Si Kecil';
      title = child!.name;
      caption = child!.isHpkComplete
          ? 'Masa 1000 HPK sudah selesai'
          : 'Usia ${child!.ageInMonths} bulan';
    } else {
      day = 0;
      progress = 0;
      categoryLabel = '1000 HPK';
      title = 'Mulai pantau hari pertama kehidupan';
      caption = 'Catat HPHT atau tambahkan profil anak.';
    }

    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: AppColors.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          categoryLabel,
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: AppColors.primaryDeep,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.playfairDisplay(
                            fontSize: 17,
                            fontWeight: FontWeight.w700,
                            color: AppColors.ink,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          caption,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 12,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 10),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceAccent,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      day == 0 ? 'Mulai' : 'Hari $day/1000',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                        color: AppColors.primaryDeep,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ),
                ],
              ),
              if (day > 0) ...[
                const SizedBox(height: 12),
                ClipRRect(
                  borderRadius: BorderRadius.circular(9999),
                  child: LinearProgressIndicator(
                    value: progress,
                    minHeight: 7,
                    backgroundColor: AppColors.hairline,
                    valueColor: const AlwaysStoppedAnimation(
                      AppColors.accentOrange,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _FridgeAlertCard extends StatelessWidget {
  final List<Stock> items;

  const _FridgeAlertCard({required this.items});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.border),
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: const Color(0xFFFEF3C7),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(
                  Icons.warning_amber_rounded,
                  size: 18,
                  color: AppColors.calorieIcon,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Peringatan Kulkas',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: AppColors.ink,
                        height: 1.15,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 7,
                          height: 7,
                          decoration: BoxDecoration(
                            color: items.isEmpty
                                ? AppColors.primaryMedium
                                : AppColors.danger,
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 6),
                        Flexible(
                          child: Text(
                            items.isEmpty
                                ? 'Kulkas Aman'
                                : '${items.length} bahan perlu diolah segera',
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: items.isEmpty
                                  ? AppColors.primaryDeep
                                  : AppColors.danger,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              InkWell(
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const NotificationsPage()),
                ),
                borderRadius: BorderRadius.circular(12),
                child: Container(
                  constraints: const BoxConstraints(minHeight: 44),
                  padding: const EdgeInsets.symmetric(horizontal: 6),
                  alignment: Alignment.center,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'Lihat Semua',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: AppColors.primaryDeep,
                        ),
                      ),
                      const SizedBox(width: 2),
                      const Icon(
                        Icons.chevron_right_rounded,
                        size: 18,
                        color: AppColors.primaryDeep,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          if (items.isNotEmpty) ...[
            const SizedBox(height: 14),
            ...items.take(2).map(
                  (e) => Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: _FridgeRow(item: e),
                  ),
                ),
          ] else ...[
            const SizedBox(height: 12),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.bgTintLighter,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.check_circle_rounded,
                    size: 18,
                    color: AppColors.primaryMedium,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Semua bahan di kulkas masih dalam kondisi segar.',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                        color: AppColors.primaryDeep,
                      ),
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
}

class _FridgeRow extends StatelessWidget {
  final Stock item;

  const _FridgeRow({required this.item});

  @override
  Widget build(BuildContext context) {
    final isExpired = item.status == StockStatus.expired;
    final days = item.daysLeft;
    return Row(
      children: [
        IngredientImage(
          imageUrl: item.ingredient.imageUrl,
          name: item.ingredient.name,
          size: 42,
          borderRadius: 10,
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                item.ingredient.name,
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w700,
                  color: AppColors.ink,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                isExpired ? 'Kedaluwarsa' : 'Sisa $days hari lagi',
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 12,
                  fontWeight: isExpired ? FontWeight.w600 : FontWeight.w500,
                  color: isExpired ? AppColors.danger : AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(
            color: AppColors.bgTintLighter,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: AppColors.border),
          ),
          child: Text(
            '${item.quantity.toStringAsFixed(item.quantity % 1 == 0 ? 0 : 1)} ${item.unit}',
            style: GoogleFonts.plusJakartaSans(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: AppColors.ink,
            ),
          ),
        ),
      ],
    );
  }
}

class _AIRecipeBanner extends StatelessWidget {
  final String? childName;
  final bool hasActivePregnancy;
  final VoidCallback onOpenAiSheet;
  final VoidCallback onOpenRecipeLibrary;

  const _AIRecipeBanner({
    this.childName,
    this.hasActivePregnancy = false,
    required this.onOpenAiSheet,
    required this.onOpenRecipeLibrary,
  });

  @override
  Widget build(BuildContext context) {
    final String description;
    if (childName != null) {
      description =
          'Pilih bahan yang ada di kulkas untuk diracik menjadi menu harian $childName atau keluarga.';
    } else if (hasActivePregnancy) {
      description =
          'Pilih bahan yang ada di kulkas untuk diracik menjadi menu harian ibu hamil atau keluarga.';
    } else {
      description =
          'Pilih bahan yang ada di kulkas untuk diracik menjadi menu harian keluarga.';
    }

    return Container(
      decoration: BoxDecoration(
        color: AppColors.surfaceAccent,
        border: Border.all(color: AppColors.border),
        borderRadius: BorderRadius.circular(20),
      ),
      padding: const EdgeInsets.all(18),
      child: Stack(
        children: [
          Positioned(
            right: -14,
            top: -14,
            child: IgnorePointer(
              child: Icon(
                Icons.soup_kitchen_rounded,
                size: 96,
                color: AppColors.primaryDeep.withValues(alpha: 0.08),
              ),
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Racik Resep dari Kulkas',
                style: GoogleFonts.playfairDisplay(
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                  color: AppColors.primaryDeep,
                  height: 1.15,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                description,
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 12.5,
                  color: AppColors.textSecondary,
                  height: 1.45,
                ),
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: onOpenAiSheet,
                  icon: const Icon(Icons.soup_kitchen_rounded, size: 18),
                  label: Text(
                    'Racik Resep dengan AI',
                    style: GoogleFonts.plusJakartaSans(
                      fontWeight: FontWeight.w700,
                      fontSize: 13.5,
                    ),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primaryDeep,
                    foregroundColor: Colors.white,
                    minimumSize: const Size.fromHeight(48),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 4,
                alignment: WrapAlignment.spaceBetween,
                children: [
                  TextButton.icon(
                    onPressed: onOpenRecipeLibrary,
                    style: TextButton.styleFrom(
                      foregroundColor: AppColors.primaryDeep,
                      minimumSize: const Size(0, 44),
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                    ),
                    icon: const Icon(Icons.menu_book_rounded, size: 16),
                    label: Text(
                      'Pustaka Resep',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  TextButton.icon(
                    onPressed: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const CookingHistoryPage(),
                      ),
                    ),
                    style: TextButton.styleFrom(
                      foregroundColor: AppColors.primaryDeep,
                      minimumSize: const Size(0, 44),
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                    ),
                    icon: const Icon(Icons.history_rounded, size: 16),
                    label: Text(
                      'Riwayat Memasak',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _InventorySection extends StatelessWidget {
  final DashboardSummary summary;
  final VoidCallback onAddStock;
  final VoidCallback onOpenStock;

  const _InventorySection({
    required this.summary,
    required this.onAddStock,
    required this.onOpenStock,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _SectionHeader(
          icon: Icons.kitchen_rounded,
          iconColor: AppColors.primaryDeep,
          iconBg: AppColors.surfaceAccent,
          title: 'Ringkasan Bahan Kulkas',
          trailing: Semantics(
            button: true,
            label: 'Tambah Bahan',
            child: InkWell(
              onTap: onAddStock,
              borderRadius: BorderRadius.circular(14),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
                constraints: const BoxConstraints(minHeight: 44),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: AppColors.primaryDeep,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.add, size: 16, color: Colors.white),
                    const SizedBox(width: 4),
                    Text(
                      'Tambah Bahan',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 12),
        if (summary.recentStocks.isNotEmpty)
          LayoutBuilder(
            builder: (context, constraints) {
              final cols = constraints.maxWidth >= 680
                  ? 4
                  : (constraints.maxWidth >= 340 ? 2 : 1);
              const gap = 10.0;
              final itemWidth =
                  (constraints.maxWidth - gap * (cols - 1)) / cols;

              return Wrap(
                spacing: gap,
                runSpacing: gap,
                children: summary.recentStocks.map((s) {
                  final isExpiring =
                      s.status == StockStatus.expiring ||
                      s.status == StockStatus.expired;
                  return SizedBox(
                    width: itemWidth,
                    child: _InvCard(
                      icon: isExpiring
                          ? Icons.warning_amber_rounded
                          : Icons.egg_alt,
                      imageUrl: s.ingredient.imageUrl,
                      title: s.ingredient.name,
                      subtitle:
                          '${s.quantity.toStringAsFixed(s.quantity % 1 == 0 ? 0 : 1)} ${s.unit}${s.expiryDate != null ? ' • ${_shortDate(s.expiryDate!)}' : ''}',
                      highlight: isExpiring,
                      onTap: onOpenStock,
                    ),
                  );
                }).toList(),
              );
            },
          )
        else
          _InventoryEmpty(
            total: summary.totalStocks,
            onAdd: onAddStock,
            onOpen: onOpenStock,
          ),
        if (summary.totalStocks > 0)
          Padding(
            padding: const EdgeInsets.only(top: 10),
            child: Align(
              alignment: Alignment.centerRight,
              child: InkWell(
                onTap: onOpenStock,
                borderRadius: BorderRadius.circular(10),
                child: Container(
                  constraints: const BoxConstraints(minHeight: 44),
                  padding: const EdgeInsets.symmetric(horizontal: 6),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'Lihat Semua ${summary.totalStocks} Bahan',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w700,
                          color: AppColors.primaryDeep,
                        ),
                      ),
                      const SizedBox(width: 2),
                      const Icon(
                        Icons.chevron_right_rounded,
                        size: 18,
                        color: AppColors.primaryDeep,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }

  String _shortDate(DateTime d) => '${d.day}/${d.month}';
}

class _InventoryEmpty extends StatelessWidget {
  final int total;
  final VoidCallback onAdd;
  final VoidCallback onOpen;

  const _InventoryEmpty({
    required this.total,
    required this.onAdd,
    required this.onOpen,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.border),
      ),
      child: total > 0
          ? Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: AppColors.surfaceAccent,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(
                    Icons.inventory_2_outlined,
                    color: AppColors.primaryDeep,
                    size: 22,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    '$total bahan tersedia di kulkas. Lihat detail dan status kedaluwarsanya.',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 12.5,
                      color: AppColors.textSecondary,
                      height: 1.4,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                OutlinedButton(
                  onPressed: onOpen,
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.primaryDeep,
                    side: const BorderSide(color: AppColors.primaryDeep),
                    minimumSize: const Size(0, 44),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 10,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: Text(
                    'Lihat Stok',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: const Color(0xFFFEF3C7),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(
                    Icons.kitchen_outlined,
                    color: AppColors.calorieIcon,
                    size: 22,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  'Kulkas masih kosong',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: AppColors.primaryDeep,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Tambahkan bahan pertama supaya stok terpantau dan resep harian bisa disusun dari isi kulkas.',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 12.5,
                    color: AppColors.textSecondary,
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 14),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: onAdd,
                    icon: const Icon(Icons.add, size: 18),
                    label: Text(
                      'Tambah Bahan Pertama',
                      style: GoogleFonts.plusJakartaSans(
                        fontWeight: FontWeight.w700,
                        fontSize: 13.5,
                      ),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primaryDeep,
                      foregroundColor: Colors.white,
                      minimumSize: const Size.fromHeight(46),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ),
              ],
            ),
    );
  }
}

class _InvCard extends StatelessWidget {
  final IconData icon;
  final String? imageUrl;
  final String title;
  final String subtitle;
  final bool highlight;
  final VoidCallback? onTap;

  const _InvCard({
    required this.icon,
    this.imageUrl,
    required this.title,
    required this.subtitle,
    this.highlight = false,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final image = imageUrl;
    return Material(
      color: highlight ? const Color(0xFFFEF2F2) : Colors.white,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: highlight ? const Color(0xFFFCA5A5) : AppColors.border,
            ),
          ),
          child: Row(
            children: [
              if (image == null || image.isEmpty)
                Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    color: highlight
                        ? const Color(0xFFFEE2E2)
                        : AppColors.surfaceAccent,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  alignment: Alignment.center,
                  child: Icon(
                    icon,
                    size: 20,
                    color: highlight ? AppColors.danger : AppColors.primaryDeep,
                  ),
                )
              else
                IngredientImage(
                  imageUrl: image,
                  name: title,
                  size: 38,
                  borderRadius: 10,
                ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: AppColors.ink,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 12,
                        color: highlight
                            ? const Color(0xFFB91C1C)
                            : AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DailyTipCard extends StatelessWidget {
  const _DailyTipCard();

  static const _tips = [
    'Variasikan protein hewani sepanjang minggu: telur, ikan, dan daging bergantian.',
    'Cek kedaluwarsa tiap awal minggu, lalu olah bahan yang paling dulu habis.',
    'Sisipkan satu sayuran berwarna hijau tua di menu hari ini untuk zat besi si kecil.',
    'Olah sisa lauk semalam jadi sarapan, supaya bahan di kulkas tidak terbuang.',
    'Bumbui dengan rempah dan perasan jeruk dulu sebelum menambah garam dapur.',
    'Padukan karbohidrat utuh seperti beras merah atau kacang hijau di menu keluarga.',
    'Tawarkan camilan buah potong di sela makan, bukan camilan manis kemasan.',
  ];

  @override
  Widget build(BuildContext context) {
    final tip = _tips[DateTime.now().weekday - 1];
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFFFFBEB),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFFDE68A)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: AppColors.calorieIcon,
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(
              Icons.lightbulb_outline_rounded,
              size: 20,
              color: Colors.white,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Tips Hari Ini',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: const Color(0xFF92400E),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  tip,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 12.5,
                    color: const Color(0xFF78350F),
                    height: 1.45,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
