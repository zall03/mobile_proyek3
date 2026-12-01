import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';

import '../../../../core/theme/app_colors.dart';
import '../../domain/entities/food_log.dart';

class BarisMakanan extends StatelessWidget {
  final FoodLog log;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  final bool showDate;

  const BarisMakanan({
    super.key,
    required this.log,
    required this.onEdit,
    required this.onDelete,
    this.showDate = false,
  });

  @override
  Widget build(BuildContext context) {
    final porsiStr = log.porsi == log.porsi.roundToDouble()
        ? log.porsi.toStringAsFixed(0)
        : log.porsi.toStringAsFixed(1);
    final datePrefix = showDate
        ? '${DateFormat('d MMM', 'id').format(log.tanggalKonsumsi)} · '
        : '';
    final sumberLabel = switch (log.sumber) {
      'bahan' => ' · Dari bahan',
      'resep_ai' => ' · Dari resep',
      _ => '',
    };

    final macroSummary = _buildMacroDetails();

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 5),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFFBFDFB),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.borderLight),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(
                      log.namaMakanan,
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: AppColors.ink,
                      ),
                    ),
                    _buildCalorieBadge(),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  '$datePrefix${log.waktuMakan} · $porsiStr porsi$sumberLabel',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 12,
                    color: AppColors.textTertiary,
                  ),
                ),
                if (macroSummary != null) ...[
                  const SizedBox(height: 6),
                  Text(
                    macroSummary,
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 12,
                      color: AppColors.textSecondary,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(width: 8),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Semantics(
                button: true,
                label: 'Ubah catatan ${log.namaMakanan}',
                child: IconButton(
                  onPressed: onEdit,
                  tooltip: 'Ubah catatan',
                  constraints: const BoxConstraints(
                    minWidth: 44,
                    minHeight: 44,
                  ),
                  icon: const Icon(
                    Icons.edit_outlined,
                    size: 20,
                    color: AppColors.primaryDeep,
                  ),
                ),
              ),
              Semantics(
                button: true,
                label: 'Hapus catatan ${log.namaMakanan}',
                child: IconButton(
                  onPressed: onDelete,
                  tooltip: 'Hapus catatan',
                  constraints: const BoxConstraints(
                    minWidth: 44,
                    minHeight: 44,
                  ),
                  icon: const Icon(
                    Icons.delete_outline_rounded,
                    size: 20,
                    color: AppColors.danger,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildCalorieBadge() {
    if (!log.hasNutritionData || log.kaloriKcal == null) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(
          color: const Color(0xFFF1F5F9),
          borderRadius: BorderRadius.circular(999),
        ),
        child: Text(
          log.hasNutritionData ? 'Kalori belum diisi' : 'Gizi belum diisi',
          style: GoogleFonts.plusJakartaSans(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: const Color(0xFF475569),
          ),
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.surfaceAccent,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        '${log.kaloriKcal!.toStringAsFixed(0)} kkal',
        style: GoogleFonts.plusJakartaSans(
          fontSize: 12,
          fontWeight: FontWeight.w700,
          color: const Color(0xFF176B26),
          fontFeatures: const [FontFeature.tabularFigures()],
        ),
      ),
    );
  }

  String? _buildMacroDetails() {
    final parts = <String>[];
    if (log.proteinG != null) {
      parts.add('Protein ${_fmt(log.proteinG!)}g');
    }
    if (log.karbohidratG != null) {
      parts.add('Karbo ${_fmt(log.karbohidratG!)}g');
    }
    if (log.lemakG != null) {
      parts.add('Lemak ${_fmt(log.lemakG!)}g');
    }
    if (log.seratG != null) {
      parts.add('Serat ${_fmt(log.seratG!)}g');
    }
    if (parts.isEmpty) return null;
    return parts.join(' · ');
  }

  String _fmt(double v) =>
      v == v.roundToDouble() ? v.toStringAsFixed(0) : v.toStringAsFixed(1);
}
