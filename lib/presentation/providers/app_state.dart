import 'package:flutter/foundation.dart';
import 'package:uuid/uuid.dart';

import '../../data/models/daily_record.dart';
import '../../data/models/farm.dart';
import '../../data/models/flock.dart';
import '../../data/repositories/poultry_repository.dart';
import '../../domain/services/flock_calculator.dart';

export '../../data/repositories/poultry_repository.dart' show DataBackend;

class AppState extends ChangeNotifier {
  AppState(this._repo);

  final PoultryRepository _repo;
  final _uuid = const Uuid();

  bool loading = true;
  String? error;
  List<Farm> farms = [];
  List<Flock> flocks = [];
  Farm? selectedFarm;
  Flock? selectedFlock;
  List<DailyRecord> dailyRecords = [];
  FlockSummary? flockSummary;

  PoultryRepository get repo => _repo;

  Future<void> init() async {
    loading = true;
    error = null;
    notifyListeners();
    try {
      await _repo.loadAll();
      farms = await _repo.getFarms();
    } catch (e) {
      error = e.toString();
    } finally {
      loading = false;
      notifyListeners();
    }
  }

  Future<void> refreshFarms() async {
    farms = await _repo.getFarms();
    notifyListeners();
  }

  Future<void> selectFarm(Farm farm) async {
    selectedFarm = farm;
    flocks = await _repo.getFlocks(farmId: farm.id);
    selectedFlock = null;
    dailyRecords = [];
    flockSummary = null;
    notifyListeners();
  }

  Future<void> selectFlock(Flock flock) async {
    selectedFlock = flock;
    dailyRecords = await _repo.getDailyRecords(flock.id);
    flockSummary = FlockCalculator.summarize(flock, dailyRecords);
    notifyListeners();
  }

  Future<Farm> addFarm({
    required String name,
    String? location,
    String? ownerName,
    String? phone,
  }) async {
    final now = DateTime.now();
    final farm = Farm(
      id: _uuid.v4(),
      name: name.trim(),
      location: location?.trim(),
      ownerName: ownerName?.trim(),
      phone: phone?.trim(),
      createdAt: now,
      updatedAt: now,
    );
    await _repo.upsertFarm(farm);
    await refreshFarms();
    return farm;
  }

  Future<void> updateFarm(Farm farm) async {
    await _repo.upsertFarm(farm.copyWith(updatedAt: DateTime.now()));
    await refreshFarms();
    if (selectedFarm?.id == farm.id) {
      selectedFarm = await _repo.getFarm(farm.id);
    }
    notifyListeners();
  }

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
    final arrival = purchaseDate ?? hatchDate;
    final ageDays = ageAtPurchaseDays < 1 ? 1 : ageAtPurchaseDays;
    final currentAge = DateTime.now()
            .difference(
                DateTime(hatchDate.year, hatchDate.month, hatchDate.day))
            .inDays +
        1;
    final flock = Flock(
      id: _uuid.v4(),
      farmId: farmId,
      flockNo: flockNo.trim(),
      shedNo: shedNo.trim(),
      hatchDate: hatchDate,
      purchaseDate: arrival,
      ageAtPurchaseDays: ageDays,
      chicksReceived: chicksReceived,
      averageChickWeightGm: avgWeight,
      phase: Flock.phaseForAgeDays(currentAge < 1 ? 1 : currentAge),
      disinfectionChecklist: disinfectionChecklist ?? List.filled(15, false),
      createdAt: now,
      updatedAt: now,
    );
    await _repo.upsertFlock(flock);
    if (selectedFarm?.id == farmId) {
      flocks = await _repo.getFlocks(farmId: farmId);
    }
    notifyListeners();
    return flock;
  }

  Future<void> updateFlock(Flock flock) async {
    await _repo.upsertFlock(flock.copyWith(updatedAt: DateTime.now()));
    if (selectedFarm != null) {
      flocks = await _repo.getFlocks(farmId: selectedFarm!.id);
    }
    if (selectedFlock?.id == flock.id) {
      await selectFlock(flock);
    }
    notifyListeners();
  }

  Future<void> deleteFlock(String id) async {
    await _repo.deleteFlock(id);
    if (selectedFlock?.id == id) {
      selectedFlock = null;
      dailyRecords = [];
      flockSummary = null;
    }
    if (selectedFarm != null) {
      flocks = await _repo.getFlocks(farmId: selectedFarm!.id);
    }
    notifyListeners();
  }

  Future<void> saveDailyRecord({
    required DateTime date,
    double feedKg = 0,
    int eggs = 0,
    int mortality = 0,
    int culls = 0,
    double? bodyWeightGm,
    String? remark,
    DailyRecord? existing,
  }) async {
    final flock = selectedFlock;
    if (flock == null) return;
    final age = flock.ageInDays(date);
    final record = DailyRecord(
      id: existing?.id ?? _uuid.v4(),
      flockId: flock.id,
      date: DateTime(date.year, date.month, date.day),
      ageInDays: age < 1 ? 1 : age,
      feedKg: feedKg,
      eggsCollected: eggs,
      mortality: mortality,
      culls: culls,
      bodyWeightGm: bodyWeightGm,
      remark: remark,
    );
    await _repo.upsertDailyRecord(record);
    await selectFlock(flock);
  }

  Future<void> addMortality({
    required DateTime date,
    required int mortality,
    int culls = 0,
    String? remark,
  }) async {
    final flock = selectedFlock;
    if (flock == null) return;
    final day = DateTime(date.year, date.month, date.day);
    DailyRecord? existing;
    for (final r in dailyRecords) {
      if (r.date.year == day.year &&
          r.date.month == day.month &&
          r.date.day == day.day) {
        existing = r;
        break;
      }
    }
    await saveDailyRecord(
      date: day,
      feedKg: existing?.feedKg ?? 0,
      eggs: existing?.eggsCollected ?? 0,
      mortality: (existing?.mortality ?? 0) + mortality,
      culls: (existing?.culls ?? 0) + culls,
      bodyWeightGm: existing?.bodyWeightGm,
      remark: remark ?? existing?.remark,
      existing: existing,
    );
  }

  Future<void> addEggs({
    required DateTime date,
    required int eggs,
    String? remark,
  }) async {
    final flock = selectedFlock;
    if (flock == null) return;
    final day = DateTime(date.year, date.month, date.day);
    DailyRecord? existing;
    for (final r in dailyRecords) {
      if (r.date.year == day.year &&
          r.date.month == day.month &&
          r.date.day == day.day) {
        existing = r;
        break;
      }
    }
    await saveDailyRecord(
      date: day,
      feedKg: existing?.feedKg ?? 0,
      eggs: (existing?.eggsCollected ?? 0) + eggs,
      mortality: existing?.mortality ?? 0,
      culls: existing?.culls ?? 0,
      bodyWeightGm: existing?.bodyWeightGm,
      remark: remark ?? existing?.remark,
      existing: existing,
    );
  }

  Future<String> exportBackupJson() => _repo.exportLocalJson();

  Future<void> importBackupJson(String json) async {
    await _repo.importLocalJson(json);
    selectedFarm = null;
    selectedFlock = null;
    dailyRecords = [];
    flockSummary = null;
    await refreshFarms();
  }

  void setBackend(DataBackend backend) {
    _repo.setBackend(backend);
    notifyListeners();
  }
}
