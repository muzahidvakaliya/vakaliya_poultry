import 'dart:io';

import 'package:csv/csv.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../../data/models/daily_record.dart';
import '../../data/models/farm.dart';
import '../../data/models/flock.dart';
import 'flock_calculator.dart';

class ExportService {
  static Future<void> exportFlockCsv({
    required Farm farm,
    required Flock flock,
    required List<DailyRecord> records,
  }) async {
    final metrics = FlockCalculator.computeDays(flock, records);
    final rows = <List<dynamic>>[
      [
        'Date',
        'AgeDays',
        'FeedKg',
        'GmsFeedPerBird',
        'Eggs',
        'ProductionPct',
        'Mortality',
        'Culls',
        'DepletionPct',
        'BirdsInHand',
        'RequiredFeedGm',
        'RequiredProdPct',
        'Remark',
      ],
      ...metrics.map((m) => [
            m.record.date.toIso8601String().substring(0, 10),
            m.record.ageInDays,
            m.record.feedKg.toStringAsFixed(2),
            m.gmsFeedPerBird.toStringAsFixed(1),
            m.record.eggsCollected,
            m.productionPct.toStringAsFixed(1),
            m.record.mortality,
            m.record.culls,
            m.depletionPct.toStringAsFixed(2),
            m.birdsInHand,
            m.requiredFeedGmPerBird.toStringAsFixed(1),
            m.requiredProductionPct.toStringAsFixed(1),
            m.record.remark ?? '',
          ]),
    ];

    final csv = const ListToCsvConverter().convert(rows);
    final dir = await getTemporaryDirectory();
    final file = File(
        '${dir.path}/${farm.name}_${flock.flockNo}_records.csv'
            .replaceAll(' ', '_'));
    await file.writeAsString(csv);
    await Share.shareXFiles(
      [XFile(file.path)],
      text: 'BV 300 flock export — ${farm.name} / ${flock.flockNo}',
    );
  }

  static Future<void> exportJsonBackup(String json) async {
    final dir = await getTemporaryDirectory();
    final file = File('${dir.path}/vakaliya_poultry_backup.json');
    await file.writeAsString(json);
    await Share.shareXFiles(
      [XFile(file.path)],
      text: 'Vakaliya Poultry full backup',
    );
  }
}
