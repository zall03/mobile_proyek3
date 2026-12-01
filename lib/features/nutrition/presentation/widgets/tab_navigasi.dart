import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../core/theme/app_colors.dart';
import '../../domain/utils/nutrition_helpers.dart';

class TabNavigasi extends StatelessWidget {
  final NutritionPeriod activePeriod;
  final ValueChanged<NutritionPeriod> onSelectPeriod;

  const TabNavigasi({
    super.key,
    required this.activePeriod,
    required this.onSelectPeriod,
  });

  @override
  Widget build(BuildContext context) {
    const items = [
      (NutritionPeriod.harian, 'Harian'),
      (NutritionPeriod.mingguan, 'Mingguan'),
      (NutritionPeriod.bulanan, 'Tren Bulanan'),
    ];

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.all(6),
      decoration: BoxDecoration(
        color: const Color(0xFFE6EFE8),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0x1414301B)),
      ),
      child: Row(
        children: [
          for (int i = 0; i < items.length; i++) ...[
            if (i > 0) const SizedBox(width: 6),
            Expanded(
              child: _TabButton(
                label: items[i].$2,
                active: activePeriod == items[i].$1,
                onTap: () => onSelectPeriod(items[i].$1),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _TabButton extends StatelessWidget {
  final String label;
  final bool active;
  final VoidCallback onTap;

  const _TabButton({
    required this.label,
    required this.active,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: active,
      label: 'Tab $label',
      child: Material(
        color: active ? AppColors.primaryDeep : Colors.transparent,
        borderRadius: BorderRadius.circular(13),
        elevation: active ? 2 : 0,
        shadowColor: AppColors.primaryDeep.withValues(alpha: 0.4),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(13),
          child: Container(
            constraints: const BoxConstraints(minHeight: 44),
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
            alignment: Alignment.center,
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: GoogleFonts.plusJakartaSans(
                fontSize: 12.5,
                fontWeight: FontWeight.w700,
                color: active ? Colors.white : AppColors.textSecondary,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
