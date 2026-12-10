import 'daily_record.dart';
import 'farm.dart';
import 'flock.dart';
import 'stock_entry.dart';

/// Root document shape — same JSON works for local, Drive, and future Mongo/API.
class AppDatabase {
  final String version;
  final List<Farm> farms;
  final List<Flock> flocks;
  final List<DailyRecord> dailyRecords;
  final List<StockEntry> stockEntries;
  final DateTime lastUpdated;

  const AppDatabase({
    this.version = '1.0.0',
    this.farms = const [],
    this.flocks = const [],
    this.dailyRecords = const [],
    this.stockEntries = const [],
    required this.lastUpdated,
  });

  factory AppDatabase.empty() => AppDatabase(lastUpdated: DateTime.now());

  AppDatabase copyWith({
    String? version,
    List<Farm>? farms,
    List<Flock>? flocks,
    List<DailyRecord>? dailyRecords,
    List<StockEntry>? stockEntries,
    DateTime? lastUpdated,
  }) {
    return AppDatabase(
      version: version ?? this.version,
      farms: farms ?? this.farms,
      flocks: flocks ?? this.flocks,
      dailyRecords: dailyRecords ?? this.dailyRecords,
      stockEntries: stockEntries ?? this.stockEntries,
      lastUpdated: lastUpdated ?? this.lastUpdated,
    );
  }

  Map<String, dynamic> toJson() => {
        'version': version,
        'farms': farms.map((e) => e.toJson()).toList(),
        'flocks': flocks.map((e) => e.toJson()).toList(),
        'dailyRecords': dailyRecords.map((e) => e.toJson()).toList(),
        'stockEntries': stockEntries.map((e) => e.toJson()).toList(),
        'lastUpdated': lastUpdated.toIso8601String(),
      };

  factory AppDatabase.fromJson(Map<String, dynamic> json) => AppDatabase(
        version: json['version'] as String? ?? '1.0.0',
        farms: (json['farms'] as List<dynamic>? ?? [])
            .map((e) => Farm.fromJson(e as Map<String, dynamic>))
            .toList(),
        flocks: (json['flocks'] as List<dynamic>? ?? [])
            .map((e) => Flock.fromJson(e as Map<String, dynamic>))
            .toList(),
        dailyRecords: (json['dailyRecords'] as List<dynamic>? ?? [])
            .map((e) => DailyRecord.fromJson(e as Map<String, dynamic>))
            .toList(),
        // Older backups have no stock ledger: start empty.
        stockEntries: (json['stockEntries'] as List<dynamic>? ?? [])
            .map((e) => StockEntry.fromJson(e as Map<String, dynamic>))
            .toList(),
        lastUpdated: json['lastUpdated'] != null
            ? DateTime.parse(json['lastUpdated'] as String)
            : DateTime.now(),
      );
}
