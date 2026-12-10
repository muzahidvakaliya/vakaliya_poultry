import 'package:equatable/equatable.dart';

import '../../core/utils/json_utils.dart';

/// What is being counted. Feed is in kg, eggs are a count.
enum StockItem { feed, egg }

/// Why the stock changed.
enum StockMoveType { purchase, consumption, production, sale, adjustment }

/// One movement in a farm's stock ledger, stored on the server. The stock is the sum of all
/// movements; the server replaces a day's movements whenever that day's log changes.
///
/// [quantity] is signed: positive adds to stock (purchase, eggs collected),
/// negative removes it (feed eaten, eggs sold).
class StockEntry extends Equatable {
  final String id;
  final String farmId;
  final String? flockId;
  final StockItem item;
  final StockMoveType type;
  final double quantity;
  final DateTime date;

  /// The daily record that created this movement (null for manual purchases/sales).
  final String? refId;
  final double? unitPrice;
  final String? note;
  final DateTime createdAt;

  const StockEntry({
    required this.id,
    required this.farmId,
    this.flockId,
    required this.item,
    required this.type,
    required this.quantity,
    required this.date,
    this.refId,
    this.unitPrice,
    this.note,
    required this.createdAt,
  });

  /// Backend format: item FEED|EGG, type PURCHASE|SALE|... in upper case.
  Map<String, dynamic> toJson() => {
        'entryId': id,
        'farmId': farmId,
        'flockId': flockId,
        'item': item.name.toUpperCase(),
        'type': type.name.toUpperCase(),
        'quantity': quantity,
        'date': ymd(date),
        'refId': refId,
        'unitPrice': unitPrice,
        'note': note,
        'createdDate': createdAt.toIso8601String(),
      };

  factory StockEntry.fromJson(Map<String, dynamic> json) {
    final item = (asString(json['item']) ?? 'feed').toLowerCase();
    final type = (asString(json['type']) ?? 'adjustment').toLowerCase();
    return StockEntry(
      id: asString(pick(json, ['entryId', 'id', '_id'])) ?? '',
      farmId: asString(json['farmId']) ?? '',
      flockId: asString(json['flockId']),
      item: StockItem.values.firstWhere((e) => e.name == item, orElse: () => StockItem.feed),
      type: StockMoveType.values.firstWhere((e) => e.name == type, orElse: () => StockMoveType.adjustment),
      quantity: asDouble(json['quantity']) ?? 0,
      date: parseDate(json['date']) ?? DateTime.now(),
      refId: asString(json['refId']),
      unitPrice: asDouble(json['unitPrice']),
      note: asString(json['note']),
      createdAt: parseDate(pick(json, ['createdDate', 'createdAt'])) ?? DateTime.now(),
    );
  }

  @override
  List<Object?> get props =>
      [id, farmId, flockId, item, type, quantity, date, refId, unitPrice, note, createdAt];
}
