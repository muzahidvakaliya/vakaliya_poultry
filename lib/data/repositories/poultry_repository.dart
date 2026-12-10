import 'dart:convert';

import '../../core/api/api_client.dart';
import '../../core/utils/json_utils.dart';
import '../models/app_database.dart';
import '../models/daily_record.dart';
import '../models/farm.dart';
import '../models/flock.dart';
import '../models/stock_entry.dart';

/// Feed and egg stock of one farm.
class StockBalance {
  final double feedKg;
  final int eggs;
  const StockBalance({required this.feedKg, required this.eggs});
}

/// All farm data lives on the server (MongoDB via the Spring Boot API). Nothing is stored on the phone.
class PoultryRepository {
  PoultryRepository(this.api);

  final ApiClient api;

  static List<Map<String, dynamic>> _list(dynamic data) =>
      (data as List<dynamic>? ?? const []).cast<Map<String, dynamic>>();

  // Farms -------------------------------------------------------------------

  Future<List<Farm>> getFarms() async {
    final farms = _list(await api.get('/farms')).map(Farm.fromJson).toList();
    farms.sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
    return farms;
  }

  Future<Farm> createFarm(Farm farm) async {
    final body = farm.toJson()..remove('farmId'); // the server assigns the code
    return Farm.fromJson(await api.post('/farms', body) as Map<String, dynamic>);
  }

  Future<Farm> updateFarm(Farm farm) async =>
      Farm.fromJson(await api.put('/farms/${farm.id}', farm.toJson()) as Map<String, dynamic>);

  Future<void> deleteFarm(String id) => api.delete('/farms/$id');

  Future<Farm> uploadFarmPhoto(String farmId, List<int> bytes, String filename) async =>
      Farm.fromJson(await api.upload('/farms/$farmId/photo', bytes, filename) as Map<String, dynamic>);

  Future<Farm> deleteFarmPhoto(String farmId) async =>
      Farm.fromJson(await api.delete('/farms/$farmId/photo') as Map<String, dynamic>);

  // Flocks ------------------------------------------------------------------

  Future<List<Flock>> getFlocks({required String farmId}) async {
    final flocks = _list(await api.get('/flocks', query: {'farmId': farmId})).map(Flock.fromJson).toList();
    flocks.sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
    return flocks;
  }

  Future<Flock> getFlock(String id) async =>
      Flock.fromJson(await api.get('/flocks/$id') as Map<String, dynamic>);

  Future<Flock> createFlock(Flock flock) async {
    final body = flock.toJson()..remove('flockId');
    return Flock.fromJson(await api.post('/flocks', body) as Map<String, dynamic>);
  }

  Future<Flock> updateFlock(Flock flock) async =>
      Flock.fromJson(await api.put('/flocks/${flock.id}', flock.toJson()) as Map<String, dynamic>);

  Future<void> deleteFlock(String id) => api.delete('/flocks/$id');

  // Daily logs --------------------------------------------------------------

  Future<List<DailyRecord>> getDailyRecords(String flockId) async {
    final records = _list(await api.get('/daily-logs', query: {'flockId': flockId}))
        .map(DailyRecord.fromJson)
        .toList();
    records.sort((a, b) => a.date.compareTo(b.date));
    return records;
  }

  /// Saves the flock's log for that day (creates it or replaces that day's numbers).
  /// The server updates the live bird count and the feed/egg stock.
  Future<DailyRecord> saveDailyRecord(DailyRecord record) async {
    final body = record.toJson()..remove('logId');
    return DailyRecord.fromJson(await api.post('/daily-logs/upsert', body) as Map<String, dynamic>);
  }

  Future<void> deleteDailyRecord(String id) => api.delete('/daily-logs/$id');

  // Stock -------------------------------------------------------------------

  Future<List<StockEntry>> getStockEntries(String farmId) async =>
      _list(await api.get('/stock', query: {'farmId': farmId})).map(StockEntry.fromJson).toList();

  /// [excludeRefId] leaves out one daily log's movements ("stock before today" while editing today).
  Future<StockBalance> stockBalance(String farmId, {String? excludeRefId}) async {
    final data = await api.get('/stock/balance', query: {'farmId': farmId, 'excludeRefId': excludeRefId})
        as Map<String, dynamic>;
    return StockBalance(
      feedKg: asDouble(data['feedKg']) ?? 0,
      eggs: asInt(data['eggs']) ?? 0,
    );
  }

  /// Manual movement: [type] is purchase, sale or adjustment. For a sale send the positive quantity.
  Future<StockEntry> addStockEntry({
    required String farmId,
    required StockItem item,
    required StockMoveType type,
    required double quantity,
    DateTime? date,
    double? unitPrice,
    String? note,
  }) async {
    final data = await api.post('/stock', {
      'farmId': farmId,
      'item': item.name.toUpperCase(),
      'type': type.name.toUpperCase(),
      'quantity': quantity,
      'date': ymd(date ?? DateTime.now()),
      'unitPrice': unitPrice,
      'note': note,
    });
    return StockEntry.fromJson(data as Map<String, dynamic>);
  }

  Future<void> deleteStockEntry(String id) => api.delete('/stock/$id');

  // Dashboard & export --------------------------------------------------------

  /// Totals for the logged-in account plus today's egg rate and weather.
  Future<Map<String, dynamic>> getDashboard() async =>
      (await api.get('/reports/dashboard') as Map<String, dynamic>?) ?? const {};

  /// Everything in the account as one JSON file (for sharing / keeping a copy).
  Future<String> exportAllJson() async {
    final farms = await getFarms();
    final flocks = <Flock>[];
    final records = <DailyRecord>[];
    final stock = <StockEntry>[];
    for (final farm in farms) {
      final farmFlocks = await getFlocks(farmId: farm.id);
      flocks.addAll(farmFlocks);
      for (final flock in farmFlocks) {
        records.addAll(await getDailyRecords(flock.id));
      }
      stock.addAll(await getStockEntries(farm.id));
    }
    final db = AppDatabase(
      farms: farms,
      flocks: flocks,
      dailyRecords: records,
      stockEntries: stock,
      lastUpdated: DateTime.now(),
    );
    return const JsonEncoder.withIndent('  ').convert(db.toJson());
  }
}
