import '../models/app_database.dart';
import '../models/daily_record.dart';
import '../models/farm.dart';
import '../models/flock.dart';
import '../sources/data_source.dart';
import '../sources/drive/drive_data_source.dart';
import '../sources/local/local_data_source.dart';
import '../sources/remote/remote_api_data_source.dart';

enum DataBackend { local, drive, api }

/// Single entry for the app. Change [backend] later to api/mongo.
class PoultryRepository {
  PoultryRepository({
    LocalDataSource? local,
    DriveDataSource? drive,
    RemoteApiDataSource? remote,
    DataBackend backend = DataBackend.local,
  })  : _local = local ?? LocalDataSource(),
        _remote = remote ?? RemoteApiDataSource(),
        _backend = backend {
    _drive = drive ?? DriveDataSource(_local);
  }

  final LocalDataSource _local;
  late final DriveDataSource _drive;
  final RemoteApiDataSource _remote;
  DataBackend _backend;

  DataBackend get backend => _backend;
  LocalDataSource get local => _local;
  DriveDataSource get drive => _drive;

  void setBackend(DataBackend backend) {
    _backend = backend;
  }

  DataSource get _active {
    switch (_backend) {
      case DataBackend.local:
        return _local;
      case DataBackend.drive:
        return _drive;
      case DataBackend.api:
        return _remote;
    }
  }

  String get activeSourceName => _active.name;

  Future<AppDatabase> loadAll() => _active.load();
  Future<void> saveAll(AppDatabase db) => _active.save(db);

  Future<List<Farm>> getFarms() => _active.getFarms();
  Future<Farm?> getFarm(String id) => _active.getFarm(id);
  Future<Farm> upsertFarm(Farm farm) => _active.upsertFarm(farm);
  Future<void> deleteFarm(String id) => _active.deleteFarm(id);

  Future<List<Flock>> getFlocks({String? farmId}) =>
      _active.getFlocks(farmId: farmId);
  Future<Flock?> getFlock(String id) => _active.getFlock(id);
  Future<Flock> upsertFlock(Flock flock) => _active.upsertFlock(flock);
  Future<void> deleteFlock(String id) => _active.deleteFlock(id);

  Future<List<DailyRecord>> getDailyRecords(String flockId) =>
      _active.getDailyRecords(flockId);
  Future<DailyRecord> upsertDailyRecord(DailyRecord record) =>
      _active.upsertDailyRecord(record);
  Future<void> deleteDailyRecord(String id) =>
      _active.deleteDailyRecord(id);

  Future<String> exportLocalJson() => _local.exportJson();
  Future<void> importLocalJson(String json) => _local.importJson(json);

  Future<String> prepareDriveBackup() => _drive.prepareBackupPayload();
  Future<void> restoreDriveBackup(String json) =>
      _drive.restoreFromPayload(json);
}
