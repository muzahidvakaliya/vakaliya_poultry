import 'package:equatable/equatable.dart';

class Expense extends Equatable {
  final String id;
  final String expenseId;
  final String? farmId;
  final String? flockId;
  final String category;
  final double amount;
  final DateTime expenseDate;
  final String paymentStatus;
  final String? description;
  final String? recordedBy;

  const Expense({
    required this.id,
    required this.expenseId,
    this.farmId,
    this.flockId,
    required this.category,
    required this.amount,
    required this.expenseDate,
    this.paymentStatus = 'PAID',
    this.description,
    this.recordedBy,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'expenseId': expenseId,
        'farmId': farmId,
        'flockId': flockId,
        'category': category,
        'amount': amount,
        'expenseDate': expenseDate.toIso8601String(),
        'paymentStatus': paymentStatus,
        'description': description,
        'recordedBy': recordedBy,
      };

  factory Expense.fromJson(Map<String, dynamic> json) => Expense(
        id: (json['id'] ?? json['_id'] ?? '') as String,
        expenseId: (json['expenseId'] ?? json['id'] ?? '') as String,
        farmId: json['farmId'] as String?,
        flockId: json['flockId'] as String?,
        category: (json['category'] ?? 'General') as String,
        amount: (json['amount'] as num?)?.toDouble() ?? 0.0,
        expenseDate: json['expenseDate'] != null
            ? DateTime.parse(json['expenseDate'] as String)
            : DateTime.now(),
        paymentStatus: (json['paymentStatus'] ?? 'PAID') as String,
        description: json['description'] as String?,
        recordedBy: json['recordedBy'] as String?,
      );

  @override
  List<Object?> get props => [
        id,
        expenseId,
        farmId,
        flockId,
        category,
        amount,
        expenseDate,
        paymentStatus,
        description,
        recordedBy,
      ];
}
