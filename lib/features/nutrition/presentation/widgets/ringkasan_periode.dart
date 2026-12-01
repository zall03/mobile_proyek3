import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../core/theme/app_colors.dart';
import '../../domain/utils/nutrition_helpers.dart';

class RingkasanPeriode extends StatelessWidget {
  final NutritionPeriod period;
  final NutritionMode mode;
  final MacroTotals totals;
  final AkgReference? akgReference;
  final int? recordedDaysCount;

  const RingkasanPeriode({
    super.key,
    required this.period,
    required this.mode,
    required this.totals,
    this.akgReference,
    this.recordedDaysCount,
  });

  @override
  Widget build(BuildContext context) {
    final periodTitle = switch (period) {
      NutritionPeriod.harian => 'ASUPAN TERCATAT HARI INI',
      NutritionPeriod.mingguan => 'TOTAL ASUPAN 7 HARI TERAKHIR',
      NutritionPeriod.bulanan => 'TOTAL ASUPAN BULAN BERJALAN',
    };

    final kaloriStr = totals.kalori != null
        ? totals.kalori!.toStringAsFixed(0)
        : (totals.totalCount == 0 ? '0' : '-');

    String comparisonText;
    if (period == NutritionPeriod.harian) {
      if (mode == NutritionMode.anak && akgReference != null) {
        comparisonText =
            '$kaloriStr kkal tercatat · Acuan harian ${akgReference!.energi.toStringAsFixed(0)} kkal';
      } else if (mode == NutritionMode.menyusui && akgReference != null) {
        comparisonText =
            '$kaloriStr kkal tercatat pada ibu · Acuan bayi ${akgReference!.energi.toStringAsFixed(0)} kkal (dipenuhi lewat ASI)';
      } else {
        comparisonText = '$kaloriStr kkal tercatat hari ini';
      }
    } else if (period == NutritionPeriod.mingguan) {
      final days = recordedDaysCount ?? 0;
      comparisonText = '$days dari 7 hari punya catatan makanan';
    } else {
      final days = recordedDaysCount ?? 0;
      comparisonText = '$days hari tercatat pada bulan berjalan';
    }

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: AppColors.cardWhite,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: [
          Text(
            periodTitle,
            textAlign: TextAlign.center,
            style: GoogleFonts.plusJakartaSans(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.8,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 16),
          Container(
            width: 176,
            height: 176,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: AppColors.bgTintLighter,
              border: Border.all(
                color: AppColors.border,
                width: 8,
              ),
            ),
            alignment: Alignment.center,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    kaloriStr,
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 38,
                      fontWeight: FontWeight.w700,
                      color: AppColors.primaryDeep,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                  Text(
                    'kkal tercatat',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceAccent,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      '${totals.totalCount} CATATAN MAKAN',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: const Color(0xFF176B26),
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),
          Text(
            comparisonText,
            textAlign: TextAlign.center,
            style: GoogleFonts.plusJakartaSans(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: AppColors.ink,
            ),
          ),
          if (totals.hasIncompleteLogs) ...[
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: const Color(0xFFF8FAFC),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFFE2E8F0)),
              ),
              child: Text(
                'Dihitung dari ${totals.withNutritionCount} dari ${totals.totalCount} catatan yang punya data gizi.',
                textAlign: TextAlign.center,
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 12,
                  color: AppColors.textTertiary,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
