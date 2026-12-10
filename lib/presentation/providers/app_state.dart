import 'dart:convert';

import 'package:flutter/foundation.dart';

import '../../data/models/app_database.dart';
import '../../data/models/daily_record.dart';
import '../../data/models/farm.dart';
import '../../data/models/flock.dart';
import '../../data/models/stock_entry.dart';
import '../../data/repositories/poultry_repository.dart';
import '../../domain/services/daily_entry_calculator.dart';
import '../../domain/services/flock_calculator.dart';

/// Screen state for the logged-in user. Every change is sent to the server first and the
/// screen then shows what the server saved; nothing is kept on the phone.
class AppState extends ChangeNotifier {
  AppState(this._repo);

  final PoultryRepository _repo;

  bool loading = true;
  String? error;
  List<Farm> farms = [];
  List<Flock> flocks = [];
  Farm? selectedFarm;
  Flock? selectedFlock;
  List<DailyRecord> dailyRecords = [];
  FlockSummary? flockSummary;

  /// Account totals, today's egg rate and weather (from /reports/dashboard).
  Map<String, dynamic> dashboard = const {};

  /// Stock of the selected farm (all its flocks share one feed store and one egg store).
  double feedStockKg = 0;
  int eggStock = 0;
  List<StockEntry> stockEntries = [];

  PoultryRepository get repo => _repo;

  Future<void> init() async {
    loading = true;
    error = null;
    notifyListeners();
    try {
      farms = await _repo.getFarms();
      await _loadDashboard();
    } catch (e) {
      error = e.toString();
    } finally {
      loading = false;
      notifyListeners();
    }
  }

  Future<void> _loadDashboard() async {
    try {
      dashboard = await _repo.getDashboard();
    } catch (_) {
      // The banner is optional; farms still show without it.
    }
  }

  Future<void> refreshFarms() async {
    try {
      farms = await _repo.getFarms();
      error = null;
      await _loadDashboard();
    } catch (e) {
      error = e.toString();
    }
    notifyListeners();
  }

  Future<void> selectFarm(Farm farm) async {
    selectedFarm = farm;
    flocks = await _repo.getFlocks(farmId: farm.id);
    selectedFlock = null;
    dailyRecords = [];
    flockSummary = null;
    await _refreshStock();
    notifyListeners();
  }

  Future<void> selectFlock(Flock flock) async {
    final fresh = await _repo.getFlock(flock.id);
    selectedFlock = fresh;
    dailyRecords = await _repo.getDailyRecords(fresh.id);
    flockSummary = FlockCalculator.summarize(fresh, dailyRecords);
    await _refreshStock();
    notifyListeners();
  }

  String? get _stockFarmId => selectedFlock?.farmId ?? selectedFarm?.id;

  Future<void> _refreshStock() async {
    final farmId = _stockFarmId;
    if (farmId == null) {
      feedStockKg = 0;
      eggStock = 0;
      stockEntries = [];
      return;
    }
    final balance = await _repo.stockBalance(farmId);
    feedStockKg = balance.feedKg;
    eggStock = balance.eggs;
    stockEntries = await _repo.getStockEntries(farmId);
  }

  // Farms ---------------------------------------------------------------------

  Future<Farm> addFarm({
    required String name,
    String? location,
    String? ownerName,
    String? phone,
  }) async {
    final now = DateTime.now();
    String? clean(String? v) => v == null || v.trim().isEmpty ? null : v.trim();
    final farm = await _repo.createFarm(Farm(
      id: '',
      name: name.trim(),
      location: clean(location),
      ownerName: clean(ownerName),
      phone: clean(phone),
      createdAt: now,
      updatedAt: now,
    ));
    await refreshFarms();
    return farm;
  }

  Future<void> updateFarm(Farm farm) async {
    final saved = await _repo.updateFarm(farm);
    if (selectedFarm?.id == farm.id) selectedFarm = saved;
    await refreshFarms();
  }

  Future<void> setFarmPhoto(Farm farm, List<int> bytes, String filename) async {
    _farmChanged(await _repo.uploadFarmPhoto(farm.id, bytes, filename));
  }

