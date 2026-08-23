import 'dart:convert';

import '../../models/app_database.dart';
import '../../models/daily_record.dart';
import '../../models/farm.dart';
import '../../models/flock.dart';
import '../data_source.dart';
import '../local/local_data_source.dart';

/// Google Drive backup wrapper.
/// Uses local as working store; push/pull JSON backup to Drive when signed in.
///
/// Configure OAuth client IDs in Settings before production use.
class DriveDataSource implements DataSource {
  DriveDataSource(this._local);

  final LocalDataSource _local;

  bool isSignedIn = false;
  String? lastBackupAt;

  @override
  String get name => 'drive';

  @override
  Future<AppDatabase> load() => _local.load();

  @override
  Future<void> save(AppDatabase db) => _local.save(db);

  @override
  Future<List<Farm>> getFarms() => _local.getFarms();

  @override
  Future<Farm?> getFarm(String id) => _local.getFarm(id);

  @override
  Future<Farm> upsertFarm(Farm farm) => _local.upsertFarm(farm);

  @override
  Future<void> deleteFarm(String id) => _local.deleteFarm(id);

  @override
  Future<List<Flock>> getFlocks({String? farmId}) =>
      _local.getFlocks(farmId: farmId);

  @override
  Future<Flock?> getFlock(String id) => _local.getFlock(id);

  @override
  Future<Flock> upsertFlock(Flock flock) => _local.upsertFlock(flock);

  @override
  Future<void> deleteFlock(String id) => _local.deleteFlock(id);

  @override
  Future<List<DailyRecord>> getDailyRecords(String flockId) =>
      _local.getDailyRecords(flockId);

  @override
  Future<DailyRecord> upsertDailyRecord(DailyRecord record) =>
      _local.upsertDailyRecord(record);

  @override
  Future<void> deleteDailyRecord(String id) => _local.deleteDailyRecord(id);

  /// Returns JSON payload ready to upload to Google Drive.
  Future<String> prepareBackupPayload() => _local.exportJson();

  /// Restore from a Drive download / file pick.
  Future<void> restoreFromPayload(String json) => _local.importJson(json);

  Map<String, dynamic> backupMeta() => {
        'signedIn': isSignedIn,
        'lastBackupAt': lastBackupAt,
        'format': 'vakaliya_poultry_json_v1',
        'note':
            'Same document shape will map 1:1 to MongoDB collections later.',
      };

  String describeMigrationPath() {
    final sample = {
      'collections': {
        'farms': 'Farm documents',
        'flocks': 'Flock documents with farmId',
        'dailyRecords': 'DailyRecord documents with flockId',
      },
      'current': jsonEncode({'source': name}),
    };
    return const JsonEncoder.withIndent('  ').convert(sample);
  }
}
