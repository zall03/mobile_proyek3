import 'package:equatable/equatable.dart';

import '../../../../core/utils/hpk.dart';
import '../../../recipe/domain/entities/recipe.dart';
import '../../../stock/domain/entities/ingredient.dart';
import '../entities/food_log.dart';

enum NutritionMode { ibu, menyusui, anak }

enum NutritionPeriod { harian, mingguan, bulanan }

const List<String> kWaktuMakanOptions = [
  'Sarapan',
  'Makan siang',
  'Makan malam',
  'Selingan',
];

class AkgReference extends Equatable {
  final String label;
  final int minMonths;
  final int maxMonths;
  final double energi;
  final double protein;
  final double lemak;
  final double karbohidrat;
  final double? serat;
  final String catatan;
  final String sumber;

  const AkgReference({
    required this.label,
    required this.minMonths,
    required this.maxMonths,
    required this.energi,
    required this.protein,
    required this.lemak,
    required this.karbohidrat,
    this.serat,
    required this.catatan,
    this.sumber = 'Permenkes RI No. 28 Tahun 2019',
  });

  @override
  List<Object?> get props => [
        label,
        minMonths,
        maxMonths,
        energi,
        protein,
        lemak,
        karbohidrat,
        serat,
        catatan,
        sumber,
      ];
}

const List<AkgReference> kChildAkgGroups = [
  AkgReference(
    label: '0-5 bulan',
    minMonths: 0,
    maxMonths: 5,
    energi: 550,
    protein: 9,
    lemak: 31,
    karbohidrat: 59,
    serat: null,
    catatan:
        'Pada usia ini, kebutuhan zat gizi terutama dipenuhi melalui ASI. Catatan makanan pendamping saja tidak mewakili seluruh asupan bayi.',
  ),
  AkgReference(
    label: '6-11 bulan',
    minMonths: 6,
    maxMonths: 11,
    energi: 800,
    protein: 15,
    lemak: 35,
    karbohidrat: 105,
    serat: 11,
    catatan:
        'ASI tetap dilanjutkan dan MP-ASI diberikan sesuai usia. Catatan makanan mungkin belum mencakup ASI, susu, atau seluruh porsi yang dikonsumsi.',
  ),
  AkgReference(
    label: '1-3 tahun',
    minMonths: 12,
    maxMonths: 35,
    energi: 1350,
    protein: 20,
    lemak: 45,
    karbohidrat: 215,
    serat: 19,
    catatan:
        'Ini merupakan acuan AKG kelompok umur 1-3 tahun, bukan target klinis individual.',
  ),
];

int? calculateAgeInCalendarMonths(DateTime? birthDate, {DateTime? now}) {
  if (birthDate == null) return null;
  final birth = dateOnly(birthDate);
  final today = dateOnly(now ?? DateTime.now());
  if (today.isBefore(birth)) return 0;
  final months = (today.year - birth.year) * 12 +
      (today.month - birth.month) -
      (today.day < birth.day ? 1 : 0);
  return months < 0 ? 0 : months;
}

AkgReference? getAkgForChildMonths(int? ageInMonths) {
  if (ageInMonths == null || ageInMonths < 0 || ageInMonths > 35) {
    return null;
  }
  for (final group in kChildAkgGroups) {
    if (ageInMonths >= group.minMonths && ageInMonths <= group.maxMonths) {
      return group;
    }
  }
  return null;
}

class MacroTotals extends Equatable {
  final double? kalori;
  final double? protein;
  final double? karbohidrat;
  final double? lemak;
  final double? serat;
  final int totalCount;
  final int withNutritionCount;

  const MacroTotals({
    this.kalori,
    this.protein,
    this.karbohidrat,
    this.lemak,
    this.serat,
    required this.totalCount,
    required this.withNutritionCount,
  });

  bool get hasIncompleteLogs =>
      totalCount > 0 && withNutritionCount < totalCount;

  @override
  List<Object?> get props => [
        kalori,
        protein,
        karbohidrat,
        lemak,
        serat,
        totalCount,
        withNutritionCount,
      ];
}

MacroTotals sumMacros(List<FoodLog> logs) {
  if (logs.isEmpty) {
    return const MacroTotals(totalCount: 0, withNutritionCount: 0);
  }

  double sumKalori = 0;
  double sumProtein = 0;
  double sumKarbo = 0;
  double sumLemak = 0;
  double sumSerat = 0;

  bool hasKalori = false;
  bool hasProtein = false;
  bool hasKarbo = false;
  bool hasLemak = false;
  bool hasSerat = false;

  int withNutrition = 0;

  for (final log in logs) {
    if (log.hasNutritionData) {
      withNutrition++;
    }
    if (log.kaloriKcal != null) {
      sumKalori += log.kaloriKcal!;
      hasKalori = true;
    }
    if (log.proteinG != null) {
      sumProtein += log.proteinG!;
      hasProtein = true;
    }
    if (log.karbohidratG != null) {
      sumKarbo += log.karbohidratG!;
      hasKarbo = true;
    }
    if (log.lemakG != null) {
      sumLemak += log.lemakG!;
      hasLemak = true;
    }
    if (log.seratG != null) {
      sumSerat += log.seratG!;
      hasSerat = true;
    }
  }

  return MacroTotals(
    kalori: hasKalori ? sumKalori : null,
    protein: hasProtein ? sumProtein : null,
    karbohidrat: hasKarbo ? sumKarbo : null,
    lemak: hasLemak ? sumLemak : null,
    serat: hasSerat ? sumSerat : null,
    totalCount: logs.length,
    withNutritionCount: withNutrition,
  );
}

