import 'package:equatable/equatable.dart';

class VaccinationHealth extends Equatable {
  final String id;
  final String healthId;
  final String flockId;
  final String treatmentType;
  final String medicineName;
  final DateTime? scheduledDate;
  final DateTime? administeredDate;
  final String? dosage;
  final String status;
  final String? notes;

  const VaccinationHealth({
    required this.id,
    required this.healthId,
    required this.flockId,
    required this.treatmentType,
    required this.medicineName,
    this.scheduledDate,
    this.administeredDate,
    this.dosage,
    this.status = 'SCHEDULED',
    this.notes,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'healthId': healthId,
        'flockId': flockId,
        'treatmentType': treatmentType,
        'medicineName': medicineName,
        'scheduledDate': scheduledDate?.toIso8601String(),
        'administeredDate': administeredDate?.toIso8601String(),
        'dosage': dosage,
        'status': status,
        'notes': notes,
      };

  factory VaccinationHealth.fromJson(Map<String, dynamic> json) => VaccinationHealth(
        id: (json['id'] ?? json['_id'] ?? '') as String,
        healthId: (json['healthId'] ?? json['id'] ?? '') as String,
        flockId: (json['flockId'] ?? '') as String,
        treatmentType: (json['treatmentType'] ?? 'Vaccine') as String,
        medicineName: (json['medicineName'] ?? '') as String,
        scheduledDate: json['scheduledDate'] != null
            ? DateTime.parse(json['scheduledDate'] as String)
            : null,
        administeredDate: json['administeredDate'] != null
            ? DateTime.parse(json['administeredDate'] as String)
            : null,
        dosage: json['dosage'] as String?,
        status: (json['status'] ?? 'SCHEDULED') as String,
        notes: json['notes'] as String?,
      );

  @override
  List<Object?> get props => [
        id,
        healthId,
        flockId,
        treatmentType,
        medicineName,
        scheduledDate,
        administeredDate,
        dosage,
        status,
        notes,
      ];
}