  Future<void> removeFarmPhoto(Farm farm) async {
    _farmChanged(await _repo.deleteFarmPhoto(farm.id));
  }

  void _farmChanged(Farm updated) {
    farms = [for (final f in farms) f.id == updated.id ? updated : f];
    if (selectedFarm?.id == updated.id) selectedFarm = updated;
    notifyListeners();
  }

  /// Deletes the farm on the server together with its flocks, daily logs and stock.
  Future<void> deleteFarm(String id) async {
    await _repo.deleteFarm(id);
    if (selectedFarm?.id == id) {
      selectedFarm = null;
      flocks = [];
      selectedFlock = null;
      dailyRecords = [];
      flockSummary = null;
    }
    await refreshFarms();
  }

  // Flocks --------------------------------------------------------------------

  Future<Flock> addFlock({
    required String farmId,
    required String flockNo,
    required String shedNo,
    required DateTime hatchDate,
    DateTime? purchaseDate,
    int ageAtPurchaseDays = 1,
    required int chicksReceived,
    double? avgWeight,
    List<bool>? disinfectionChecklist,
  }) async {
    final now = DateTime.now();
    final ageDays = ageAtPurchaseDays < 1 ? 1 : ageAtPurchaseDays;
    final currentAge =
        now.difference(DateTime(hatchDate.year, hatchDate.month, hatchDate.day)).inDays + 1;
    final flock = await _repo.createFlock(Flock(
      id: '',
      farmId: farmId,
      flockNo: flockNo.trim(),
      shedNo: shedNo.trim(),
      hatchDate: hatchDate,
      purchaseDate: purchaseDate ?? hatchDate,
      ageAtPurchaseDays: ageDays,
      chicksReceived: chicksReceived,
      averageChickWeightGm: avgWeight,
      phase: Flock.phaseForAgeDays(currentAge < 1 ? 1 : currentAge),
      disinfectionChecklist: disinfectionChecklist ?? List.filled(15, false),
      createdAt: now,
      updatedAt: now,
    ));
    if (selectedFarm?.id == farmId) flocks = await _repo.getFlocks(farmId: farmId);
    notifyListeners();
    return flock;
  }

  Future<void> updateFlock(Flock flock) async {
    final saved = await _repo.updateFlock(flock);
    if (selectedFarm != null) flocks = await _repo.getFlocks(farmId: selectedFarm!.id);
    if (selectedFlock?.id == flock.id) await selectFlock(saved);
    notifyListeners();
  }

  /// Deletes the flock on the server together with its daily logs and their stock movements.
  Future<void> deleteFlock(String id) async {
    await _repo.deleteFlock(id);
    if (selectedFlock?.id == id) {
      selectedFlock = null;
      dailyRecords = [];
      flockSummary = null;
    }
    if (selectedFarm != null) flocks = await _repo.getFlocks(farmId: selectedFarm!.id);
    await _refreshStock();
    notifyListeners();
  }

  // Daily logs ----------------------------------------------------------------

  /// Saves the flock's numbers for [date]. The server keeps one log per day and updates
  /// the live bird count and the farm's feed/egg stock from it.
  Future<void> saveDailyRecord({
    required DateTime date,
    double feedKg = 0,
    int eggs = 0,
    int mortality = 0,
    int culls = 0,
    double? bodyWeightGm,
    String? remark,
    DailyRecord? existing,
    String? feedSource = 'entered',
  }) async {
    final flock = selectedFlock;
    if (flock == null) return;
    final age = flock.ageInDays(date);
    await _repo.saveDailyRecord(DailyRecord(
      id: existing?.id ?? '',
      flockId: flock.id,
      date: DateTime(date.year, date.month, date.day),
      ageInDays: age < 1 ? 1 : age,
      feedKg: feedKg,
      eggsCollected: eggs,
      mortality: mortality,
      culls: culls,
      bodyWeightGm: bodyWeightGm,
      remark: remark,
      feedSource: feedSource,
    ));
    await selectFlock(flock);
  }

