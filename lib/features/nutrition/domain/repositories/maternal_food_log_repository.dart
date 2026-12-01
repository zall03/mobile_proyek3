import 'package:dartz/dartz.dart';

import '../../../../core/errors/failures.dart';
import '../entities/maternal_food_log.dart';

abstract class MaternalFoodLogRepository {
  Future<Either<Failure, List<MaternalFoodLog>>> getList({
    required String pregnancyId,
    required DateTime startDate,
    required DateTime endDate,
  });

  Future<Either<Failure, MaternalFoodLog>> create({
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
  });

  Future<Either<Failure, MaternalFoodLog>> update({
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
  });

  Future<Either<Failure, void>> delete(String id);
}
