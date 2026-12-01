import 'package:equatable/equatable.dart';

class FoodLog extends Equatable {
  final String id;
  final String? childId;
  final String? pregnancyId;
  final String namaMakanan;
  final DateTime tanggalKonsumsi;
  final String waktuMakan;
  final double porsi;
  final double? kaloriKcal;
  final double? proteinG;
  final double? karbohidratG;
  final double? lemakG;
  final double? seratG;
  final String sumber;
  final int? resepId;
  final DateTime createdAt;
  final DateTime updatedAt;

  const FoodLog({
    required this.id,
    this.childId,
    this.pregnancyId,
    required this.namaMakanan,
    required this.tanggalKonsumsi,
    required this.waktuMakan,
    required this.porsi,
    this.kaloriKcal,
    this.proteinG,
    this.karbohidratG,
    this.lemakG,
    this.seratG,
    this.sumber = 'manual',
    this.resepId,
    required this.createdAt,
    required this.updatedAt,
  });

  bool get hasNutritionData =>
      kaloriKcal != null ||
      proteinG != null ||
      karbohidratG != null ||
      lemakG != null ||
      seratG != null;

  String get subjectId => childId ?? pregnancyId ?? '';

  @override
  List<Object?> get props => [
        id,
        childId,
        pregnancyId,
        namaMakanan,
        tanggalKonsumsi,
        waktuMakan,
        porsi,
        kaloriKcal,
        proteinG,
        karbohidratG,
        lemakG,
        seratG,
        sumber,
        resepId,
        createdAt,
        updatedAt,
      ];
}
