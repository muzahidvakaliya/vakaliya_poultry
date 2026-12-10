import 'package:equatable/equatable.dart';

import '../../core/utils/json_utils.dart';

class Farm extends Equatable {
  final String id;
  final String farmId;
  final String name;
  final String? location;
  final String? ownerName;
  final String? ownerId;
  final String? partnerId;
  final String? phone;
  final int totalCapacity;
  final int shedCount;
  final String status;
  final bool active;
  final DateTime createdAt;
  final DateTime updatedAt;

  /// Server id of the farm's picture (shown via /api/images/{photoId}).
  final String? photoId;

  const Farm({
    required this.id,
    String? farmId,
    required this.name,
    this.location,
    this.ownerName,
    this.ownerId,
    this.partnerId,
    this.phone,
    this.totalCapacity = 10000,
    this.shedCount = 2,
    this.status = 'ACTIVE',
    this.active = true,
    required this.createdAt,
    required this.updatedAt,
    this.photoId,
  }) : farmId = farmId ?? id;

  Farm copyWith({
    String? id,
    String? farmId,
    String? name,
    String? location,
    String? ownerName,
    String? ownerId,
    String? partnerId,
    String? phone,
    int? totalCapacity,
    int? shedCount,
    String? status,
    bool? active,
    DateTime? createdAt,
    DateTime? updatedAt,
    String? photoId,
  }) {
    return Farm(
      id: id ?? this.id,
      farmId: farmId ?? this.farmId,
      name: name ?? this.name,
      location: location ?? this.location,
      ownerName: ownerName ?? this.ownerName,
      ownerId: ownerId ?? this.ownerId,
      partnerId: partnerId ?? this.partnerId,
      phone: phone ?? this.phone,
      totalCapacity: totalCapacity ?? this.totalCapacity,
      shedCount: shedCount ?? this.shedCount,
      status: status ?? this.status,
      active: active ?? this.active,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      photoId: photoId ?? this.photoId,
    );
  }

  /// Body sent to the backend (server assigns ids and tenant).
  Map<String, dynamic> toJson() => {
        'farmId': farmId,
        'farmName': name,
        'location': location,
        'ownerName': ownerName,
        'ownerId': ownerId,
        'partnerId': partnerId,
        'phone': phone,
        'totalCapacity': totalCapacity,
        'shedCount': shedCount,
        'status': status,
        'active': active,
      };

  /// Reads the backend format, and the old on-phone backup format.
  /// [id] is the farm's business code (FRM-...), which the server uses to link flocks and stock.
  factory Farm.fromJson(Map<String, dynamic> json) {
    final code = asString(pick(json, ['farmId', 'id', '_id'])) ?? '';
    return Farm(
      id: code,
      farmId: code,
      name: asString(pick(json, ['farmName', 'name'])) ?? '',
      location: asString(json['location']),
      ownerName: asString(json['ownerName']),
      ownerId: asString(json['ownerId']),
      partnerId: asString(json['partnerId']),
      phone: asString(json['phone']),
      totalCapacity: asInt(json['totalCapacity']) ?? 10000,
      shedCount: asInt(json['shedCount']) ?? 2,
      status: asString(json['status']) ?? 'ACTIVE',
      active: (json['active'] as bool?) ?? true,
      createdAt: parseDate(pick(json, ['createdDate', 'createdAt'])) ?? DateTime.now(),
      updatedAt: parseDate(pick(json, ['updatedDate', 'updatedAt'])) ??
          parseDate(pick(json, ['createdDate', 'createdAt'])) ??
          DateTime.now(),
      photoId: asString(json['photoId']),
    );
  }

  @override
  List<Object?> get props => [
        id,
        farmId,
        name,
        location,
        ownerName,
        ownerId,
        partnerId,
        phone,
        totalCapacity,
        shedCount,
        status,
        active,
        createdAt,
        updatedAt,
        photoId,
      ];
}