  Future<void> addMortality({
    required DateTime date,
    required int mortality,
    int culls = 0,
    String? remark,
  }) async {
    if (selectedFlock == null) return;
    final day = DateTime(date.year, date.month, date.day);
    final existing = recordOn(day);
    await saveDailyRecord(
      date: day,
      feedKg: existing?.feedKg ?? 0,
      eggs: existing?.eggsCollected ?? 0,
      mortality: (existing?.mortality ?? 0) + mortality,
      culls: (existing?.culls ?? 0) + culls,
      bodyWeightGm: existing?.bodyWeightGm,
      remark: remark ?? existing?.remark,
      existing: existing,
      feedSource: existing?.feedSource,
    );
  }

  Future<void> addEggs({
    required DateTime date,
    required int eggs,
    String? remark,
  }) async {
    if (selectedFlock == null) return;
    final day = DateTime(date.year, date.month, date.day);
    final existing = recordOn(day);
    await saveDailyRecord(
      date: day,
      feedKg: existing?.feedKg ?? 0,
      eggs: (existing?.eggsCollected ?? 0) + eggs,
      mortality: existing?.mortality ?? 0,
      culls: existing?.culls ?? 0,
      bodyWeightGm: existing?.bodyWeightGm,
      remark: remark ?? existing?.remark,
      existing: existing,
      feedSource: existing?.feedSource,
    );
  }

  DailyRecord? recordOn(DateTime date) {
    for (final r in dailyRecords) {
      if (r.date.year == date.year && r.date.month == date.month && r.date.day == date.day) {
        return r;
      }
    }
    return null;
  }

  /// Numbers the "Today's entry" screen needs before the farmer types anything.
  Future<TodayEntryContext?> loadTodayContext(DateTime date) async {
    final flock = selectedFlock;
    if (flock == null) return null;
    final day = DateTime(date.year, date.month, date.day);
    final existing = recordOn(day);
    final before = await _repo.stockBalance(flock.farmId, excludeRefId: existing?.id);

    // Average daily feed of the farm's other flocks over the last 7 days (for "days left").
    final from = day.subtract(const Duration(days: 7));
    final entries = await _repo.getStockEntries(flock.farmId);
    final othersKg = entries
        .where((e) =>
            e.item == StockItem.feed &&
            e.type == StockMoveType.consumption &&
            e.flockId != flock.id &&
            !e.date.isBefore(from) &&
            e.date.isBefore(day))
        .fold<double>(0, (s, e) => s - e.quantity);

    return TodayEntryContext(
      date: day,
      existing: existing,
      feedStockBeforeKg: before.feedKg,
      eggStockBefore: before.eggs,
      otherFlocksDailyFeedKg: othersKg / 7,
    );
  }

  DailyEntryResult previewTodayEntry(TodayEntryContext ctx, DailyEntryInput input) {
    return DailyEntryCalculator.calculate(
      flock: selectedFlock!,
      records: dailyRecords,
      input: input,
      feedStockBeforeKg: ctx.feedStockBeforeKg,
      eggStockBefore: ctx.eggStockBefore,
      otherFlocksDailyFeedKg: ctx.otherFlocksDailyFeedKg,
    );
  }

  /// Saves the day from the two-number screen. Returns the calculated result.
  Future<DailyEntryResult?> saveTodayEntry(TodayEntryContext ctx, DailyEntryInput input,
      {String? remark}) async {
    if (selectedFlock == null) return null;
    final result = previewTodayEntry(ctx, input);
    if (!result.canSave) return result;
    final existing = ctx.existing;
    await saveDailyRecord(
      date: ctx.date,
      feedKg: result.feedKg,
      eggs: input.eggs,
      mortality: input.mortality,
      culls: input.culls,
      bodyWeightGm: existing?.bodyWeightGm,
      remark: remark ?? existing?.remark,
      existing: existing,
      feedSource: result.feedSourceName,
    );
    return result;
  }

  // Stock ---------------------------------------------------------------------

  Future<void> addFeedPurchase({
    required double kg,
    double? pricePerKg,
    DateTime? date,
    String? note,
  }) async {
    final farmId = _stockFarmId;
    if (farmId == null || kg <= 0) return;
    await _repo.addStockEntry(
      farmId: farmId,
      item: StockItem.feed,
      type: StockMoveType.purchase,
      quantity: kg,
      date: date,
      unitPrice: pricePerKg,
      note: note,
    );
    await _refreshStock();
    notifyListeners();
  }

