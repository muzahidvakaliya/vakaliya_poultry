import '../../data/models/daily_record.dart';
import '../../data/models/flock.dart';
import '../../data/reference/bv300_standards.dart';

/// How the day's feed figure was decided.
enum FeedSource { entered, standard, previous, none }

/// A message for the farmer. [key] is an i18n key; [params] fill its {placeholders}.
class EntryIssue {
  final String key;
  final Map<String, String> params;
  const EntryIssue(this.key, [this.params = const {}]);

  @override
  String toString() => '$key $params';
}

/// What the farmer typed on the "Today's entry" screen.
class DailyEntryInput {
  final DateTime date;
  final int mortality;
  final int eggs;
  final int culls;

  /// Null = let the app work it out.
  final double? feedKg;

  const DailyEntryInput({
    required this.date,
    required this.mortality,
    required this.eggs,
    this.culls = 0,
    this.feedKg,
  });
}

/// Everything the app works out from the two numbers the farmer types.
class DailyEntryResult {
  final int ageDays;
  final int ageWeeks;
  final int openingBirds;
  final int closingBirds;
  final double mortalityPct;
  final double productionPct;
  final double standardProductionPct;
  final double feedKg;
  final FeedSource feedSource;
  final double feedPerBirdGm;
  final double standardFeedPerBirdGm;
  final double feedStockBeforeKg;
  final double feedStockAfterKg;

  /// Null when nothing is being eaten (cannot divide by zero).
  final double? feedDaysLeft;
  final int eggStockBefore;
  final int eggStockAfter;
  final List<EntryIssue> warnings;
  final List<EntryIssue> errors;

  const DailyEntryResult({
    required this.ageDays,
    required this.ageWeeks,
    required this.openingBirds,
    required this.closingBirds,
    required this.mortalityPct,
    required this.productionPct,
    required this.standardProductionPct,
    required this.feedKg,
    required this.feedSource,
    required this.feedPerBirdGm,
    required this.standardFeedPerBirdGm,
    required this.feedStockBeforeKg,
    required this.feedStockAfterKg,
    required this.feedDaysLeft,
    required this.eggStockBefore,
    required this.eggStockAfter,
    required this.warnings,
    required this.errors,
  });

  bool get canSave => errors.isEmpty;

  String get feedSourceName => feedSource.name;
}

class DailyEntryCalculator {
  /// Daily mortality above this share of the flock is flagged (0.1%; 0.5% for chicks under 2 weeks).
  static const double highMortalityPct = 0.1;
  static const double highMortalityChickPct = 0.5;

  /// Production more than this many points below the BV 300 standard is flagged.
  static const double productionGapPoints = 5;

  /// Warn when feed stock will run out within this many days.
  static const double lowFeedDays = 3;

  static bool _sameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  static DateTime _day(DateTime d) => DateTime(d.year, d.month, d.day);

  static bool usesBv300Standard(Flock flock) =>
      flock.breed.toUpperCase().replaceAll(' ', '').contains('BV300');

  /// Live birds at the start of [date]: birds received minus every death/cull on earlier days.
  static int openingBirds(Flock flock, List<DailyRecord> records, DateTime date) {
    final day = _day(date);
    final depleted = records
        .where((r) => _day(r.date).isBefore(day))
        .fold<int>(0, (s, r) => s + r.depletion);
    final birds = flock.chicksReceived - depleted;
    return birds < 0 ? 0 : birds;
  }

  /// Grams of feed per bird on the most recent earlier day that has feed recorded.
  static double? previousFeedPerBirdGm(
      Flock flock, List<DailyRecord> records, DateTime date) {
    final day = _day(date);
    final earlier = records.where((r) => _day(r.date).isBefore(day)).toList()
      ..sort((a, b) => a.date.compareTo(b.date));
    var birds = flock.chicksReceived;
    double? last;
    for (final r in earlier) {
      birds -= r.depletion;
      if (birds > 0 && r.feedKg > 0) last = r.feedKg * 1000 / birds;
    }
    return last;
  }

