import 'package:dartz/dartz.dart';

import '../../../../core/errors/failures.dart';
import '../entities/food_log.dart';

abstract class FoodLogRepository {
  Future<Either<Failure, List<FoodLog>>> getList({
    required String childId,
    required DateTime startDate,
    required DateTime endDate,
  });

  Future<Either<Failure, FoodLog>> create({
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
  });

  Future<Either<Failure, FoodLog>> update({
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
