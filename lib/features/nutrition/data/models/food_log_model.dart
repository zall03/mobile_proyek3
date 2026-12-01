import '../../../../core/utils/hpk.dart';
import '../../domain/entities/food_log.dart';

class FoodLogModel extends FoodLog {
  const FoodLogModel({
    required super.id,
    super.childId,
    super.pregnancyId,
    required super.namaMakanan,
    required super.tanggalKonsumsi,
    required super.waktuMakan,
    required super.porsi,
    super.kaloriKcal,
    super.proteinG,
    super.karbohidratG,
    super.lemakG,
    super.seratG,
    super.sumber = 'manual',
    super.resepId,
    required super.createdAt,
    required super.updatedAt,
  });

  factory FoodLogModel.fromJson(Map<String, dynamic> json) {
    final rawDate = (json['tanggal_konsumsi'] ?? '').toString();
    final parsedDate = parseLocalDate(rawDate) ?? dateOnly(DateTime.now());
    final createdRaw = json['created_at']?.toString();
    final updatedRaw = json['updated_at']?.toString();
    final createdAt =
        createdRaw != null ? (DateTime.tryParse(createdRaw) ?? parsedDate) : parsedDate;
    final updatedAt =
        updatedRaw != null ? (DateTime.tryParse(updatedRaw) ?? createdAt) : createdAt;

    return FoodLogModel(
      id: (json['id'] ?? '').toString(),
      childId: json['child_id']?.toString(),
      pregnancyId: json['pregnancy_id']?.toString(),
      namaMakanan: (json['nama_makanan'] ?? '').toString(),
      tanggalKonsumsi: parsedDate,
      waktuMakan: (json['waktu_makan'] ?? 'Sarapan').toString(),
      porsi: _toDouble(json['porsi']) ?? 1.0,
      kaloriKcal: _toNullableDouble(json['kalori_kcal']),
      proteinG: _toNullableDouble(json['protein_g']),
      karbohidratG: _toNullableDouble(json['karbohidrat_g']),
      lemakG: _toNullableDouble(json['lemak_g']),
      seratG: _toNullableDouble(json['serat_g']),
      sumber: (json['sumber'] ?? 'manual').toString(),
      resepId: _toNullableInt(json['resep_id']),
      createdAt: createdAt,
      updatedAt: updatedAt,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      if (childId != null) 'child_id': childId,
      if (pregnancyId != null) 'pregnancy_id': pregnancyId,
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
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  static DateTime? parseLocalDate(String value) {
    final trimmed = value.trim();
    if (trimmed.length < 10) return null;
    final parts = trimmed.substring(0, 10).split('-');
    if (parts.length != 3) return null;
    final y = int.tryParse(parts[0]);
    final m = int.tryParse(parts[1]);
    final d = int.tryParse(parts[2]);
    if (y == null || m == null || d == null) return null;
    return DateTime(y, m, d);
  }

  static double? _toNullableDouble(dynamic value) {
    if (value == null) return null;
    if (value is num) return value.toDouble();
    final str = value.toString().trim();
    if (str.isEmpty) return null;
    return double.tryParse(str);
  }

  static double? _toDouble(dynamic value) => _toNullableDouble(value);

  static int? _toNullableInt(dynamic value) {
    if (value == null) return null;
    if (value is int) return value;
    if (value is num) return value.toInt();
    return int.tryParse(value.toString().trim());
  }
}
