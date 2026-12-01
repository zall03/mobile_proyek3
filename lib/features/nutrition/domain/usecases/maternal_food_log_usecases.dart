import 'package:dartz/dartz.dart';

import '../../../../core/errors/failures.dart';
import '../entities/maternal_food_log.dart';
import '../repositories/maternal_food_log_repository.dart';

class GetMaternalFoodLogsUsecase {
  final MaternalFoodLogRepository repository;

  GetMaternalFoodLogsUsecase(this.repository);

  Future<Either<Failure, List<MaternalFoodLog>>> call({
    required String pregnancyId,
    required DateTime startDate,
    required DateTime endDate,
  }) {
    return repository.getList(
      pregnancyId: pregnancyId,
      startDate: startDate,
      endDate: endDate,
    );
  }
}

class CreateMaternalFoodLogUsecase {
  final MaternalFoodLogRepository repository;

  CreateMaternalFoodLogUsecase(this.repository);

  Future<Either<Failure, MaternalFoodLog>> call({
    required String pregnancyId,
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
      pregnancyId: pregnancyId,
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

class UpdateMaternalFoodLogUsecase {
  final MaternalFoodLogRepository repository;

  UpdateMaternalFoodLogUsecase(this.repository);

  Future<Either<Failure, MaternalFoodLog>> call({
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

class DeleteMaternalFoodLogUsecase {
  final MaternalFoodLogRepository repository;

  DeleteMaternalFoodLogUsecase(this.repository);

  Future<Either<Failure, void>> call(String id) => repository.delete(id);
}
