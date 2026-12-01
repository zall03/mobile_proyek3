import 'package:flutter_test/flutter_test.dart';
import 'package:project3/features/nutrition/data/models/food_log_model.dart';
import 'package:project3/features/nutrition/domain/entities/food_log.dart';
import 'package:project3/features/nutrition/domain/utils/nutrition_helpers.dart';
import 'package:project3/features/recipe/domain/entities/recipe.dart';
import 'package:project3/features/stock/domain/entities/ingredient.dart';

void main() {
  group('nutrition_helpers', () {
    test('queryRangeStart uses earlier of 7-day start and month start (G-02)',
        () {
      final nov3 = DateTime(2026, 11, 3);
      final start = queryRangeStart(nov3);
      expect(start, DateTime(2026, 10, 28));

      final nov20 = DateTime(2026, 11, 20);
      final startMidMonth = queryRangeStart(nov20);
      expect(startMidMonth, DateTime(2026, 11, 1));
    });

    test('sumMacros skips NULL values without treating them as zero (FR-N05)',
        () {
      final now = DateTime(2026, 11, 3);
      final logs = [
        FoodLog(
          id: '1',
          childId: 'c1',
          namaMakanan: 'Bubur Ayam',
          tanggalKonsumsi: now,
          waktuMakan: 'Sarapan',
          porsi: 1,
          kaloriKcal: 220,
          proteinG: 10,
          createdAt: now,
          updatedAt: now,
        ),
        FoodLog(
          id: '2',
          childId: 'c1',
          namaMakanan: 'Pisang Kukus',
          tanggalKonsumsi: now,
          waktuMakan: 'Selingan',
          porsi: 1,
          createdAt: now,
          updatedAt: now,
        ),
      ];

      final totals = sumMacros(logs);
      expect(totals.totalCount, 2);
      expect(totals.withNutritionCount, 1);
      expect(totals.hasIncompleteLogs, isTrue);
      expect(totals.kalori, 220);
      expect(totals.protein, 10);
      expect(totals.karbohidrat, isNull);
      expect(totals.lemak, isNull);
      expect(totals.serat, isNull);
    });

    test('getAkgForChildMonths maps 0-5, 6-11, 12-35 and returns null for >=36',
        () {
      final akg4 = getAkgForChildMonths(4);
      expect(akg4?.label, '0-5 bulan');
      expect(akg4?.energi, 550);
      expect(akg4?.serat, isNull);

      final akg8 = getAkgForChildMonths(8);
      expect(akg8?.label, '6-11 bulan');
      expect(akg8?.energi, 800);
      expect(akg8?.serat, 11);

      final akg14 = getAkgForChildMonths(14);
      expect(akg14?.label, '1-3 tahun');
      expect(akg14?.energi, 1350);
      expect(akg14?.protein, 20);

      expect(getAkgForChildMonths(36), isNull);
      expect(getAkgForChildMonths(40), isNull);
    });

    test('calculateFromIngredients scales per 100g accurately (AC-N03)', () {
      const ing = Ingredient(
        id: 1,
        categoryId: 1,
        name: 'Apel',
        defaultUnit: 'gram',
        caloriesPer100g: 52,
        proteinG: 0.3,
        fatG: 0.2,
        carbsG: 14,
        ironMg: 0.1,
        zincMg: 0.1,
        vitaminAMcg: 3,
        vitaminCMg: 4.6,
      );

      final res = calculateFromIngredients([
        const IngredientGramInput(ingredient: ing, grams: 150),
      ]);

      expect(res.kalori, 78.0);
      expect(res.karbohidrat, 21.0);
    });

    test('calculateFromRecipe computes per-serving times portions consumed', () {
      const master = [
        Ingredient(
          id: 10,
          categoryId: 1,
          name: 'Dada Ayam',
          defaultUnit: 'gram',
          caloriesPer100g: 165,
          proteinG: 31,
          fatG: 3.6,
          carbsG: 0,
          ironMg: 1,
          zincMg: 1,
          vitaminAMcg: 5,
          vitaminCMg: 0,
        ),
      ];
      const recipe = Recipe(
        id: 99,
        name: 'Tim Ayam',
        description: '',
        instructions: '',
        cookTimeMinutes: 20,
        servings: 2,
        source: 'ai',
        ingredients: [
          RecipeIngredient(
            ingredientId: 10,
            ingredientName: 'Dada Ayam',
            quantityNeeded: 200,
            unit: 'gram',
          ),
        ],
      );

      final onePortion = calculateFromRecipe(recipe, master, 1);
      expect(onePortion.kalori, 165.0);
      expect(onePortion.protein, 31.0);
    });

    test('FoodLogModel parses nullable macro fields without coercing to 0', () {
      final json = {
        'id': 'log-1',
        'child_id': 'c-1',
        'nama_makanan': 'Pepaya',
        'tanggal_konsumsi': '2026-11-03',
        'waktu_makan': 'Selingan',
        'porsi': 1.5,
        'kalori_kcal': null,
        'protein_g': null,
        'karbohidrat_g': null,
        'lemak_g': null,
        'serat_g': null,
        'sumber': 'manual',
      };

      final model = FoodLogModel.fromJson(json);
      expect(model.hasNutritionData, isFalse);
      expect(model.kaloriKcal, isNull);
      expect(model.porsi, 1.5);
    });
  });
}
