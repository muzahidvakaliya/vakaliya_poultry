import 'package:flutter_test/flutter_test.dart';
import 'package:vakaliya_poultry/data/reference/bv300_standards.dart';
import 'package:vakaliya_poultry/domain/services/flock_calculator.dart';
import 'package:vakaliya_poultry/data/models/flock.dart';
import 'package:vakaliya_poultry/data/models/daily_record.dart';

void main() {
  test('required feed for week 1', () {
    expect(Bv300Standards.requiredFeedGmPerBird(1), 11);
  });

  test('production pct before lay is 0', () {
    expect(Bv300Standards.requiredProductionPct(50), 0);
  });

  test('birds in hand after mortality', () {
    final flock = Flock(
      id: '1',
      farmId: 'f',
      flockNo: 'A1',
      shedNo: '1',
      hatchDate: DateTime(2026, 1, 1),
      chicksReceived: 1000,
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );
    final records = [
      DailyRecord(
        id: 'd1',
        flockId: '1',
        date: DateTime(2026, 1, 2),
        ageInDays: 2,
        mortality: 5,
      ),
    ];
    expect(FlockCalculator.currentBirds(flock, records), 995);
  });
}
