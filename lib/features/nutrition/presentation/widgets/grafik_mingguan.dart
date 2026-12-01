import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';

import '../../../../core/theme/app_colors.dart';
import '../../domain/entities/food_log.dart';
import '../../domain/utils/nutrition_helpers.dart';
import 'baris_makanan.dart';

class GrafikMingguan extends StatelessWidget {
  final WeeklySummary summary;
  final ValueChanged<FoodLog> onEditLog;
  final ValueChanged<FoodLog> onDeleteLog;

  const GrafikMingguan({
    super.key,
    required this.summary,
    required this.onEditLog,
    required this.onDeleteLog,
  });

  @override
  Widget build(BuildContext context) {
    final df = DateFormat('d MMM', 'id');
    final maxCal = summary.maxCalories;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          margin: const EdgeInsets.symmetric(horizontal: 16),
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: AppColors.cardWhite,
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: AppColors.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      'Kalori per Hari (7 Hari Terakhir)',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: AppColors.primaryDeep,
                      ),
                    ),
                  ),
                  Text(
                    '${df.format(summary.startDate)} - ${df.format(summary.endDate)}',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textTertiary,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                'Tinggi grafik menyesuaikan kalori tertinggi dari catatan Anda sendiri. Tanda "-" berarti belum ada catatan pada hari tersebut.',
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 12,
                  color: AppColors.textSecondary,
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 18),
              SizedBox(
                height: 165,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    for (final point in summary.dailyPoints)
                      Expanded(
                        child: _DayBarItem(
                          point: point,
                          maxCalories: maxCal,
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Text(
            'Rincian Catatan 7 Hari Terakhir',
            style: GoogleFonts.plusJakartaSans(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: AppColors.primaryDeep,
            ),
          ),
        ),
        const SizedBox(height: 8),
        for (final point in summary.dailyPoints.reversed)
          if (point.hasLogs)
            for (final log in point.logs)
              BarisMakanan(
                log: log,
                showDate: true,
                onEdit: () => onEditLog(log),
                onDelete: () => onDeleteLog(log),
              ),
      ],
    );
  }
}

class _DayBarItem extends StatelessWidget {
  final DailyCaloriePoint point;
  final double maxCalories;

  const _DayBarItem({
    required this.point,
    required this.maxCalories,
  });

  @override
  Widget build(BuildContext context) {
    final hasLogs = point.hasLogs;
    final cal = point.calories;
    final valLabel = !hasLogs
        ? '-'
        : (cal == null ? '?' : cal.toStringAsFixed(0));

    final double ratio = (!hasLogs || cal == null || maxCalories <= 0)
        ? 0.08
        : (cal / maxCalories).clamp(0.12, 1.0);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 3),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          Text(
            valLabel,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: GoogleFonts.plusJakartaSans(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: hasLogs ? const Color(0xFF24642E) : AppColors.textTertiary,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
          const SizedBox(height: 6),
          Expanded(
            child: Align(
              alignment: Alignment.bottomCenter,
              child: FractionallySizedBox(
                heightFactor: ratio,
                child: Container(
                  width: 18,
                  decoration: BoxDecoration(
                    gradient: hasLogs && cal != null && cal > 0
                        ? const LinearGradient(
                            colors: [Color(0xFF7BD08F), Color(0xFF1F8A43)],
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                          )
                        : null,
                    color: (!hasLogs || cal == null || cal <= 0)
                        ? const Color(0xFFE4ECE6)
                        : null,
                    borderRadius: BorderRadius.circular(999),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            point.dayLabel,
            style: GoogleFonts.plusJakartaSans(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: AppColors.textSecondary,
            ),
          ),
          Text(
            '${point.date.day}',
            style: GoogleFonts.plusJakartaSans(
              fontSize: 12,
              color: AppColors.textTertiary,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ],
      ),
    );
  }
}

class TabelTrenBulanan extends StatelessWidget {
  final MonthlySummary summary;

  const TabelTrenBulanan({
    super.key,
    required this.summary,
  });

  @override
  Widget build(BuildContext context) {
    final monthName = DateFormat('MMMM yyyy', 'id')
        .format(DateTime(summary.year, summary.month, 1));

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.cardWhite,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Tren Bulanan ($monthName)',
            style: GoogleFonts.plusJakartaSans(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: AppColors.primaryDeep,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Ringkasan dibagi per blok 7 hari (M1 s.d. akhir bulan). Rata-rata kalori dihitung hanya dari hari yang memiliki catatan.',
            style: GoogleFonts.plusJakartaSans(
              fontSize: 12,
              color: AppColors.textSecondary,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 14),
          Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppColors.borderLight),
            ),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: DataTable(
                headingRowColor: WidgetStateProperty.all(AppColors.bgTintLight),
                columnSpacing: 20,
                columns: [
                  _col('Blok'),
                  _col('Rentang Tgl'),
                  _col('Hari Tercatat'),
                  _col('Rata-rata Kalori/Hari'),
                  _col('Total Protein'),
                  _col('Total Karbo'),
                  _col('Total Lemak'),
                ],
                rows: [
                  for (final b in summary.blocks)
                    DataRow(
                      cells: [
                        _cell('M${b.blockNumber}', bold: true),
                        _cell('${b.startDay}-${b.endDay}'),
                        _cell('${b.daysWithRecords} hari'),
                        _cell(
                          b.averageCaloriesPerRecordedDay != null
                              ? '${b.averageCaloriesPerRecordedDay!.toStringAsFixed(0)} kkal'
                              : 'Belum ada data',
                          bold: b.averageCaloriesPerRecordedDay != null,
                        ),
                        _cell(_macroText(b.totals.protein, b.daysWithRecords)),
                        _cell(
                          _macroText(b.totals.karbohidrat, b.daysWithRecords),
                        ),
                        _cell(_macroText(b.totals.lemak, b.daysWithRecords)),
                      ],
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _macroText(double? val, int days) {
    if (days == 0) return '-';
    if (val == null) return 'Belum diisi';
    return '${val.toStringAsFixed(1)} g';
  }

  DataColumn _col(String label) {
    return DataColumn(
      label: Text(
        label,
        style: GoogleFonts.plusJakartaSans(
          fontSize: 12,
          fontWeight: FontWeight.w700,
          color: AppColors.primaryDeep,
        ),
      ),
    );
  }

  DataCell _cell(String text, {bool bold = false}) {
    return DataCell(
      Text(
        text,
        style: GoogleFonts.plusJakartaSans(
          fontSize: 12.5,
          fontWeight: bold ? FontWeight.w700 : FontWeight.w500,
          color: AppColors.ink,
          fontFeatures: const [FontFeature.tabularFigures()],
        ),
      ),
    );
  }
}
