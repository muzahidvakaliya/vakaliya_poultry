import '../../models/app_database.dart';
import '../../models/daily_record.dart';
import '../../models/farm.dart';
import '../../models/flock.dart';
import '../data_source.dart';

/// Future MongoDB / REST API source.
/// Keep method signatures identical so UI never changes when you host Mongo.
class RemoteApiDataSource implements DataSource {
  RemoteApiDataSource({this.baseUrl = ''});

  /// Example: https://api.yourdomain.com/v1
  final String baseUrl;

  @override
  String get name => 'api';

  Never _notReady() => throw UnsupportedError(
        'Mongo/API source is ready in design only. '
        'Set baseUrl and implement HTTP calls when you host MongoDB. '
        'Document shape matches AppDatabase.toJson().',
      );

  @override
  Future<AppDatabase> load() async => _notReady();

  @override
  Future<void> save(AppDatabase db) async => _notReady();

  @override
  Future<List<Farm>> getFarms() async => _notReady();

  @override
  Future<Farm?> getFarm(String id) async => _notReady();

  @override
  Future<Farm> upsertFarm(Farm farm) async => _notReady();

  @override
  Future<void> deleteFarm(String id) async => _notReady();

  @override
  Future<List<Flock>> getFlocks({String? farmId}) async => _notReady();

  @override
  Future<Flock?> getFlock(String id) async => _notReady();

  @override
  Future<Flock> upsertFlock(Flock flock) async => _notReady();

  @override
  Future<void> deleteFlock(String id) async => _notReady();

  @override
  Future<List<DailyRecord>> getDailyRecords(String flockId) async =>
      _notReady();

  @override
  Future<DailyRecord> upsertDailyRecord(DailyRecord record) async =>
      _notReady();

  @override
  Future<void> deleteDailyRecord(String id) async => _notReady();
}