  Future<void> sellEggs({
    required int eggs,
    double? pricePerEgg,
    DateTime? date,
    String? note,
  }) async {
    final farmId = _stockFarmId;
    if (farmId == null || eggs <= 0) return;
    await _repo.addStockEntry(
      farmId: farmId,
      item: StockItem.egg,
      type: StockMoveType.sale,
      quantity: eggs.toDouble(),
      date: date,
      unitPrice: pricePerEgg,
      note: note,
    );
    await _refreshStock();
    notifyListeners();
  }

  /// Only manual purchases/sales can be deleted; daily movements follow their log.
  Future<void> deleteStockEntry(StockEntry entry) async {
    if (entry.refId != null) return;
    await _repo.deleteStockEntry(entry.id);
    await _refreshStock();
    notifyListeners();
  }

  // Backup / old data ------------------------------------------------------------

  Future<String> exportBackupJson() => _repo.exportAllJson();

  /// Uploads data saved on the phone by older app versions (or a backup file) to the server.
  /// Farms and flocks are created again with new server ids, so running it twice on the same
  /// file creates them twice: the Settings screen marks the old phone file as uploaded.
  Future<LegacyImportResult> importLegacyJson(String raw,
      {void Function(String step)? onProgress}) async {
    final db = AppDatabase.fromJson(Map<String, dynamic>.from(_decode(raw)));
    final farmIds = <String, String>{};
    final flockIds = <String, String>{};
    var nFarms = 0, nFlocks = 0, nRecords = 0, nStock = 0;

    for (final farm in db.farms) {
      onProgress?.call(farm.name);
      final saved = await _repo.createFarm(farm);
      farmIds[farm.id] = saved.id;
      nFarms++;
    }
    for (final flock in db.flocks) {
      final farmId = farmIds[flock.farmId];
      if (farmId == null) continue;
      final saved = await _repo.createFlock(flock.copyWith(farmId: farmId));
      flockIds[flock.id] = saved.id;
      nFlocks++;
    }
    final records = [...db.dailyRecords]..sort((a, b) => a.date.compareTo(b.date));
    for (final r in records) {
      final flockId = flockIds[r.flockId];
      if (flockId == null) continue;
      await _repo.saveDailyRecord(r.copyWith(id: '', logId: '', flockId: flockId));
      nRecords++;
    }
    for (final e in db.stockEntries.where((e) => e.refId == null)) {
      final farmId = farmIds[e.farmId];
      if (farmId == null || e.type == StockMoveType.consumption || e.type == StockMoveType.production) continue;
      await _repo.addStockEntry(
        farmId: farmId,
        item: e.item,
        type: e.type,
        quantity: e.type == StockMoveType.adjustment ? e.quantity : e.quantity.abs(),
        date: e.date,
        unitPrice: e.unitPrice,
        note: e.note,
      );
      nStock++;
    }
    await refreshFarms();
    return LegacyImportResult(farms: nFarms, flocks: nFlocks, records: nRecords, stockEntries: nStock);
  }

  static dynamic _decode(String raw) => jsonDecode(raw);
}

class LegacyImportResult {
  final int farms, flocks, records, stockEntries;
  const LegacyImportResult({
    required this.farms,
    required this.flocks,
    required this.records,
    required this.stockEntries,
  });
}

/// Snapshot taken when the "Today's entry" screen opens.
class TodayEntryContext {
  final DateTime date;
  final DailyRecord? existing;
  final double feedStockBeforeKg;
  final int eggStockBefore;
  final double otherFlocksDailyFeedKg;

  const TodayEntryContext({
    required this.date,
    required this.existing,
    required this.feedStockBeforeKg,
    required this.eggStockBefore,
    required this.otherFlocksDailyFeedKg,
  });

  /// Feed to show in the optional feed box: only when the farmer typed it before.
  /// Older records (no source saved) with feed count as typed.
  double? get enteredFeedKg {
    final e = existing;
    if (e == null) return null;
    final typed = e.feedSource == 'entered' || (e.feedSource == null && e.feedKg > 0);
    return typed ? e.feedKg : null;
  }
}
