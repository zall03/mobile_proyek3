import 'package:dartz/dartz.dart';

import '../../../../core/errors/failures.dart';
import '../../domain/entities/food_log.dart';
import '../../domain/repositories/food_log_repository.dart';
import '../datasources/food_log_remote_datasource.dart';

class FoodLogRepositoryImpl implements FoodLogRepository {
  final FoodLogRemoteDatasource remoteDatasource;

  FoodLogRepositoryImpl(this.remoteDatasource);

  @override
  Future<Either<Failure, List<FoodLog>>> getList({
    required String childId,
    required DateTime startDate,
    required DateTime endDate,
  }) async {
    try {
      final result = await remoteDatasource.getList(
        childId: childId,
        startDate: startDate,
        endDate: endDate,
      );
      return Right(result);
    } catch (e) {
      return Left(ServerFailure(_cleanMessage(e)));
    }
  }

  @override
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
  }) async {
    try {
      final result = await remoteDatasource.create(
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
      return Right(result);
    } catch (e) {
      return Left(ServerFailure(_cleanMessage(e)));
    }
  }

  @override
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
  }) async {
    try {
      final result = await remoteDatasource.update(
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
      return Right(result);
    } catch (e) {
      return Left(ServerFailure(_cleanMessage(e)));
    }
  }

  @override
  Future<Either<Failure, void>> delete(String id) async {
    try {
      await remoteDatasource.delete(id);
      return const Right(null);
    } catch (e) {
      return Left(ServerFailure(_cleanMessage(e)));
    }
  }

  String _cleanMessage(Object error) {
    final raw = error.toString();
    if (raw.startsWith('Exception: ')) {
      return raw.substring('Exception: '.length);
    }
    return raw;
  }
}
