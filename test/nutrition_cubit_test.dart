import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:project3/core/errors/failures.dart';
import 'package:project3/features/child/domain/entities/child.dart';
import 'package:project3/features/child/domain/usecases/child_usecases.dart';
import 'package:project3/features/nutrition/domain/entities/food_log.dart';
import 'package:project3/features/nutrition/domain/usecases/food_log_usecases.dart';
import 'package:project3/features/nutrition/domain/usecases/maternal_food_log_usecases.dart';
import 'package:project3/features/nutrition/domain/utils/nutrition_helpers.dart';
import 'package:project3/features/nutrition/presentation/cubit/nutrition_cubit.dart';
import 'package:project3/features/nutrition/presentation/cubit/nutrition_state.dart';
import 'package:project3/features/pregnancy/domain/entities/pregnancy.dart';
import 'package:project3/features/pregnancy/domain/usecases/pregnancy_usecases.dart';
import 'package:shared_preferences/shared_preferences.dart';

class MockGetChildrenUsecase extends Mock implements GetChildrenUsecase {}

class MockGetActivePregnancyUsecase extends Mock
    implements GetActivePregnancyUsecase {}

class MockGetAllPregnanciesUsecase extends Mock
    implements GetAllPregnanciesUsecase {}

class MockGetFoodLogsUsecase extends Mock implements GetFoodLogsUsecase {}

class MockCreateFoodLogUsecase extends Mock implements CreateFoodLogUsecase {}

class MockUpdateFoodLogUsecase extends Mock implements UpdateFoodLogUsecase {}

class MockDeleteFoodLogUsecase extends Mock implements DeleteFoodLogUsecase {}

class MockGetMaternalFoodLogsUsecase extends Mock
    implements GetMaternalFoodLogsUsecase {}

class MockCreateMaternalFoodLogUsecase extends Mock
    implements CreateMaternalFoodLogUsecase {}

class MockUpdateMaternalFoodLogUsecase extends Mock
    implements UpdateMaternalFoodLogUsecase {}

class MockDeleteMaternalFoodLogUsecase extends Mock
    implements DeleteMaternalFoodLogUsecase {}

