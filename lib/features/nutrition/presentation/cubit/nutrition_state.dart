import 'package:equatable/equatable.dart';

import '../../../child/domain/entities/child.dart';
import '../../../pregnancy/domain/entities/pregnancy.dart';
import '../../domain/entities/food_log.dart';
import '../../domain/utils/nutrition_helpers.dart';

abstract class NutritionState extends Equatable {
  const NutritionState();

  @override
  List<Object?> get props => [];
}

class NutritionInitial extends NutritionState {}

class NutritionLoading extends NutritionState {
  final String message;

  const NutritionLoading({this.message = 'Memuat data nutrisi...'});

  @override
  List<Object?> get props => [message];
}

class NutritionNoProfile extends NutritionState {}

class NutritionFailure extends NutritionState {
  final String message;

  const NutritionFailure(this.message);

  @override
  List<Object?> get props => [message];
}

class NutritionLoaded extends NutritionState {
  final NutritionMode mode;
  final NutritionPeriod activePeriod;
  final DateTime today;
  final List<Child> children;
  final List<Pregnancy> pregnancies;
  final Child? selectedChild;
  final Pregnancy? selectedPregnancy;
  final List<FoodLog> rangeLogs;
  final List<FoodLog> todayLogs;
  final MacroTotals dailyTotals;
  final WeeklySummary weeklySummary;
  final MonthlySummary monthlySummary;
  final AkgReference? akgReference;
  final int? childAgeMonths;
  final bool isLogsLoading;
  final bool isSubmitting;
  final String? logsError;
  final String? feedbackMessage;
  final bool isFeedbackError;

  const NutritionLoaded({
    required this.mode,
    this.activePeriod = NutritionPeriod.harian,
    required this.today,
    required this.children,
    required this.pregnancies,
    this.selectedChild,
    this.selectedPregnancy,
    required this.rangeLogs,
    required this.todayLogs,
    required this.dailyTotals,
    required this.weeklySummary,
    required this.monthlySummary,
    this.akgReference,
    this.childAgeMonths,
    this.isLogsLoading = false,
    this.isSubmitting = false,
    this.logsError,
    this.feedbackMessage,
    this.isFeedbackError = false,
  });

  bool get isMaternalMode =>
      mode == NutritionMode.ibu || mode == NutritionMode.menyusui;

  bool get hasChildren => children.isNotEmpty;

  bool get hasPregnancies => pregnancies.isNotEmpty;

  Pregnancy? get activePregnancy {
    for (final p in pregnancies) {
      if (p.isActive) return p;
    }
    return selectedPregnancy;
  }

  String? get activeSubjectId {
    if (mode == NutritionMode.anak) {
      return selectedChild?.id;
    }
    if (mode == NutritionMode.menyusui) {
      return selectedChild?.pregnancyId ?? selectedPregnancy?.id;
    }
    return selectedPregnancy?.id;
  }

  MacroTotals get activePeriodTotals {
    switch (activePeriod) {
      case NutritionPeriod.harian:
        return dailyTotals;
      case NutritionPeriod.mingguan:
        return weeklySummary.totals;
      case NutritionPeriod.bulanan:
        return monthlySummary.totals;
    }
  }

  NutritionLoaded copyWith({
    NutritionMode? mode,
    NutritionPeriod? activePeriod,
    DateTime? today,
    List<Child>? children,
    List<Pregnancy>? pregnancies,
    Child? selectedChild,
    bool clearSelectedChild = false,
    Pregnancy? selectedPregnancy,
    bool clearSelectedPregnancy = false,
    List<FoodLog>? rangeLogs,
    List<FoodLog>? todayLogs,
    MacroTotals? dailyTotals,
    WeeklySummary? weeklySummary,
    MonthlySummary? monthlySummary,
    AkgReference? akgReference,
    bool clearAkgReference = false,
    int? childAgeMonths,
    bool clearChildAgeMonths = false,
    bool? isLogsLoading,
    bool? isSubmitting,
    String? logsError,
    bool clearLogsError = false,
    String? feedbackMessage,
    bool clearFeedbackMessage = false,
    bool? isFeedbackError,
  }) {
    return NutritionLoaded(
      mode: mode ?? this.mode,
      activePeriod: activePeriod ?? this.activePeriod,
      today: today ?? this.today,
      children: children ?? this.children,
      pregnancies: pregnancies ?? this.pregnancies,
      selectedChild:
          clearSelectedChild ? null : (selectedChild ?? this.selectedChild),
      selectedPregnancy: clearSelectedPregnancy
          ? null
          : (selectedPregnancy ?? this.selectedPregnancy),
      rangeLogs: rangeLogs ?? this.rangeLogs,
      todayLogs: todayLogs ?? this.todayLogs,
      dailyTotals: dailyTotals ?? this.dailyTotals,
      weeklySummary: weeklySummary ?? this.weeklySummary,
      monthlySummary: monthlySummary ?? this.monthlySummary,
      akgReference:
          clearAkgReference ? null : (akgReference ?? this.akgReference),
      childAgeMonths:
          clearChildAgeMonths ? null : (childAgeMonths ?? this.childAgeMonths),
      isLogsLoading: isLogsLoading ?? this.isLogsLoading,
      isSubmitting: isSubmitting ?? this.isSubmitting,
      logsError: clearLogsError ? null : (logsError ?? this.logsError),
      feedbackMessage: clearFeedbackMessage
          ? null
          : (feedbackMessage ?? this.feedbackMessage),
      isFeedbackError: isFeedbackError ?? this.isFeedbackError,
    );
  }

  @override
  List<Object?> get props => [
        mode,
        activePeriod,
        today,
        children,
        pregnancies,
        selectedChild,
        selectedPregnancy,
        rangeLogs,
        todayLogs,
        dailyTotals,
        weeklySummary,
        monthlySummary,
        akgReference,
        childAgeMonths,
        isLogsLoading,
        isSubmitting,
        logsError,
        feedbackMessage,
        isFeedbackError,
      ];
}
