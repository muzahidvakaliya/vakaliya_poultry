import 'package:equatable/equatable.dart';

class FeedInventory extends Equatable {
  final String id;
  final String feedId;
  final String? farmId;
  final String? partnerId;
  final String feedType;
  final String? brand;
  final double quantityKg;
  final double unitPrice;
  final DateTime lastUpdated;

  const FeedInventory({
    required this.id,
    required this.feedId,
    this.farmId,
    this.partnerId,
    required this.feedType,
    this.brand,
    this.quantityKg = 0.0,
    this.unitPrice = 0.0,
    required this.lastUpdated,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'feedId': feedId,
        'farmId': farmId,
        'partnerId': partnerId,
        'feedType': feedType,
        'brand': brand,
        'quantityKg': quantityKg,
        'unitPrice': unitPrice,
        'lastUpdated': lastUpdated.toIso8601String(),
      };

  factory FeedInventory.fromJson(Map<String, dynamic> json) => FeedInventory(
        id: (json['id'] ?? json['_id'] ?? '') as String,
        feedId: (json['feedId'] ?? json['id'] ?? '') as String,
        farmId: json['farmId'] as String?,
        partnerId: json['partnerId'] as String?,
        feedType: (json['feedType'] ?? 'Starter') as String,
        brand: json['brand'] as String?,
        quantityKg: (json['quantityKg'] as num?)?.toDouble() ?? 0.0,
        unitPrice: (json['unitPrice'] as num?)?.toDouble() ?? 0.0,
        lastUpdated: json['lastUpdated'] != null
            ? DateTime.parse(json['lastUpdated'] as String)
            : DateTime.now(),
      );

  @override
  List<Object?> get props => [
        id,
        feedId,
        farmId,
        partnerId,
        feedType,
        brand,
        quantityKg,
        unitPrice,
        lastUpdated,
      ];
}
