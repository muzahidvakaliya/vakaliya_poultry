import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:vakaliya_poultry/core/api/api_client.dart';
import 'package:vakaliya_poultry/data/models/daily_record.dart';
import 'package:vakaliya_poultry/data/models/farm.dart';
import 'package:vakaliya_poultry/data/models/flock.dart';
import 'package:vakaliya_poultry/data/models/stock_entry.dart';
import 'package:vakaliya_poultry/data/repositories/poultry_repository.dart';

/// Checks that the app's JSON and the real Spring Boot API agree.
/// Start the backend, then run:  API_TEST_URL=http://localhost:8080/api flutter test test/api_contract_test.dart
/// It signs up a new throw-away farmer account and deletes its farm at the end.
void main() {
  final url = Platform.environment['API_TEST_URL'];

  test('app <-> server contract', () async {
    final api = ApiClient(baseUrl: url!);
    final phone = '9${Random().nextInt(899999999) + 100000000}';
    final reg = await api.post('/users/register',
        {'firstName': 'Contract', 'phoneNumber': phone, 'password': 'farm12345'}) as Map<String, dynamic>;
    api.token = reg['token'] as String;
    final repo = PoultryRepository(api);
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    final farm = await repo.createFarm(Farm(id: '', name: 'Contract Farm', ownerName: 'C', createdAt: now, updatedAt: now));
    expect(farm.id, startsWith('FRM-'));
    expect((await repo.getFarms()).single.name, 'Contract Farm');

    // Farm and profile photos: upload, view, other accounts cannot see them.
    final png = base64Decode('iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNkYPhfDwAChwGA60e6kgAAAABJRU5ErkJggg==');
    final withPhoto = await repo.uploadFarmPhoto(farm.id, png, 'farm.png');
    expect(withPhoto.photoId, hasLength(24));
    expect(await api.getBytes('/images/${withPhoto.photoId}'), png);
    expect((await repo.getFarms()).single.photoId, withPhoto.photoId);
    final me = await api.upload('/users/${reg['user']['userId']}/photo', png, 'me.png') as Map<String, dynamic>;
    expect(me['photoId'], hasLength(24));
    final other = ApiClient(baseUrl: url);
    other.token = (await other.post('/users/register', {'firstName': 'Other',
        'phoneNumber': '8${Random().nextInt(899999999) + 100000000}', 'password': 'farm12345'}) as Map<String, dynamic>)['token'] as String;
    expect(await other.getBytes('/images/${withPhoto.photoId}'), isNull);
    await expectLater(api.upload('/farms/${farm.id}/photo', utf8.encode('not an image'), 'x.png'),
        throwsA(isA<ApiException>().having((e) => e.status, 'status', 415)));
    expect((await repo.deleteFarmPhoto(farm.id)).photoId, isNull);

    final hatch = today.subtract(const Duration(days: 160));
    final flock = await repo.createFlock(Flock(
      id: '',
      farmId: farm.id,
      flockNo: 'C1',
      shedNo: '3',
      hatchDate: hatch,
      purchaseDate: hatch.add(const Duration(days: 20)),
      ageAtPurchaseDays: 21,
      chicksReceived: 1000,
      disinfectionChecklist: const [true, false, true],
      createdAt: now,
      updatedAt: now,
    ));
    expect(flock.id, startsWith('FLK-'));
    expect(flock.farmId, farm.id);
    expect(flock.flockNo, 'C1');
    expect(flock.shedNo, '3');
    expect(flock.ageAtPurchaseDays, 21);
    expect(flock.hatchDate, hatch);
    expect(flock.disinfectionChecklist, [true, false, true]);
    expect(flock.ageInDays(today), 161);

    await repo.addStockEntry(farmId: farm.id, item: StockItem.feed, type: StockMoveType.purchase, quantity: 500);
    final rec = DailyRecord(id: '', flockId: flock.id, date: today, mortality: 4, culls: 1,
        eggsCollected: 900, feedKg: 104.5, remark: 'contract', feedSource: 'standard');
    final saved = await repo.saveDailyRecord(rec);
    final again = await repo.saveDailyRecord(rec.copyWith(eggsCollected: 950));
    expect(again.id, saved.id);
    final records = await repo.getDailyRecords(flock.id);
    expect(records, hasLength(1));
    final r = records.single;
    expect(r.date, today);
    expect(r.mortality, 4);
    expect(r.culls, 1);
    expect(r.eggsCollected, 950);
    expect(r.feedKg, 104.5);
    expect(r.remark, 'contract');
    expect(r.feedSource, 'standard');
    expect(r.ageInDays, 161);
    expect(r.bodyWeightGm, isNull);
    expect((await repo.getFlock(flock.id)).currentBirds, 995);

    var bal = await repo.stockBalance(farm.id);
    expect(bal.feedKg, closeTo(395.5, 1e-9));
    expect(bal.eggs, 950);
    bal = await repo.stockBalance(farm.id, excludeRefId: r.id);
    expect(bal.feedKg, 500);
    expect(bal.eggs, 0);

    await repo.addStockEntry(farmId: farm.id, item: StockItem.egg, type: StockMoveType.sale, quantity: 300, unitPrice: 5.8);
    final entries = await repo.getStockEntries(farm.id);
    expect(entries.map((e) => e.type).toSet(),
        {StockMoveType.purchase, StockMoveType.consumption, StockMoveType.production, StockMoveType.sale});
    final sale = entries.firstWhere((e) => e.type == StockMoveType.sale);
    expect(sale.quantity, -300);
    expect(sale.item, StockItem.egg);
    expect(entries.firstWhere((e) => e.type == StockMoveType.consumption).refId, r.id);
    expect((await repo.stockBalance(farm.id)).eggs, 650);

    final dash = await repo.getDashboard();
    expect(dash['totalFarms'], 1);
    expect(dash['totalBirds'], 995);

    final export = await repo.exportAllJson();
    expect(export, contains('Contract Farm'));

    // Errors come back with the server's message.
    await expectLater(
      repo.saveDailyRecord(rec.copyWith(date: today.add(const Duration(days: 1)), mortality: 5000)),
      throwsA(isA<ApiException>().having((e) => e.message, 'message', contains('live birds'))),
    );

    await repo.deleteFarm(farm.id);
    expect(await repo.getFarms(), isEmpty);
  }, skip: url == null ? 'Set API_TEST_URL to run against a real backend' : false);
}
