import 'package:flutter_test/flutter_test.dart';
import 'package:vakaliya_poultry/data/models/app_database.dart';
import 'package:vakaliya_poultry/data/models/daily_record.dart';
import 'package:vakaliya_poultry/data/models/flock.dart';
import 'package:vakaliya_poultry/data/models/stock_entry.dart';
import 'package:vakaliya_poultry/domain/services/daily_entry_calculator.dart';

Flock _flock({String breed = 'BV 300', int chicks = 1000}) => Flock(
      id: 'fl1',
      farmId: 'farm1',
      flockNo: 'A1',
      breed: breed,
      hatchDate: DateTime(2026, 1, 1),
      chicksReceived: chicks,
      createdAt: DateTime(2026, 1, 1),
      updatedAt: DateTime(2026, 1, 1),
    );

DailyRecord _rec(String id, DateTime date,
        {int mortality = 0, int culls = 0, double feedKg = 0, int eggs = 0}) =>
    DailyRecord(
      id: id,
      flockId: 'fl1',
      date: date,
      mortality: mortality,
      culls: culls,
      feedKg: feedKg,
      eggsCollected: eggs,
    );

void main() {
  // 1 Jun 2026 is day 152 / week 22 for a flock hatched 1 Jan 2026.
  // BV 300 week 22 standard: 105 g feed per bird per day, 90% production.
  final day = DateTime(2026, 6, 1);

  test('two numbers in, everything else worked out', () {
    final r = DailyEntryCalculator.calculate(
      flock: _flock(),
      records: [
        _rec('a', DateTime(2026, 5, 30), mortality: 3),
        _rec('b', DateTime(2026, 5, 31), mortality: 2, culls: 1),
      ],
      input: DailyEntryInput(date: day, mortality: 4, eggs: 900),
      feedStockBeforeKg: 500,
      eggStockBefore: 100,
    );

    expect(r.ageDays, 152);
    expect(r.ageWeeks, 22);
    expect(r.openingBirds, 994); // 1000 - 3 - 2 - 1
    expect(r.closingBirds, 990); // minus today's 4
    expect(r.productionPct, closeTo(90.91, 0.01));
    expect(r.standardProductionPct, 90);
    expect(r.feedSource, FeedSource.standard);
    expect(r.feedKg, closeTo(103.95, 0.001)); // 105 g x 990 birds
    expect(r.feedStockAfterKg, closeTo(396.05, 0.001));
    expect(r.feedDaysLeft, closeTo(3.81, 0.01));
    expect(r.eggStockAfter, 1000);
    expect(r.canSave, isTrue);
    // 4 / 994 = 0.40% of the flock in one day is flagged.
    expect(r.warnings.map((w) => w.key), contains('warn_high_mortality'));
    expect(r.warnings.map((w) => w.key), isNot(contains('warn_low_production')));
  });

  test('editing today ignores the old numbers saved for today', () {
    final r = DailyEntryCalculator.calculate(
      flock: _flock(),
      records: [_rec('today', day, mortality: 50, eggs: 10)],
      input: DailyEntryInput(date: day, mortality: 1, eggs: 950),
      feedStockBeforeKg: 1000,
      eggStockBefore: 0,
    );
    expect(r.openingBirds, 1000);
    expect(r.closingBirds, 999);
    expect(r.eggStockAfter, 950);
  });

  test('typed feed always wins over the automatic figure', () {
    final r = DailyEntryCalculator.calculate(
      flock: _flock(),
      records: const [],
      input: DailyEntryInput(date: day, mortality: 0, eggs: 0, feedKg: 120),
      feedStockBeforeKg: 1000,
      eggStockBefore: 0,
    );
    expect(r.feedSource, FeedSource.entered);
    expect(r.feedKg, 120);
  });

  test('other breeds repeat the last grams per bird, or ask for feed once', () {
    final flock = _flock(breed: 'Lohmann Brown');
    final withHistory = DailyEntryCalculator.calculate(
      flock: flock,
      records: [_rec('a', DateTime(2026, 5, 31), feedKg: 110)], // 110 g/bird for 1000 birds
      input: DailyEntryInput(date: day, mortality: 0, eggs: 0),
      feedStockBeforeKg: 1000,
      eggStockBefore: 0,
    );
    expect(withHistory.feedSource, FeedSource.previous);
    expect(withHistory.feedKg, closeTo(110, 0.001));

    final noHistory = DailyEntryCalculator.calculate(
      flock: flock,
      records: const [],
      input: DailyEntryInput(date: day, mortality: 0, eggs: 0),
      feedStockBeforeKg: 1000,
      eggStockBefore: 0,
    );
    expect(noHistory.feedSource, FeedSource.none);
    expect(noHistory.feedKg, 0);
    expect(noHistory.warnings.map((w) => w.key), contains('warn_enter_feed'));
  });

  test('impossible numbers block saving', () {
    final tooManyDead = DailyEntryCalculator.calculate(
      flock: _flock(chicks: 100),
      records: const [],
      input: DailyEntryInput(date: day, mortality: 90, culls: 20, eggs: 0),
      feedStockBeforeKg: 0,
      eggStockBefore: 0,
    );
    expect(tooManyDead.canSave, isFalse);
    expect(tooManyDead.errors.single.key, 'err_depletion_exceeds_birds');

    final tooManyEggs = DailyEntryCalculator.calculate(
      flock: _flock(chicks: 100),
      records: const [],
      input: DailyEntryInput(date: day, mortality: 0, eggs: 150),
      feedStockBeforeKg: 100,
      eggStockBefore: 0,
    );
    expect(tooManyEggs.errors.single.key, 'err_eggs_exceed_birds');

    final negative = DailyEntryCalculator.calculate(
      flock: _flock(),
      records: const [],
      input: DailyEntryInput(date: day, mortality: -1, eggs: 0),
      feedStockBeforeKg: 100,
      eggStockBefore: 0,
    );
    expect(negative.errors.map((e) => e.key), contains('err_negative'));
  });

  test('low production and empty feed store are flagged', () {
    final r = DailyEntryCalculator.calculate(
      flock: _flock(),
      records: const [],
      input: DailyEntryInput(date: day, mortality: 0, eggs: 700), // 70% vs 90% standard
      feedStockBeforeKg: 50,
      eggStockBefore: 0,
    );
    final keys = r.warnings.map((w) => w.key);
    expect(keys, contains('warn_low_production'));
    expect(keys, contains('warn_feed_negative'));
    expect(r.feedStockAfterKg, lessThan(0));
    expect(r.canSave, isTrue); // warnings never block saving
  });

  test('old backups without a stock ledger still load', () {
    final db = AppDatabase.fromJson({
      'version': '1.0.0',
      'farms': [],
      'flocks': [],
      'dailyRecords': [],
    });
    expect(db.stockEntries, isEmpty);

    final entry = StockEntry(
      id: 's1',
      farmId: 'farm1',
      item: StockItem.feed,
      type: StockMoveType.purchase,
      quantity: 500,
      date: DateTime(2026, 6, 1),
      unitPrice: 32.5,
      createdAt: DateTime(2026, 6, 1),
    );
    final roundTrip = AppDatabase.fromJson(
        db.copyWith(stockEntries: [entry]).toJson());
    expect(roundTrip.stockEntries.single, entry);
  });

  test('feed source is saved with the daily record', () {
    final r = _rec('x', day, feedKg: 10).copyWith(feedSource: 'standard');
    expect(DailyRecord.fromJson(r.toJson()).feedSource, 'standard');
  });
}