  /// [records] are this flock's records. Stock figures must leave out this day's own
  /// movements (pass the balance computed with the day's record excluded).
  /// [otherFlocksDailyFeedKg] is the average daily feed of the farm's other flocks, used for "days left".
  static DailyEntryResult calculate({
    required Flock flock,
    required List<DailyRecord> records,
    required DailyEntryInput input,
    required double feedStockBeforeKg,
    required int eggStockBefore,
    double otherFlocksDailyFeedKg = 0,
  }) {
    final errors = <EntryIssue>[];
    final warnings = <EntryIssue>[];

    var ageDays = flock.ageInDays(input.date);
    if (ageDays < 1) ageDays = 1;
    final ageWeeks = ((ageDays - 1) / 7).floor() + 1;

    if (input.mortality < 0 || input.eggs < 0 || input.culls < 0 || (input.feedKg ?? 0) < 0) {
      errors.add(const EntryIssue('err_negative'));
    }

    final others = records.where((r) => !_sameDay(r.date, input.date)).toList();
    final opening = openingBirds(flock, others, input.date);
    final depletion = input.mortality + input.culls;
    if (depletion > opening) {
      errors.add(EntryIssue('err_depletion_exceeds_birds', {'birds': '$opening'}));
    }
    final int closing = depletion > opening ? 0 : opening - depletion;
    if (input.eggs > closing && closing > 0) {
      errors.add(EntryIssue('err_eggs_exceed_birds', {'birds': '$closing'}));
    }

    // Feed: typed value > BV 300 standard > same grams/bird as last time > nothing.
    final stdFeedGm = Bv300Standards.requiredFeedGmPerBird(ageDays);
    double feedKg;
    FeedSource source;
    if (input.feedKg != null) {
      feedKg = input.feedKg!;
      source = FeedSource.entered;
    } else if (usesBv300Standard(flock)) {
      feedKg = stdFeedGm * closing / 1000;
      source = FeedSource.standard;
    } else {
      final prev = previousFeedPerBirdGm(flock, others, input.date);
      if (prev != null) {
        feedKg = prev * closing / 1000;
        source = FeedSource.previous;
      } else {
        feedKg = 0;
        source = FeedSource.none;
        warnings.add(const EntryIssue('warn_enter_feed'));
      }
    }
    feedKg = double.parse(feedKg.toStringAsFixed(2));

    final mortalityPct = opening > 0 ? input.mortality / opening * 100 : 0.0;
    final limit = ageDays <= 14 ? highMortalityChickPct : highMortalityPct;
    if (mortalityPct > limit) {
      warnings.add(EntryIssue('warn_high_mortality', {'pct': mortalityPct.toStringAsFixed(2)}));
    }

    final productionPct = closing > 0 ? input.eggs / closing * 100 : 0.0;
    final stdProduction = Bv300Standards.requiredProductionPct(ageDays);
    if (stdProduction > 0 && usesBv300Standard(flock) &&
        productionPct < stdProduction - productionGapPoints) {
      warnings.add(EntryIssue('warn_low_production', {
        'actual': productionPct.toStringAsFixed(1),
        'std': stdProduction.toStringAsFixed(1),
      }));
    }

    final feedAfter = feedStockBeforeKg - feedKg;
    final dailyUse = feedKg + otherFlocksDailyFeedKg;
    final daysLeft = dailyUse > 0 ? (feedAfter > 0 ? feedAfter / dailyUse : 0.0) : null;
    if (feedAfter < 0) {
      warnings.add(EntryIssue('warn_feed_negative', {'kg': (-feedAfter).toStringAsFixed(1)}));
    } else if (daysLeft != null && daysLeft < lowFeedDays) {
      warnings.add(EntryIssue('warn_feed_low', {'days': daysLeft.toStringAsFixed(1)}));
    }

    return DailyEntryResult(
      ageDays: ageDays,
      ageWeeks: ageWeeks,
      openingBirds: opening,
      closingBirds: closing,
      mortalityPct: mortalityPct,
      productionPct: productionPct,
      standardProductionPct: stdProduction,
      feedKg: feedKg,
      feedSource: source,
      feedPerBirdGm: closing > 0 ? feedKg * 1000 / closing : 0,
      standardFeedPerBirdGm: stdFeedGm,
      feedStockBeforeKg: feedStockBeforeKg,
      feedStockAfterKg: feedAfter,
      feedDaysLeft: daysLeft,
      eggStockBefore: eggStockBefore,
      eggStockAfter: eggStockBefore + input.eggs,
      warnings: warnings,
      errors: errors,
    );
  }
}
