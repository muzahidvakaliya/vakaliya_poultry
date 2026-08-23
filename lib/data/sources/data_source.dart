import '../models/app_database.dart';
import '../models/daily_record.dart';
import '../models/farm.dart';
import '../models/flock.dart';

/// Abstract data source — swap Local / Drive / Mongo API without changing UI.
abstract class DataSource {
  String get name;

  Future<AppDatabase> load();
  Future<void> save(AppDatabase db);

  Future<List<Farm>> getFarms();
  Future<Farm?> getFarm(String id);
  Future<Farm> upsertFarm(Farm farm);
  Future<void> deleteFarm(String id);

  Future<List<Flock>> getFlocks({String? farmId});
  Future<Flock?> getFlock(String id);
  Future<Flock> upsertFlock(Flock flock);
  Future<void> deleteFlock(String id);

  Future<List<DailyRecord>> getDailyRecords(String flockId);
  Future<DailyRecord> upsertDailyRecord(DailyRecord record);
  Future<void> deleteDailyRecord(String id);
}
