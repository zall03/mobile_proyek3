import 'package:dartz/dartz.dart';

import '../../../../core/errors/failures.dart';
import '../entities/food_log.dart';
import '../repositories/food_log_repository.dart';

class GetFoodLogsUsecase {
  final FoodLogRepository repository;

  GetFoodLogsUsecase(this.repository);

  Future<Either<Failure, List<FoodLog>>> call({
    required String childId,
    required DateTime startDate,
    required DateTime endDate,
  }) {
    return repository.getList(
      childId: childId,
      startDate: startDate,
      endDate: endDate,
    );
  }
}

class CreateFoodLogUsecase {
  final FoodLogRepository repository;

  CreateFoodLogUsecase(this.repository);

  Future<Either<Failure, FoodLog>> call({
    required String childId,
    required String namaMakanan,
    required DateTime tanggalKonsumsi,
    required String waktuMakan,
    required double porsi,
    double? kaloriKcal,
    double? proteinG,
    double? karbohidratG,
    double? lemakG,
    double? seratG,
    String sumber = 'manual',
    int? resepId,
  }) {
    return repository.create(
      childId: childId,
      namaMakanan: namaMakanan,
      tanggalKonsumsi: tanggalKonsumsi,
      waktuMakan: waktuMakan,
      porsi: porsi,
      kaloriKcal: kaloriKcal,
      proteinG: proteinG,
      karbohidratG: karbohidratG,
      lemakG: lemakG,
      seratG: seratG,
      sumber: sumber,
      resepId: resepId,
    );
  }
}

class UpdateFoodLogUsecase {
  final FoodLogRepository repository;

  UpdateFoodLogUsecase(this.repository);

  Future<Either<Failure, FoodLog>> call({
    required String id,
    required String namaMakanan,
    required DateTime tanggalKonsumsi,
    required String waktuMakan,
    required double porsi,
    double? kaloriKcal,
    double? proteinG,
    double? karbohidratG,
    double? lemakG,
    double? seratG,
  }) {
    return repository.update(
      id: id,
      namaMakanan: namaMakanan,
      tanggalKonsumsi: tanggalKonsumsi,
      waktuMakan: waktuMakan,
      porsi: porsi,
      kaloriKcal: kaloriKcal,
      proteinG: proteinG,
      karbohidratG: karbohidratG,
      lemakG: lemakG,
      seratG: seratG,
    );
  }
}

class DeleteFoodLogUsecase {
  final FoodLogRepository repository;

  DeleteFoodLogUsecase(this.repository);

  Future<Either<Failure, void>> call(String id) => repository.delete(id);
}
