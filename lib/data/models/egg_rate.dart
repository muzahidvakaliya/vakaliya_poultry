import 'package:equatable/equatable.dart';

class EggRate extends Equatable {
  final String id;
  final String rateId;
  final DateTime rateDate;
  final double ratePerEgg;
  final double ratePer100Eggs;
  final double ratePerTray;
  final String region;
  final String? notes;

  const EggRate({
    required this.id,
    required this.rateId,
    required this.rateDate,
    required this.ratePerEgg,
    required this.ratePer100Eggs,
    required this.ratePerTray,
    this.region = 'Anand (Gujarat)',
    this.notes,
  });

  factory EggRate.fromJson(Map<String, dynamic> json) => EggRate(
        id: (json['id'] ?? json['rateId'] ?? '') as String,
        rateId: (json['rateId'] ?? json['id'] ?? '') as String,
        rateDate: json['rateDate'] != null
            ? DateTime.parse(json['rateDate'] as String)
            : DateTime.now(),
        ratePerEgg: (json['ratePerEgg'] as num?)?.toDouble() ?? 5.50,
        ratePer100Eggs: (json['ratePer100Eggs'] as num?)?.toDouble() ?? 550.0,
        ratePerTray: (json['ratePerTray'] as num?)?.toDouble() ?? 165.0,
        region: (json['region'] ?? 'Anand (Gujarat)') as String,
        notes: json['notes'] as String?,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'rateId': rateId,
        'rateDate': rateDate.toIso8601String().substring(0, 10),
        'ratePerEgg': ratePerEgg,
        'ratePer100Eggs': ratePer100Eggs,
        'ratePerTray': ratePerTray,
        'region': region,
        'notes': notes,
      };

  @override
  List<Object?> get props => [
        id,
        rateId,
        rateDate,
        ratePerEgg,
        ratePer100Eggs,
        ratePerTray,
        region,
        notes,
      ];
}