DateTime startOfSevenDays(DateTime today) =>
    dateOnly(today).subtract(const Duration(days: 6));

DateTime startOfCurrentMonth(DateTime today) =>
    DateTime(today.year, today.month, 1);

DateTime endOfCurrentMonth(DateTime today) =>
    DateTime(today.year, today.month + 1, 0);

DateTime queryRangeStart(DateTime today) {
  final weekStart = startOfSevenDays(today);
  final monthStart = startOfCurrentMonth(today);
  return weekStart.isBefore(monthStart) ? weekStart : monthStart;
}

bool isSameCalendarDate(DateTime a, DateTime b) =>
    a.year == b.year && a.month == b.month && a.day == b.day;

class DailyCaloriePoint extends Equatable {
  final DateTime date;
  final String dayLabel;
  final double? calories;
  final List<FoodLog> logs;

  const DailyCaloriePoint({
    required this.date,
    required this.dayLabel,
    required this.calories,
    required this.logs,
  });

  bool get hasLogs => logs.isNotEmpty;

  @override
  List<Object?> get props => [date, dayLabel, calories, logs];
}

class WeeklySummary extends Equatable {
  final DateTime startDate;
  final DateTime endDate;
  final int daysWithRecords;
  final List<DailyCaloriePoint> dailyPoints;
  final MacroTotals totals;

  const WeeklySummary({
    required this.startDate,
    required this.endDate,
    required this.daysWithRecords,
    required this.dailyPoints,
    required this.totals,
  });

  double get maxCalories {
    double maxVal = 0;
    for (final p in dailyPoints) {
      final c = p.calories ?? 0;
      if (c > maxVal) maxVal = c;
    }
    return maxVal;
  }

  @override
  List<Object?> get props => [
        startDate,
        endDate,
        daysWithRecords,
        dailyPoints,
        totals,
      ];
}

const List<String> _weekdayLabelsId = [
  'Sen',
  'Sel',
  'Rab',
  'Kam',
  'Jum',
  'Sab',
  'Min',
];

WeeklySummary buildWeeklySummary(List<FoodLog> allLogs, DateTime today) {
  final end = dateOnly(today);
  final start = startOfSevenDays(end);

  final weekLogs = allLogs.where((log) {
    final d = dateOnly(log.tanggalKonsumsi);
    return !d.isBefore(start) && !d.isAfter(end);
  }).toList();

  final points = <DailyCaloriePoint>[];
  int daysWithRecords = 0;

  for (int i = 0; i < 7; i++) {
    final day = start.add(Duration(days: i));
    final dayLogs =
        weekLogs.where((l) => isSameCalendarDate(l.tanggalKonsumsi, day)).toList();
    if (dayLogs.isNotEmpty) {
      daysWithRecords++;
    }
    final dayTotals = sumMacros(dayLogs);
    final label = _weekdayLabelsId[day.weekday - 1];
    points.add(
      DailyCaloriePoint(
        date: day,
        dayLabel: label,
        calories: dayLogs.isEmpty ? null : dayTotals.kalori,
        logs: dayLogs,
      ),
    );
  }

  return WeeklySummary(
    startDate: start,
    endDate: end,
    daysWithRecords: daysWithRecords,
    dailyPoints: points,
    totals: sumMacros(weekLogs),
  );
}

class MonthlyBlock extends Equatable {
  final int blockNumber;
  final int startDay;
  final int endDay;
  final int daysWithRecords;
  final MacroTotals totals;

  const MonthlyBlock({
    required this.blockNumber,
    required this.startDay,
    required this.endDay,
    required this.daysWithRecords,
    required this.totals,
  });

  double? get averageCaloriesPerRecordedDay {
    if (daysWithRecords == 0 || totals.kalori == null) return null;
    return totals.kalori! / daysWithRecords;
  }

  @override
  List<Object?> get props => [
        blockNumber,
        startDay,
        endDay,
        daysWithRecords,
        totals,
      ];
}

class MonthlySummary extends Equatable {
  final int year;
  final int month;
  final int daysWithRecords;
  final List<MonthlyBlock> blocks;
  final MacroTotals totals;

  const MonthlySummary({
    required this.year,
    required this.month,
    required this.daysWithRecords,
    required this.blocks,
    required this.totals,
  });

  @override
  List<Object?> get props => [year, month, daysWithRecords, blocks, totals];
}

