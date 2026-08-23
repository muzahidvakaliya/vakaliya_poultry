import 'package:equatable/equatable.dart';

/// One day of flock logging (growing + laying fields in one model).
class DailyRecord extends Equatable {
  final String id;
  final String flockId;
  final DateTime date;
  final int ageInDays;
  final double feedKg;
  final int eggsCollected;
  final int mortality;
  final int culls;
  final double? bodyWeightGm;
  final String? remark;

  const DailyRecord({
    required this.id,
    required this.flockId,
    required this.date,
    required this.ageInDays,
    this.feedKg = 0,
    this.eggsCollected = 0,
    this.mortality = 0,
    this.culls = 0,
    this.bodyWeightGm,
    this.remark,
  });

  int get depletion => mortality + culls;

  DailyRecord copyWith({
    String? id,
    String? flockId,
    DateTime? date,
    int? ageInDays,
    double? feedKg,
    int? eggsCollected,
    int? mortality,
    int? culls,
    double? bodyWeightGm,
    String? remark,
  }) {
    return DailyRecord(
      id: id ?? this.id,
      flockId: flockId ?? this.flockId,
      date: date ?? this.date,
      ageInDays: ageInDays ?? this.ageInDays,
      feedKg: feedKg ?? this.feedKg,
      eggsCollected: eggsCollected ?? this.eggsCollected,
      mortality: mortality ?? this.mortality,
      culls: culls ?? this.culls,
      bodyWeightGm: bodyWeightGm ?? this.bodyWeightGm,
      remark: remark ?? this.remark,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'flockId': flockId,
        'date': date.toIso8601String(),
        'ageInDays': ageInDays,
        'feedKg': feedKg,
        'eggsCollected': eggsCollected,
        'mortality': mortality,
        'culls': culls,
        'bodyWeightGm': bodyWeightGm,
        'remark': remark,
      };

  factory DailyRecord.fromJson(Map<String, dynamic> json) => DailyRecord(
        id: json['id'] as String,
        flockId: json['flockId'] as String,
        date: DateTime.parse(json['date'] as String),
        ageInDays: json['ageInDays'] as int,
        feedKg: (json['feedKg'] as num?)?.toDouble() ?? 0,
        eggsCollected: json['eggsCollected'] as int? ?? 0,
        mortality: json['mortality'] as int? ?? 0,
        culls: json['culls'] as int? ?? 0,
        bodyWeightGm: (json['bodyWeightGm'] as num?)?.toDouble(),
        remark: json['remark'] as String?,
      );

  @override
  List<Object?> get props => [
        id,
        flockId,
        date,
        ageInDays,
        feedKg,
        eggsCollected,
        mortality,
        culls,
        bodyWeightGm,
        remark,
      ];
}