void main() {
  late NutritionCubit cubit;
  late MockGetChildrenUsecase mockGetChildren;
  late MockGetActivePregnancyUsecase mockGetActivePregnancy;
  late MockGetAllPregnanciesUsecase mockGetAllPregnancies;
  late MockGetFoodLogsUsecase mockGetFoodLogs;
  late MockCreateFoodLogUsecase mockCreateFoodLog;
  late MockUpdateFoodLogUsecase mockUpdateFoodLog;
  late MockDeleteFoodLogUsecase mockDeleteFoodLog;
  late MockGetMaternalFoodLogsUsecase mockGetMaternalLogs;
  late MockCreateMaternalFoodLogUsecase mockCreateMaternalLog;
  late MockUpdateMaternalFoodLogUsecase mockUpdateMaternalLog;
  late MockDeleteMaternalFoodLogUsecase mockDeleteMaternalLog;

  final today = DateTime(2026, 11, 3);

  final child14m = Child(
    id: 'child-1',
    name: 'Aisyah Putri',
    gender: 'female',
    birthDate: DateTime(2025, 9, 1),
  );

  final infant4mWithPregnancy = Child(
    id: 'child-infant',
    name: 'Bima',
    gender: 'male',
    birthDate: DateTime(2026, 7, 1),
    pregnancyId: 'preg-delivered',
  );

  final activePregnancy = Pregnancy(
    id: 'preg-active',
    motherName: 'Ibu Sari',
    hphtDate: DateTime(2026, 7, 15),
    dueDate: DateTime(2027, 4, 21),
    status: 'active',
  );

  final childFoodLog = FoodLog(
    id: 'log-c1',
    childId: 'child-1',
    namaMakanan: 'Bubur Hati Ayam',
    tanggalKonsumsi: today,
    waktuMakan: 'Sarapan',
    porsi: 1,
    kaloriKcal: 250,
    proteinG: 12,
    karbohidratG: 30,
    lemakG: 8,
    seratG: 2,
    createdAt: today,
    updatedAt: today,
  );

  final oct30Log = FoodLog(
    id: 'log-oct30',
    childId: 'child-1',
    namaMakanan: 'Sup Ikan',
    tanggalKonsumsi: DateTime(2026, 10, 30),
    waktuMakan: 'Makan siang',
    porsi: 1,
    kaloriKcal: 180,
    createdAt: DateTime(2026, 10, 30),
    updatedAt: DateTime(2026, 10, 30),
  );

  final maternalFoodLog = FoodLog(
    id: 'log-m1',
    pregnancyId: 'preg-active',
    namaMakanan: 'Nasi Merah Ikan Bakar',
    tanggalKonsumsi: today,
    waktuMakan: 'Makan siang',
    porsi: 1,
    kaloriKcal: 420,
    proteinG: 24,
    createdAt: today,
    updatedAt: today,
  );

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    mockGetChildren = MockGetChildrenUsecase();
    mockGetActivePregnancy = MockGetActivePregnancyUsecase();
    mockGetAllPregnancies = MockGetAllPregnanciesUsecase();
    mockGetFoodLogs = MockGetFoodLogsUsecase();
    mockCreateFoodLog = MockCreateFoodLogUsecase();
    mockUpdateFoodLog = MockUpdateFoodLogUsecase();
    mockDeleteFoodLog = MockDeleteFoodLogUsecase();
    mockGetMaternalLogs = MockGetMaternalFoodLogsUsecase();
    mockCreateMaternalLog = MockCreateMaternalFoodLogUsecase();
    mockUpdateMaternalLog = MockUpdateMaternalFoodLogUsecase();
    mockDeleteMaternalLog = MockDeleteMaternalFoodLogUsecase();

    cubit = NutritionCubit(
      getChildrenUsecase: mockGetChildren,
      getActivePregnancyUsecase: mockGetActivePregnancy,
      getAllPregnanciesUsecase: mockGetAllPregnancies,
      getFoodLogsUsecase: mockGetFoodLogs,
      createFoodLogUsecase: mockCreateFoodLog,
      updateFoodLogUsecase: mockUpdateFoodLog,
      deleteFoodLogUsecase: mockDeleteFoodLog,
      getMaternalFoodLogsUsecase: mockGetMaternalLogs,
      createMaternalFoodLogUsecase: mockCreateMaternalLog,
      updateMaternalFoodLogUsecase: mockUpdateMaternalLog,
      deleteMaternalFoodLogUsecase: mockDeleteMaternalLog,
    );
  });

  tearDown(() async {
    await cubit.close();
  });

  group('NutritionCubit', () {
    test('emits NutritionNoProfile when neither child nor pregnancy exists',
        () async {
      when(() => mockGetChildren()).thenAnswer((_) async => const Right([]));
      when(() => mockGetActivePregnancy())
          .thenAnswer((_) async => const Right(null));
      when(() => mockGetAllPregnancies())
          .thenAnswer((_) async => const Right([]));

      await cubit.loadSummary(date: today);

      expect(cubit.state, isA<NutritionNoProfile>());
    });

    test(
        'prioritizes ibu mode when active pregnancy exists, then switches to anak without mixing logs (FR-N01, AC-N06)',
        () async {
      when(() => mockGetChildren())
          .thenAnswer((_) async => Right([child14m]));
      when(() => mockGetActivePregnancy())
          .thenAnswer((_) async => Right(activePregnancy));
      when(() => mockGetAllPregnancies())
          .thenAnswer((_) async => Right([activePregnancy]));
      when(
        () => mockGetMaternalLogs(
          pregnancyId: any(named: 'pregnancyId'),
          startDate: any(named: 'startDate'),
          endDate: any(named: 'endDate'),
        ),
      ).thenAnswer((_) async => Right([maternalFoodLog]));
      when(
        () => mockGetFoodLogs(
          childId: any(named: 'childId'),
          startDate: any(named: 'startDate'),
          endDate: any(named: 'endDate'),
        ),
      ).thenAnswer((_) async => Right([childFoodLog, oct30Log]));

      await cubit.loadSummary(date: today);

      final ibuState = cubit.state as NutritionLoaded;
      expect(ibuState.mode, NutritionMode.ibu);
      expect(ibuState.akgReference, isNull);
      expect(ibuState.dailyTotals.kalori, 420);

      await cubit.switchMode(NutritionMode.anak);

      final anakState = cubit.state as NutritionLoaded;
      expect(anakState.mode, NutritionMode.anak);
      expect(anakState.selectedChild?.name, 'Aisyah Putri');
      expect(anakState.akgReference?.label, '1-3 tahun');
      expect(anakState.dailyTotals.kalori, 250);
      expect(anakState.weeklySummary.totals.kalori, 430);
      expect(anakState.weeklySummary.daysWithRecords, 2);
    });

    test(
        'activates menyusui mode when infant <6 months has pregnancy_id and no active pregnancy (AC-N07)',
        () async {
      final deliveredPregnancy = Pregnancy(
        id: 'preg-delivered',
        motherName: 'Ibu Sari',
        hphtDate: DateTime(2025, 9, 24),
        dueDate: DateTime(2026, 7, 1),
        status: 'delivered',
      );
      when(() => mockGetChildren())
          .thenAnswer((_) async => Right([infant4mWithPregnancy]));
      when(() => mockGetActivePregnancy())
          .thenAnswer((_) async => const Right(null));
      when(() => mockGetAllPregnancies())
          .thenAnswer((_) async => Right([deliveredPregnancy]));
      when(
        () => mockGetMaternalLogs(
          pregnancyId: 'preg-delivered',
          startDate: any(named: 'startDate'),
          endDate: any(named: 'endDate'),
        ),
      ).thenAnswer((_) async => Right([maternalFoodLog]));

      await cubit.loadSummary(date: today);

      final state = cubit.state as NutritionLoaded;
      expect(state.mode, NutritionMode.menyusui);
      expect(state.akgReference?.label, '0-5 bulan');
      expect(state.dailyTotals.kalori, 420);
    });

    test('createLog and deleteLog update totals without full reload (AC-N02)',
        () async {
      when(() => mockGetChildren())
          .thenAnswer((_) async => Right([child14m]));
      when(() => mockGetActivePregnancy())
          .thenAnswer((_) async => const Right(null));
      when(() => mockGetAllPregnancies())
          .thenAnswer((_) async => const Right([]));
      when(
        () => mockGetFoodLogs(
          childId: 'child-1',
          startDate: any(named: 'startDate'),
          endDate: any(named: 'endDate'),
        ),
      ).thenAnswer((_) async => const Right([]));
      when(
        () => mockCreateFoodLog(
          childId: 'child-1',
          namaMakanan: 'Bubur Hati Ayam',
          tanggalKonsumsi: today,
          waktuMakan: 'Sarapan',
          porsi: 1,
          kaloriKcal: 250,
          proteinG: 12,
          karbohidratG: 30,
          lemakG: 8,
          seratG: 2,
          sumber: 'manual',
          resepId: null,
        ),
      ).thenAnswer((_) async => Right(childFoodLog));
      when(() => mockDeleteFoodLog('log-c1'))
          .thenAnswer((_) async => const Right(null));

      await cubit.loadSummary(date: today);
      expect((cubit.state as NutritionLoaded).todayLogs, isEmpty);

      final createdOk = await cubit.createLog(
        namaMakanan: 'Bubur Hati Ayam',
        tanggalKonsumsi: today,
        waktuMakan: 'Sarapan',
        porsi: 1,
        kaloriKcal: 250,
        proteinG: 12,
        karbohidratG: 30,
        lemakG: 8,
        seratG: 2,
      );
      expect(createdOk, isTrue);
      expect((cubit.state as NutritionLoaded).dailyTotals.kalori, 250);

      final deletedOk = await cubit.deleteLog('log-c1');
      expect(deletedOk, isTrue);
      expect((cubit.state as NutritionLoaded).todayLogs, isEmpty);
    });

    test('checkDayRollover reloads logs when local day advances (AC-N14)',
        () async {
      when(() => mockGetChildren())
          .thenAnswer((_) async => Right([child14m]));
      when(() => mockGetActivePregnancy())
          .thenAnswer((_) async => const Right(null));
      when(() => mockGetAllPregnancies())
          .thenAnswer((_) async => const Right([]));
      when(
        () => mockGetFoodLogs(
          childId: 'child-1',
          startDate: any(named: 'startDate'),
          endDate: any(named: 'endDate'),
        ),
      ).thenAnswer((_) async => Right([childFoodLog]));

      await cubit.loadSummary(date: today);
      expect((cubit.state as NutritionLoaded).today, today);

      final tomorrow = DateTime(2026, 11, 4);
      await cubit.checkDayRollover(now: tomorrow);

      final rolled = cubit.state as NutritionLoaded;
      expect(rolled.today, tomorrow);
      expect(rolled.todayLogs, isEmpty);
    });

    test('emits NutritionFailure when getChildren fails', () async {
      when(() => mockGetChildren()).thenAnswer(
        (_) async => const Left(ServerFailure('Gagal terhubung server')),
      );
      when(() => mockGetActivePregnancy())
          .thenAnswer((_) async => const Right(null));
      when(() => mockGetAllPregnancies())
          .thenAnswer((_) async => const Right([]));

      await cubit.loadSummary(date: today);

      expect(cubit.state, isA<NutritionFailure>());
    });
  });
}
