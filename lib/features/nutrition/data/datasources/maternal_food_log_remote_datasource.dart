import 'package:dio/dio.dart';

import '../../../../core/utils/hpk.dart';
import '../models/maternal_food_log_model.dart';

class MaternalFoodLogRemoteDatasource {
  final Dio dio;

  MaternalFoodLogRemoteDatasource(this.dio);

  Future<List<MaternalFoodLogModel>> getList({
    required String pregnancyId,
    required DateTime startDate,
    required DateTime endDate,
  }) async {
    try {
      final response = await dio.get(
        '/maternal-food-logs',
        queryParameters: {
          'pregnancy_id': pregnancyId,
          'start_date': isoDate(startDate),
          'end_date': isoDate(endDate),
        },
      );
      final data = response.data;
      final list = data is Map ? (data['data'] as List<dynamic>?) : null;
      return (list ?? const [])
          .map((e) => MaternalFoodLogModel.fromJson(e as Map<String, dynamic>))
          .toList();
    } on DioException catch (e) {
      throw Exception(_extractError(e, 'Gagal memuat catatan makanan ibu'));
    } catch (e) {
      throw Exception('Gagal memuat catatan makanan ibu: $e');
    }
  }

  Future<MaternalFoodLogModel> create({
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
  }) async {
    try {
      final response = await dio.post(
        '/maternal-food-logs',
        data: {
          'pregnancy_id': pregnancyId,
          'nama_makanan': namaMakanan,
          'tanggal_konsumsi': isoDate(tanggalKonsumsi),
          'waktu_makan': waktuMakan,
          'porsi': porsi,
          'kalori_kcal': kaloriKcal,
          'protein_g': proteinG,
          'karbohidrat_g': karbohidratG,
          'lemak_g': lemakG,
          'serat_g': seratG,
          'sumber': sumber,
          'resep_id': resepId,
        },
      );
      final data = response.data;
      final payload =
          data is Map ? (data['data'] as Map<String, dynamic>?) : null;
      if (payload == null) {
        throw Exception('Respons server tidak valid');
      }
      return MaternalFoodLogModel.fromJson(payload);
    } on DioException catch (e) {
      throw Exception(_extractError(e, 'Gagal menyimpan catatan makanan ibu'));
    } catch (e) {
      throw Exception('Gagal menyimpan catatan makanan ibu: $e');
    }
  }

  Future<MaternalFoodLogModel> update({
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
      final response = await dio.put(
        '/maternal-food-logs/$id',
        data: {
          'nama_makanan': namaMakanan,
          'tanggal_konsumsi': isoDate(tanggalKonsumsi),
          'waktu_makan': waktuMakan,
          'porsi': porsi,
          'kalori_kcal': kaloriKcal,
          'protein_g': proteinG,
          'karbohidrat_g': karbohidratG,
          'lemak_g': lemakG,
          'serat_g': seratG,
        },
      );
      final data = response.data;
      final payload =
          data is Map ? (data['data'] as Map<String, dynamic>?) : null;
      if (payload == null) {
        throw Exception('Respons server tidak valid');
      }
      return MaternalFoodLogModel.fromJson(payload);
    } on DioException catch (e) {
      throw Exception(_extractError(e, 'Gagal mengubah catatan makanan ibu'));
    } catch (e) {
      throw Exception('Gagal mengubah catatan makanan ibu: $e');
    }
  }

  Future<void> delete(String id) async {
    try {
      await dio.delete('/maternal-food-logs/$id');
    } on DioException catch (e) {
      throw Exception(_extractError(e, 'Gagal menghapus catatan makanan ibu'));
    } catch (e) {
      throw Exception('Gagal menghapus catatan makanan ibu: $e');
    }
  }

  String _extractError(DioException e, String fallback) {
    final data = e.response?.data;
    if (data is Map &&
        data['message'] is String &&
        (data['message'] as String).isNotEmpty) {
      return data['message'] as String;
    }
    return fallback;
  }
}