MonthlySummary buildMonthlySummary(List<FoodLog> allLogs, DateTime today) {
  final monthEnd = endOfCurrentMonth(today);
  final lastDay = monthEnd.day;

  final monthLogs = allLogs.where((log) {
    final d = dateOnly(log.tanggalKonsumsi);
    return d.year == today.year && d.month == today.month;
  }).toList();

  final blockCount = ((lastDay - 1) ~/ 7) + 1;
  final blocks = <MonthlyBlock>[];

  for (int n = 1; n <= blockCount; n++) {
    final startDay = 7 * n - 6;
    final endDay = (7 * n) < lastDay ? (7 * n) : lastDay;
    final blockLogs = monthLogs.where((log) {
      final day = log.tanggalKonsumsi.day;
      return day >= startDay && day <= endDay;
    }).toList();

    final distinctDays = blockLogs
        .map((l) => dateOnly(l.tanggalKonsumsi))
        .toSet()
        .length;

    blocks.add(
      MonthlyBlock(
        blockNumber: n,
        startDay: startDay,
        endDay: endDay,
        daysWithRecords: distinctDays,
        totals: sumMacros(blockLogs),
      ),
    );
  }

  final totalDistinctDays = monthLogs
      .map((l) => dateOnly(l.tanggalKonsumsi))
      .toSet()
      .length;

  return MonthlySummary(
    year: today.year,
    month: today.month,
    daysWithRecords: totalDistinctDays,
    blocks: blocks,
    totals: sumMacros(monthLogs),
  );
}

class IngredientGramInput extends Equatable {
  final Ingredient ingredient;
  final double grams;

  const IngredientGramInput({
    required this.ingredient,
    required this.grams,
  });

  @override
  List<Object?> get props => [ingredient, grams];
}

class MacroInputValues extends Equatable {
  final double kalori;
  final double protein;
  final double karbohidrat;
  final double lemak;
  final double? serat;

  const MacroInputValues({
    required this.kalori,
    required this.protein,
    required this.karbohidrat,
    required this.lemak,
    this.serat,
  });

  @override
  List<Object?> get props => [kalori, protein, karbohidrat, lemak, serat];
}

MacroInputValues calculateFromIngredients(List<IngredientGramInput> items) {
  double kalori = 0;
  double protein = 0;
  double karbo = 0;
  double lemak = 0;

  for (final item in items) {
    if (item.grams <= 0) continue;
    final factor = item.grams / 100.0;
    kalori += item.ingredient.caloriesPer100g * factor;
    protein += item.ingredient.proteinG * factor;
    karbo += item.ingredient.carbsG * factor;
    lemak += item.ingredient.fatG * factor;
  }

  return MacroInputValues(
    kalori: _round1(kalori),
    protein: _round1(protein),
    karbohidrat: _round1(karbo),
    lemak: _round1(lemak),
  );
}

MacroInputValues calculateFromRecipe(
  Recipe recipe,
  List<Ingredient> masterIngredients,
  double portionsConsumed,
) {
  final byId = <int, Ingredient>{
    for (final ing in masterIngredients) ing.id: ing,
  };
  final byName = <String, Ingredient>{
    for (final ing in masterIngredients) ing.name.toLowerCase().trim(): ing,
  };

  double totalKalori = 0;
  double totalProtein = 0;
  double totalKarbo = 0;
  double totalLemak = 0;

  for (final ri in recipe.ingredients) {
    final matched = byId[ri.ingredientId] ??
        byName[ri.ingredientName.toLowerCase().trim()];
    if (matched == null) continue;
    final grams = _toGrams(ri.quantityNeeded, ri.unit);
    final factor = grams / 100.0;
    totalKalori += matched.caloriesPer100g * factor;
    totalProtein += matched.proteinG * factor;
    totalKarbo += matched.carbsG * factor;
    totalLemak += matched.fatG * factor;
  }

  final baseServings = recipe.servings > 0 ? recipe.servings.toDouble() : 1.0;
  final multiplier =
      (portionsConsumed > 0 ? portionsConsumed : 1.0) / baseServings;

  return MacroInputValues(
    kalori: _round1(totalKalori * multiplier),
    protein: _round1(totalProtein * multiplier),
    karbohidrat: _round1(totalKarbo * multiplier),
    lemak: _round1(totalLemak * multiplier),
  );
}

double _toGrams(double quantity, String unit) {
  final u = unit.toLowerCase().trim();
  if (u == 'kg' || u == 'kilogram') return quantity * 1000;
  if (u == 'ons') return quantity * 100;
  if (u == 'sdm' || u == 'sendok makan') return quantity * 15;
  if (u == 'sdt' || u == 'sendok teh') return quantity * 5;
  if (u == 'butir' || u == 'buah' || u == 'potong') return quantity * 50;
  if (u == 'siung') return quantity * 5;
  return quantity;
}

double _round1(double v) => (v * 10).roundToDouble() / 10.0;
