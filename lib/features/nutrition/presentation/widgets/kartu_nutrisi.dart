import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../core/theme/app_colors.dart';
import '../../domain/utils/nutrition_helpers.dart';

class GridKartuNutrisi extends StatelessWidget {
  final MacroTotals totals;
  final AkgReference? akgReference;
  final NutritionPeriod period;
  final NutritionMode mode;

  const GridKartuNutrisi({
    super.key,
    required this.totals,
    required this.akgReference,
    required this.period,
    required this.mode,
  });

  @override
  Widget build(BuildContext context) {
    final periodLabel = switch (period) {
      NutritionPeriod.harian => 'Hari Ini',
      NutritionPeriod.mingguan => '7 Hari',
      NutritionPeriod.bulanan => 'Bulan Ini',
    };

    final showAkgRef =
        period == NutritionPeriod.harian &&
        mode == NutritionMode.anak &&
        akgReference != null;

    final cards = [
      KartuNutrisiData(
        title: 'Kalori ($periodLabel)',
        value: _formatValue(totals.kalori, totals.totalCount, decimals: 0),
        unit: 'kkal',
        subtitle: _buildSubtitle(
          value: totals.kalori,
          totalLogs: totals.totalCount,
          akgValue: showAkgRef ? akgReference!.energi : null,
          unit: 'kkal',
        ),
        icon: Icons.local_fire_department_rounded,
        iconColor: AppColors.calorieIcon,
        bgStart: const Color(0xFFFFF4E2),
        bgEnd: const Color(0xFFFFE1B5),
      ),
      KartuNutrisiData(
        title: 'Protein ($periodLabel)',
        value: _formatValue(totals.protein, totals.totalCount, decimals: 1),
        unit: 'g',
        subtitle: _buildSubtitle(
          value: totals.protein,
          totalLogs: totals.totalCount,
          akgValue: showAkgRef ? akgReference!.protein : null,
          unit: 'g',
        ),
        icon: Icons.egg_alt_rounded,
        iconColor: AppColors.proteinIcon,
        bgStart: const Color(0xFFFFECEB),
        bgEnd: const Color(0xFFFFD0D0),
      ),
      KartuNutrisiData(
        title: 'Karbohidrat ($periodLabel)',
        value: _formatValue(totals.karbohidrat, totals.totalCount, decimals: 1),
        unit: 'g',
        subtitle: _buildSubtitle(
          value: totals.karbohidrat,
          totalLogs: totals.totalCount,
          akgValue: showAkgRef ? akgReference!.karbohidrat : null,
          unit: 'g',
        ),
        icon: Icons.grain_rounded,
        iconColor: AppColors.carbIcon,
        bgStart: const Color(0xFFFFF6D2),
        bgEnd: const Color(0xFFFFE795),
      ),
      KartuNutrisiData(
        title: 'Lemak ($periodLabel)',
        value: _formatValue(totals.lemak, totals.totalCount, decimals: 1),
        unit: 'g',
        subtitle: _buildSubtitle(
          value: totals.lemak,
          totalLogs: totals.totalCount,
          akgValue: showAkgRef ? akgReference!.lemak : null,
          unit: 'g',
        ),
        icon: Icons.water_drop_rounded,
        iconColor: AppColors.fatIcon,
        bgStart: const Color(0xFFE6F3FF),
        bgEnd: const Color(0xFFC8E2FB),
      ),
      KartuNutrisiData(
        title: 'Serat ($periodLabel)',
        value: _formatValue(totals.serat, totals.totalCount, decimals: 1),
        unit: 'g',
        subtitle: _buildSubtitle(
          value: totals.serat,
          totalLogs: totals.totalCount,
          akgValue: showAkgRef ? akgReference!.serat : null,
          unit: 'g',
        ),
        icon: Icons.eco_rounded,
        iconColor: AppColors.fiberIcon,
        bgStart: const Color(0xFFE6F9EA),
        bgEnd: const Color(0xFFC4EFD0),
      ),
    ];

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final cols = constraints.maxWidth >= 900
              ? 3
              : (constraints.maxWidth >= 560 ? 2 : 1);
          const gap = 12.0;
          final width = (constraints.maxWidth - gap * (cols - 1)) / cols;

          return Wrap(
            spacing: gap,
            runSpacing: gap,
            children: [
              for (final item in cards)
                SizedBox(
                  width: width,
                  child: KartuNutrisi(data: item),
                ),
            ],
          );
        },
      ),
    );
  }

  String _formatValue(double? val, int totalLogs, {required int decimals}) {
    if (val == null) {
      return totalLogs == 0 ? '0' : '-';
    }
    if (decimals == 0 || val == val.roundToDouble()) {
      return val.toStringAsFixed(0);
    }
    return val.toStringAsFixed(decimals);
  }

  String _buildSubtitle({
    required double? value,
    required int totalLogs,
    required double? akgValue,
    required String unit,
  }) {
    final recordedText = totalLogs == 0
        ? 'Belum ada catatan'
        : (value == null
            ? 'Gizi belum diisi pada catatan'
            : '${_formatValue(value, totalLogs, decimals: 1)} $unit tercatat');

    if (akgValue != null) {
      return '$recordedText · Acuan harian ${akgValue.toStringAsFixed(0)} $unit';
    }
    return recordedText;
  }
}

class KartuNutrisiData {
  final String title;
  final String value;
  final String unit;
  final String subtitle;
  final IconData icon;
  final Color iconColor;
  final Color bgStart;
  final Color bgEnd;

  const KartuNutrisiData({
    required this.title,
    required this.value,
    required this.unit,
    required this.subtitle,
    required this.icon,
    required this.iconColor,
    required this.bgStart,
    required this.bgEnd,
  });
}

class KartuNutrisi extends StatelessWidget {
  final KartuNutrisiData data;

  const KartuNutrisi({
    super.key,
    required this.data,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.cardWhite,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: AppColors.borderLight),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF14301B).withValues(alpha: 0.05),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [data.bgStart, data.bgEnd],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(13),
            ),
            alignment: Alignment.center,
            child: Icon(
              data.icon,
              size: 22,
              color: data.iconColor,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  data.title,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textTertiary,
                  ),
                ),
                const SizedBox(height: 4),
                RichText(
                  text: TextSpan(
                    children: [
                      TextSpan(
                        text: data.value,
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 24,
                          fontWeight: FontWeight.w700,
                          color: AppColors.ink,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                      TextSpan(
                        text: ' ${data.unit}',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  data.subtitle,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 12,
                    color: AppColors.textTertiary,
                    height: 1.35,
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
