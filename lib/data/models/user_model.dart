import 'package:equatable/equatable.dart';

class UserModel extends Equatable {
  final String id;
  final String userId;
  final String firstName;
  final String lastName;
  final String? dialCode;
  final String? phoneNumber;
  final String email;
  final String role;
  final String? address;
  final bool active;
  final String status;
  final DateTime createdDate;
  final String? photoId;

  const UserModel({
    required this.id,
    required this.userId,
    required this.firstName,
    required this.lastName,
    this.dialCode,
    this.phoneNumber,
    required this.email,
    required this.role,
    this.address,
    this.active = true,
    this.status = 'ACTIVE',
    required this.createdDate,
    this.photoId,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'userId': userId,
        'firstName': firstName,
        'lastName': lastName,
        'dialCode': dialCode,
        'phoneNumber': phoneNumber,
        'email': email,
        'role': role,
        'address': address,
        'active': active,
        'status': status,
        'createdDate': createdDate.toIso8601String(),
        'photoId': photoId,
      };

  factory UserModel.fromJson(Map<String, dynamic> json) => UserModel(
        id: (json['id'] ?? json['_id'] ?? '') as String,
        userId: (json['userId'] ?? json['id'] ?? '') as String,
        firstName: (json['firstName'] ?? '') as String,
        lastName: (json['lastName'] ?? '') as String,
        dialCode: json['dialCode'] as String?,
        phoneNumber: json['phoneNumber'] as String?,
        email: (json['email'] ?? '') as String,
        role: (json['role'] ?? 'FARM_MANAGER') as String,
        address: json['address'] as String?,
        active: (json['active'] as bool?) ?? true,
        status: (json['status'] ?? 'ACTIVE') as String,
        createdDate: json['createdDate'] != null
            ? DateTime.parse(json['createdDate'] as String)
            : DateTime.now(),
        photoId: json['photoId'] as String?,
      );

  @override
  List<Object?> get props => [
        id,
        userId,
        firstName,
        lastName,
        dialCode,
        phoneNumber,
        email,
        role,
        address,
        active,
        status,
        createdDate,
        photoId,
      ];
}
