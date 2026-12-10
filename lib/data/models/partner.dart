import 'package:equatable/equatable.dart';

class Partner extends Equatable {
  final String id;
  final String partnerId;
  final String? userId;
  final String partnerName;
  final String? partnerType;
  final double commissionRate;
  final DateTime? agreementDate;
  final String status;
  final DateTime createdDate;

  const Partner({
    required this.id,
    required this.partnerId,
    this.userId,
    required this.partnerName,
    this.partnerType,
    this.commissionRate = 0.0,
    this.agreementDate,
    this.status = 'ACTIVE',
    required this.createdDate,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'partnerId': partnerId,
        'userId': userId,
        'partnerName': partnerName,
        'partnerType': partnerType,
        'commissionRate': commissionRate,
        'agreementDate': agreementDate?.toIso8601String(),
        'status': status,
        'createdDate': createdDate.toIso8601String(),
      };

  factory Partner.fromJson(Map<String, dynamic> json) => Partner(
        id: (json['id'] ?? json['_id'] ?? '') as String,
        partnerId: (json['partnerId'] ?? json['id'] ?? '') as String,
        userId: json['userId'] as String?,
        partnerName: (json['partnerName'] ?? '') as String,
        partnerType: json['partnerType'] as String?,
        commissionRate: (json['commissionRate'] as num?)?.toDouble() ?? 0.0,
        agreementDate: json['agreementDate'] != null
            ? DateTime.parse(json['agreementDate'] as String)
            : null,
        status: (json['status'] ?? 'ACTIVE') as String,
        createdDate: json['createdDate'] != null
            ? DateTime.parse(json['createdDate'] as String)
            : DateTime.now(),
      );

  @override
  List<Object?> get props => [
        id,
        partnerId,
        userId,
        partnerName,
        partnerType,
        commissionRate,
        agreementDate,
        status,
        createdDate,
      ];
}
