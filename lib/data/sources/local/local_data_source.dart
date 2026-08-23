import 'dart:convert';
import 'dart:io';

import 'package:path_provider/path_provider.dart';

import '../../../core/constants/app_constants.dart';
import '../../models/app_database.dart';
import '../../models/daily_record.dart';
import '../../models/farm.dart';
import '../../models/flock.dart';
import '../data_source.dart';

class LocalDataSource implements DataSource {
  AppDatabase _cache = AppDatabase.empty();
  bool _loaded = false;

  @override
  String get name => 'local';

  Future<File> _file() async {
    final dir = await getApplicationDocumentsDirectory();
    return File('${dir.path}/${AppConstants.localDbFile}');
  }

  Future<void> _ensureLoaded() async {
    if (_loaded) return;
    final file = await _file();
    if (await file.exists()) {
      final raw = await file.readAsString();
      if (raw.trim().isNotEmpty) {
        _cache = AppDatabase.fromJson(
            jsonDecode(raw) as Map<String, dynamic>);
      }
    }
    _loaded = true;
  }

  Future<void> _persist() async {
    final file = await _file();
    _cache = _cache.copyWith(lastUpdated: DateTime.now());
    await file.writeAsString(
      const JsonEncoder.withIndent('  ').convert(_cache.toJson()),
    );
  }

  @override
  Future<AppDatabase> load() async {
    await _ensureLoaded();
    return _cache;
  }

  @override
  Future<void> save(AppDatabase db) async {
    _cache = db;
    _loaded = true;
    await _persist();
  }

  @override
  Future<List<Farm>> getFarms() async {
    await _ensureLoaded();
    final list = [..._cache.farms];
    list.sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
    return list;
  }

  @override
  Future<Farm?> getFarm(String id) async {
    await _ensureLoaded();
    try {
      return _cache.farms.firstWhere((e) => e.id == id);
    } catch (_) {
      return null;
    }
  }

  @override
  Future<Farm> upsertFarm(Farm farm) async {
    await _ensureLoaded();
    final farms = [..._cache.farms];
    final i = farms.indexWhere((e) => e.id == farm.id);
    if (i >= 0) {
      farms[i] = farm;
    } else {
      farms.add(farm);
    }
    _cache = _cache.copyWith(farms: farms);
    await _persist();
    return farm;
  }

  @override
  Future<void> deleteFarm(String id) async {
    await _ensureLoaded();
    final flockIds =
        _cache.flocks.where((f) => f.farmId == id).map((f) => f.id).toSet();
    _cache = _cache.copyWith(
      farms: _cache.farms.where((e) => e.id != id).toList(),
      flocks: _cache.flocks.where((e) => e.farmId != id).toList(),
      dailyRecords:
          _cache.dailyRecords.where((e) => !flockIds.contains(e.flockId)).toList(),
    );
    await _persist();
  }

  @override
  Future<List<Flock>> getFlocks({String? farmId}) async {
    await _ensureLoaded();
    var list = [..._cache.flocks];
    if (farmId != null) {
      list = list.where((e) => e.farmId == farmId).toList();
    }
    list.sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
    return list;
  }

  @override
  Future<Flock?> getFlock(String id) async {
    await _ensureLoaded();
    try {
      return _cache.flocks.firstWhere((e) => e.id == id);
    } catch (_) {
      return null;
    }
  }

  @override
  Future<Flock> upsertFlock(Flock flock) async {
    await _ensureLoaded();
    final flocks = [..._cache.flocks];
    final i = flocks.indexWhere((e) => e.id == flock.id);
    if (i >= 0) {
      flocks[i] = flock;
    } else {
      flocks.add(flock);
    }
    _cache = _cache.copyWith(flocks: flocks);
    await _persist();
    return flock;
  }

  @override
  Future<void> deleteFlock(String id) async {
    await _ensureLoaded();
    _cache = _cache.copyWith(
      flocks: _cache.flocks.where((e) => e.id != id).toList(),
      dailyRecords:
          _cache.dailyRecords.where((e) => e.flockId != id).toList(),
    );
    await _persist();
  }

  @override
  Future<List<DailyRecord>> getDailyRecords(String flockId) async {
    await _ensureLoaded();
    final list =
        _cache.dailyRecords.where((e) => e.flockId == flockId).toList();
    list.sort((a, b) => a.ageInDays.compareTo(b.ageInDays));
    return list;
  }

  @override
  Future<DailyRecord> upsertDailyRecord(DailyRecord record) async {
    await _ensureLoaded();
    final records = [..._cache.dailyRecords];
    final i = records.indexWhere((e) =>
        e.id == record.id ||
        (e.flockId == record.flockId &&
            e.date.year == record.date.year &&
            e.date.month == record.date.month &&
            e.date.day == record.date.day));
    if (i >= 0) {
      records[i] = record.copyWith(id: records[i].id);
    } else {
      records.add(record);
    }
    _cache = _cache.copyWith(dailyRecords: records);
    await _persist();
    return record;
  }

  @override
  Future<void> deleteDailyRecord(String id) async {
    await _ensureLoaded();
    _cache = _cache.copyWith(
      dailyRecords: _cache.dailyRecords.where((e) => e.id != id).toList(),
    );
    await _persist();
  }

  /// Export full DB JSON for Drive / sharing.
  Future<String> exportJson() async {
    await _ensureLoaded();
    return const JsonEncoder.withIndent('  ').convert(_cache.toJson());
  }

  Future<void> importJson(String raw) async {
    _cache = AppDatabase.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    _loaded = true;
    await _persist();
  }
}
