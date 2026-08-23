import '../../data/models/daily_record.dart';
import '../../data/models/flock.dart';
import '../../data/reference/bv300_standards.dart';

class DayMetrics {
  final DailyRecord record;
  final int birdsInHand;
  final double depletionPct;
  final double gmsFeedPerBird;
  final double productionPct;
  final double requiredFeedGmPerBird;
  final double requiredProductionPct;
  final double requiredFeedKgTotal;
  final int requiredEggs;

  const DayMetrics({
    required this.record,
    required this.birdsInHand,
    required this.depletionPct,
    required this.gmsFeedPerBird,
    required this.productionPct,
    required this.requiredFeedGmPerBird,
    required this.requiredProductionPct,
    required this.requiredFeedKgTotal,
    required this.requiredEggs,
  });
}

class FlockSummary {
  final int birdsInHand;
  final int totalMortality;
  final int totalCulls;
  final int totalEggs;
  final double totalFeedKg;
  final double depletionPct;
  final double avgProductionPct;
  final double avgFeedPerBirdGm;
  final VaccineScheduleItem? nextVaccine;
  final int ageDays;
  final int ageWeeks;

  const FlockSummary({
    required this.birdsInHand,
    required this.totalMortality,
    required this.totalCulls,
    required this.totalEggs,
    required this.totalFeedKg,
    required this.depletionPct,
    required this.avgProductionPct,
    required this.avgFeedPerBirdGm,
    required this.nextVaccine,
    required this.ageDays,
    required this.ageWeeks,
  });
}

class FlockCalculator {
  static List<DayMetrics> computeDays(Flock flock, List<DailyRecord> records) {
    final sorted = [...records]..sort((a, b) => a.ageInDays.compareTo(b.ageInDays));
    var birds = flock.chicksReceived;
    final out = <DayMetrics>[];

    for (final r in sorted) {
      birds -= r.depletion;
      if (birds < 0) birds = 0;
      final gms = birds > 0 ? (r.feedKg * 1000) / birds : 0.0;
      final prod = birds > 0 ? (r.eggsCollected / birds) * 100 : 0.0;
      final reqFeedGm = Bv300Standards.requiredFeedGmPerBird(r.ageInDays);
      final reqProd = Bv300Standards.requiredProductionPct(r.ageInDays);
      out.add(DayMetrics(
        record: r,
        birdsInHand: birds,
        depletionPct: flock.chicksReceived > 0
            ? (r.depletion / flock.chicksReceived) * 100
            : 0,
        gmsFeedPerBird: gms,
        productionPct: prod,
        requiredFeedGmPerBird: reqFeedGm,
        requiredProductionPct: reqProd,
        requiredFeedKgTotal: (reqFeedGm * birds) / 1000,
        requiredEggs: ((reqProd / 100) * birds).round(),
      ));
    }
    return out;
  }

  static int currentBirds(Flock flock, List<DailyRecord> records) {
    final depleted =
        records.fold<int>(0, (sum, r) => sum + r.depletion);
    final birds = flock.chicksReceived - depleted;
    return birds < 0 ? 0 : birds;
  }

  static FlockSummary summarize(Flock flock, List<DailyRecord> records) {
    final days = computeDays(flock, records);
    final ageDays = flock.ageInDays();
    final ageWeeks = flock.ageInWeeks();
    final totalMort = records.fold<int>(0, (s, r) => s + r.mortality);
    final totalCulls = records.fold<int>(0, (s, r) => s + r.culls);
    final totalEggs = records.fold<int>(0, (s, r) => s + r.eggsCollected);
    final totalFeed = records.fold<double>(0, (s, r) => s + r.feedKg);
    final birds = currentBirds(flock, records);
    final layingDays = days.where((d) => d.record.ageInDays >= 126).toList();
    final avgProd = layingDays.isEmpty
        ? 0.0
        : layingDays.map((d) => d.productionPct).reduce((a, b) => a + b) /
            layingDays.length;
    final avgFeed = days.isEmpty
        ? 0.0
        : days.map((d) => d.gmsFeedPerBird).reduce((a, b) => a + b) /
            days.length;

    return FlockSummary(
      birdsInHand: birds,
      totalMortality: totalMort,
      totalCulls: totalCulls,
      totalEggs: totalEggs,
      totalFeedKg: totalFeed,
      depletionPct: flock.chicksReceived > 0
          ? ((totalMort + totalCulls) / flock.chicksReceived) * 100
          : 0,
      avgProductionPct: avgProd,
      avgFeedPerBirdGm: avgFeed,
      nextVaccine: nextVaccination(flock, ageDays),
      ageDays: ageDays,
      ageWeeks: ageWeeks,
    );
  }

  static VaccineScheduleItem? nextVaccination(Flock flock, int ageDays) {
    final ageWeeks = ((ageDays - 1) / 7).floor() + 1;
    for (final v in Bv300Standards.vaccines) {
      if (v.recurring && v.week != null) {
        if (ageWeeks < v.week!) {
          return v;
        }
        final every = v.recurEveryWeeksFrom ?? 10;
        final nextWeek = v.week! +
            (((ageWeeks - v.week!) / every).floor() + 1) * every;
        if (nextWeek > ageWeeks) {
          return VaccineScheduleItem(
            ageLabel: 'Week $nextWeek',
            week: nextWeek,
            vaccine: v.vaccine,
            route: v.route,
            recurring: true,
            recurEveryWeeksFrom: every,
          );
        }
      }
      if (v.dayFrom != null && ageDays < v.dayFrom!) {
        return v;
      }
      if (v.week != null &&
          v.dayFrom == null &&
          !v.recurring &&
          ageWeeks < v.week!) {
        return v;
      }
    }
    return null;
  }
}
