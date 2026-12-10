import 'package:equatable/equatable.dart';

class Owner extends Equatable {
  final String id;
  final String ownerId;
  final String? userId;
  final String ownerName;
  final String? companyName;
  final double ownershipPercent;
  final String? taxId;
  final String status;
  final DateTime createdDate;

  const Owner({
    required this.id,
    required this.ownerId,
    this.userId,
    required this.ownerName,
    this.companyName,
    this.ownershipPercent = 100.0,
    this.taxId,
    this.status = 'ACTIVE',
    required this.createdDate,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'ownerId': ownerId,
        'userId': userId,
        'ownerName': ownerName,
        'companyName': companyName,
        'ownershipPercent': ownershipPercent,
        'taxId': taxId,
        'status': status,
        'createdDate': createdDate.toIso8601String(),
      };

  factory Owner.fromJson(Map<String, dynamic> json) => Owner(
        id: (json['id'] ?? json['_id'] ?? '') as String,
        ownerId: (json['ownerId'] ?? json['id'] ?? '') as String,
        userId: json['userId'] as String?,
        ownerName: (json['ownerName'] ?? '') as String,
        companyName: json['companyName'] as String?,
        ownershipPercent: (json['ownershipPercent'] as num?)?.toDouble() ?? 100.0,
        taxId: json['taxId'] as String?,
        status: (json['status'] ?? 'ACTIVE') as String,
        createdDate: json['createdDate'] != null
            ? DateTime.parse(json['createdDate'] as String)
            : DateTime.now(),
      );

  @override
  List<Object?> get props => [
        id,
        ownerId,
        userId,
        ownerName,
        companyName,
        ownershipPercent,
        taxId,
        status,
        createdDate,
      ];
}
