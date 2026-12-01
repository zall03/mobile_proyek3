import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../core/utils/hpk.dart';
import '../../../child/domain/usecases/child_usecases.dart';
import '../../../nutrition/domain/usecases/food_log_usecases.dart';
import '../../../nutrition/domain/usecases/maternal_food_log_usecases.dart';
import '../../../nutrition/presentation/cubit/nutrition_cubit.dart';
import '../../../pregnancy/domain/usecases/pregnancy_usecases.dart';
import '../../domain/entities/cooking_log.dart';
import '../../domain/usecases/log_cooking_usecase.dart';
import 'cooking_log_state.dart';

class CookingLogCubit extends Cubit<CookingLogState> {
  final LogCookingUsecase logCooking;
  final GetChildrenUsecase? getChildrenUsecase;
  final GetActivePregnancyUsecase? getActivePregnancyUsecase;
  final CreateFoodLogUsecase? createFoodLogUsecase;
  final CreateMaternalFoodLogUsecase? createMaternalFoodLogUsecase;

  CookingLogCubit({
    required this.logCooking,
    this.getChildrenUsecase,
    this.getActivePregnancyUsecase,
    this.createFoodLogUsecase,
    this.createMaternalFoodLogUsecase,
  }) : super(CookingLogInitial());

  Future<void> start({
    required int recipeId,
    String? recipeName,
    required int servings,
    int? durationMinutes,
    String? audience,
  }) async {
    emit(CookingLogLoading());

    final result = await logCooking(
      recipeId: recipeId,
      servings: servings,
      durationMinutes: durationMinutes,
    );

    await result.fold(
      (failure) async => emit(CookingLogFailure(failure.message)),
      (log) async {
        await _autoLogNutritionIfApplicable(
          log: log,
          recipeId: recipeId,
          fallbackName: recipeName,
          servings: servings,
          audience: audience,
        );
        if (!isClosed) {
          emit(CookingLogSuccess(log));
        }
      },
    );
  }

  Future<void> _autoLogNutritionIfApplicable({
    required CookingLog log,
    required int recipeId,
    required String? fallbackName,
    required int servings,
    required String? audience,
  }) async {
    final target = (audience ?? '').toLowerCase().trim();
    if (target.isEmpty || target == 'family' || target == 'bebas') {
      return;
    }

    final cookedAt = log.cookedAt;
    final hour = cookedAt.hour;
    final waktuMakan = hour < 11
        ? 'Sarapan'
        : (hour < 15
            ? 'Makan siang'
            : (hour < 18 ? 'Selingan' : 'Makan malam'));
    final nama = (log.recipeName != null && log.recipeName!.trim().isNotEmpty)
        ? log.recipeName!.trim()
        : (fallbackName ?? 'Resep Masakan');
    final nut = log.nutrition?.total;

    try {
      if (target == 'toddler' || target == 'balita') {
        if (getChildrenUsecase == null || createFoodLogUsecase == null) return;
        final childrenRes = await getChildrenUsecase!();
        final children = childrenRes.getOrElse(() => []);
        if (children.isEmpty) return;

        String? preferredChildId;
        try {
          final prefs = await SharedPreferences.getInstance();
          preferredChildId = prefs.getString(kSelectedChildStorageKey);
        } catch (_) {}

        final pickedChild = children.firstWhere(
          (c) => c.id == preferredChildId,
          orElse: () => children.first,
        );

        await createFoodLogUsecase!(
          childId: pickedChild.id,
          namaMakanan: nama,
          tanggalKonsumsi: dateOnly(cookedAt),
          waktuMakan: waktuMakan,
          porsi: servings.toDouble(),
          kaloriKcal: nut?.calories,
          proteinG: nut?.proteinG,
          karbohidratG: nut?.carbsG,
          lemakG: nut?.fatG,
          sumber: 'resep_ai',
          resepId: recipeId,
        );
      } else if (target == 'pregnant' ||
          target == 'breastfeeding' ||
          target == 'ibu_hamil' ||
          target == 'ibu_menyusui') {
        if (getActivePregnancyUsecase == null ||
            createMaternalFoodLogUsecase == null) {
          return;
        }
        final pregRes = await getActivePregnancyUsecase!();
        final preg = pregRes.getOrElse(() => null);
        if (preg == null) return;

        await createMaternalFoodLogUsecase!(
          pregnancyId: preg.id,
          namaMakanan: nama,
          tanggalKonsumsi: dateOnly(cookedAt),
          waktuMakan: waktuMakan,
          porsi: servings.toDouble(),
          kaloriKcal: nut?.calories,
          proteinG: nut?.proteinG,
          karbohidratG: nut?.carbsG,
          lemakG: nut?.fatG,
          sumber: 'resep_ai',
          resepId: recipeId,
        );
      }
    } catch (_) {}
  }

  void reset() => emit(CookingLogInitial());
}
