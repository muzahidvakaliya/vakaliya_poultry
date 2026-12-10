import 'package:equatable/equatable.dart';

class Sale extends Equatable {
  final String id;
  final String saleId;
  final String flockId;
  final String? partnerId;
  final int birdsSold;
  final double totalWeightKg;
  final double pricePerKg;
  final double totalAmount;
  final DateTime saleDate;
  final String paymentStatus;

  const Sale({
    required this.id,
    required this.saleId,
    required this.flockId,
    this.partnerId,
    this.birdsSold = 0,
    this.totalWeightKg = 0.0,
    this.pricePerKg = 0.0,
    this.totalAmount = 0.0,
    required this.saleDate,
    this.paymentStatus = 'PAID',
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'saleId': saleId,
        'flockId': flockId,
        'partnerId': partnerId,
        'birdsSold': birdsSold,
        'totalWeightKg': totalWeightKg,
        'pricePerKg': pricePerKg,
        'totalAmount': totalAmount,
        'saleDate': saleDate.toIso8601String(),
        'paymentStatus': paymentStatus,
      };

  factory Sale.fromJson(Map<String, dynamic> json) => Sale(
        id: (json['id'] ?? json['_id'] ?? '') as String,
        saleId: (json['saleId'] ?? json['id'] ?? '') as String,
        flockId: (json['flockId'] ?? '') as String,
        partnerId: json['partnerId'] as String?,
        birdsSold: (json['birdsSold'] as num?)?.toInt() ?? 0,
        totalWeightKg: (json['totalWeightKg'] as num?)?.toDouble() ?? 0.0,
        pricePerKg: (json['pricePerKg'] as num?)?.toDouble() ?? 0.0,
        totalAmount: (json['totalAmount'] as num?)?.toDouble() ?? 0.0,
        saleDate: json['saleDate'] != null
            ? DateTime.parse(json['saleDate'] as String)
            : DateTime.now(),
        paymentStatus: (json['paymentStatus'] ?? 'PAID') as String,
      );

  @override
  List<Object?> get props => [
        id,
        saleId,
        flockId,
        partnerId,
        birdsSold,
        totalWeightKg,
        pricePerKg,
        totalAmount,
        saleDate,
        paymentStatus,
      ];
}
