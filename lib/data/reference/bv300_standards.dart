/// BV 300 breed standards digitized from Venkateshwara Hatcheries flock record.
library;

class RearingWeekStandard {
  final int week;
  final double livabilityPct;
  final double bodyWeightAvgGm;
  final String bodyWeightRangeGm;
  final double gainGm;
  final double feedPerDayGm;
  final double feedCumulativeGm;
  final String feedType;

  const RearingWeekStandard({
    required this.week,
    required this.livabilityPct,
    required this.bodyWeightAvgGm,
    required this.bodyWeightRangeGm,
    required this.gainGm,
    required this.feedPerDayGm,
    required this.feedCumulativeGm,
    required this.feedType,
  });
}

class ProductionWeekStandard {
  final int week;
  final double cummDeplPct;
  final double hdpPct;
  final double hhpWk;
  final double cumHhp;
  final double feedPerDayGm;
  final double currentFeedPerEggGm;
  final double cumFeedPerEggGm;
  final double eggWeightGm;
  final double bodyWeightGm;

  const ProductionWeekStandard({
    required this.week,
    required this.cummDeplPct,
    required this.hdpPct,
    required this.hhpWk,
    required this.cumHhp,
    required this.feedPerDayGm,
    required this.currentFeedPerEggGm,
    required this.cumFeedPerEggGm,
    required this.eggWeightGm,
    required this.bodyWeightGm,
  });
}

class VaccineScheduleItem {
  final String ageLabel;
  final int? dayFrom;
  final int? dayTo;
  final int? week;
  final String vaccine;
  final String? dose;
  final String? route;
  final bool optional;
  final bool recurring;
  final int? recurEveryWeeksFrom;

  const VaccineScheduleItem({
    required this.ageLabel,
    this.dayFrom,
    this.dayTo,
    this.week,
    required this.vaccine,
    this.dose,
    this.route,
    this.optional = false,
    this.recurring = false,
    this.recurEveryWeeksFrom,
  });
}

class Bv300Standards {
  static const List<RearingWeekStandard> rearing = [
    RearingWeekStandard(week: 1, livabilityPct: 99.2, bodyWeightAvgGm: 65, bodyWeightRangeGm: '60-70', gainGm: 30, feedPerDayGm: 11, feedCumulativeGm: 77, feedType: 'Chick'),
    RearingWeekStandard(week: 2, livabilityPct: 99.0, bodyWeightAvgGm: 110, bodyWeightRangeGm: '100-120', gainGm: 45, feedPerDayGm: 16, feedCumulativeGm: 189, feedType: 'Chick'),
    RearingWeekStandard(week: 3, livabilityPct: 98.8, bodyWeightAvgGm: 165, bodyWeightRangeGm: '150-180', gainGm: 55, feedPerDayGm: 18, feedCumulativeGm: 315, feedType: 'Chick'),
    RearingWeekStandard(week: 4, livabilityPct: 98.6, bodyWeightAvgGm: 235, bodyWeightRangeGm: '215-255', gainGm: 70, feedPerDayGm: 25, feedCumulativeGm: 490, feedType: 'Chick'),
    RearingWeekStandard(week: 5, livabilityPct: 98.4, bodyWeightAvgGm: 315, bodyWeightRangeGm: '290-340', gainGm: 80, feedPerDayGm: 35, feedCumulativeGm: 735, feedType: 'Chick'),
    RearingWeekStandard(week: 6, livabilityPct: 98.2, bodyWeightAvgGm: 400, bodyWeightRangeGm: '370-430', gainGm: 85, feedPerDayGm: 40, feedCumulativeGm: 1015, feedType: 'Chick'),
    RearingWeekStandard(week: 7, livabilityPct: 98.0, bodyWeightAvgGm: 490, bodyWeightRangeGm: '455-525', gainGm: 90, feedPerDayGm: 44, feedCumulativeGm: 1323, feedType: 'Grower'),
    RearingWeekStandard(week: 8, livabilityPct: 97.8, bodyWeightAvgGm: 580, bodyWeightRangeGm: '540-620', gainGm: 90, feedPerDayGm: 48, feedCumulativeGm: 1659, feedType: 'Grower'),
    RearingWeekStandard(week: 9, livabilityPct: 97.6, bodyWeightAvgGm: 665, bodyWeightRangeGm: '620-710', gainGm: 85, feedPerDayGm: 49, feedCumulativeGm: 2002, feedType: 'Grower'),
    RearingWeekStandard(week: 10, livabilityPct: 97.4, bodyWeightAvgGm: 750, bodyWeightRangeGm: '700-800', gainGm: 85, feedPerDayGm: 50, feedCumulativeGm: 2352, feedType: 'Grower'),
    RearingWeekStandard(week: 11, livabilityPct: 97.2, bodyWeightAvgGm: 825, bodyWeightRangeGm: '770-880', gainGm: 75, feedPerDayGm: 51, feedCumulativeGm: 2709, feedType: 'Developer'),
    RearingWeekStandard(week: 12, livabilityPct: 97.0, bodyWeightAvgGm: 890, bodyWeightRangeGm: '830-950', gainGm: 65, feedPerDayGm: 54, feedCumulativeGm: 3087, feedType: 'Developer'),
    RearingWeekStandard(week: 13, livabilityPct: 96.9, bodyWeightAvgGm: 950, bodyWeightRangeGm: '890-1010', gainGm: 60, feedPerDayGm: 56, feedCumulativeGm: 3479, feedType: 'Developer'),
    RearingWeekStandard(week: 14, livabilityPct: 96.8, bodyWeightAvgGm: 1010, bodyWeightRangeGm: '945-1075', gainGm: 60, feedPerDayGm: 58, feedCumulativeGm: 3885, feedType: 'Developer'),
    RearingWeekStandard(week: 15, livabilityPct: 96.6, bodyWeightAvgGm: 1070, bodyWeightRangeGm: '1000-1140', gainGm: 60, feedPerDayGm: 60, feedCumulativeGm: 4305, feedType: 'Developer'),
    RearingWeekStandard(week: 16, livabilityPct: 96.5, bodyWeightAvgGm: 1130, bodyWeightRangeGm: '1060-1200', gainGm: 60, feedPerDayGm: 62, feedCumulativeGm: 4739, feedType: 'Pre Lay'),
    RearingWeekStandard(week: 17, livabilityPct: 96.4, bodyWeightAvgGm: 1185, bodyWeightRangeGm: '1110-1260', gainGm: 55, feedPerDayGm: 64, feedCumulativeGm: 5187, feedType: 'Pre Lay'),
    RearingWeekStandard(week: 18, livabilityPct: 96.2, bodyWeightAvgGm: 1240, bodyWeightRangeGm: '1160-1320', gainGm: 55, feedPerDayGm: 66, feedCumulativeGm: 5649, feedType: 'Phase-1'),
  ];

  /// Production objectives weeks 19–60 (key weeks; interpolated helpers fill gaps).
  static const List<ProductionWeekStandard> productionCore = [
    ProductionWeekStandard(week: 19, cummDeplPct: 0.20, hdpPct: 25.0, hhpWk: 1.75, cumHhp: 1.75, feedPerDayGm: 80, currentFeedPerEggGm: 224, cumFeedPerEggGm: 224, eggWeightGm: 45.0, bodyWeightGm: 1300),
    ProductionWeekStandard(week: 20, cummDeplPct: 0.30, hdpPct: 50.0, hhpWk: 3.49, cumHhp: 5.24, feedPerDayGm: 90, currentFeedPerEggGm: 126, cumFeedPerEggGm: 159, eggWeightGm: 48.0, bodyWeightGm: 1330),
    ProductionWeekStandard(week: 21, cummDeplPct: 0.40, hdpPct: 75.0, hhpWk: 5.23, cumHhp: 10.47, feedPerDayGm: 100, currentFeedPerEggGm: 95, cumFeedPerEggGm: 127, eggWeightGm: 50.0, bodyWeightGm: 1360),
    ProductionWeekStandard(week: 22, cummDeplPct: 0.50, hdpPct: 90.0, hhpWk: 6.27, cumHhp: 16.74, feedPerDayGm: 105, currentFeedPerEggGm: 82, cumFeedPerEggGm: 110, eggWeightGm: 51.5, bodyWeightGm: 1385),
    ProductionWeekStandard(week: 23, cummDeplPct: 0.60, hdpPct: 94.0, hhpWk: 6.54, cumHhp: 23.28, feedPerDayGm: 108, currentFeedPerEggGm: 81, cumFeedPerEggGm: 102, eggWeightGm: 52.5, bodyWeightGm: 1405),
    ProductionWeekStandard(week: 24, cummDeplPct: 0.70, hdpPct: 96.0, hhpWk: 6.67, cumHhp: 29.95, feedPerDayGm: 109, currentFeedPerEggGm: 80, cumFeedPerEggGm: 97, eggWeightGm: 53.5, bodyWeightGm: 1425),
    ProductionWeekStandard(week: 25, cummDeplPct: 0.80, hdpPct: 97.0, hhpWk: 6.73, cumHhp: 36.68, feedPerDayGm: 110, currentFeedPerEggGm: 79, cumFeedPerEggGm: 94, eggWeightGm: 54.0, bodyWeightGm: 1440),
    ProductionWeekStandard(week: 26, cummDeplPct: 0.90, hdpPct: 97.5, hhpWk: 6.75, cumHhp: 43.43, feedPerDayGm: 110, currentFeedPerEggGm: 79, cumFeedPerEggGm: 92, eggWeightGm: 54.5, bodyWeightGm: 1455),
    ProductionWeekStandard(week: 28, cummDeplPct: 1.05, hdpPct: 98.0, hhpWk: 6.77, cumHhp: 56.95, feedPerDayGm: 110, currentFeedPerEggGm: 79, cumFeedPerEggGm: 89, eggWeightGm: 55.5, bodyWeightGm: 1475),
    ProductionWeekStandard(week: 30, cummDeplPct: 1.20, hdpPct: 98.0, hhpWk: 6.75, cumHhp: 70.45, feedPerDayGm: 110, currentFeedPerEggGm: 79, cumFeedPerEggGm: 87, eggWeightGm: 56.0, bodyWeightGm: 1490),
    ProductionWeekStandard(week: 32, cummDeplPct: 1.35, hdpPct: 97.8, hhpWk: 6.72, cumHhp: 83.90, feedPerDayGm: 110, currentFeedPerEggGm: 79, cumFeedPerEggGm: 86, eggWeightGm: 56.5, bodyWeightGm: 1500),
    ProductionWeekStandard(week: 35, cummDeplPct: 1.55, hdpPct: 97.2, hhpWk: 6.66, cumHhp: 103.9, feedPerDayGm: 111, currentFeedPerEggGm: 80, cumFeedPerEggGm: 86, eggWeightGm: 57.0, bodyWeightGm: 1515),
    ProductionWeekStandard(week: 40, cummDeplPct: 1.90, hdpPct: 96.2, hhpWk: 6.55, cumHhp: 136.7, feedPerDayGm: 112, currentFeedPerEggGm: 82, cumFeedPerEggGm: 88, eggWeightGm: 57.8, bodyWeightGm: 1530),
    ProductionWeekStandard(week: 45, cummDeplPct: 2.25, hdpPct: 95.0, hhpWk: 6.43, cumHhp: 168.9, feedPerDayGm: 112, currentFeedPerEggGm: 83, cumFeedPerEggGm: 90, eggWeightGm: 58.2, bodyWeightGm: 1540),
    ProductionWeekStandard(week: 50, cummDeplPct: 2.60, hdpPct: 93.8, hhpWk: 6.31, cumHhp: 200.5, feedPerDayGm: 113, currentFeedPerEggGm: 85, cumFeedPerEggGm: 93, eggWeightGm: 58.5, bodyWeightGm: 1545),
    ProductionWeekStandard(week: 55, cummDeplPct: 2.95, hdpPct: 92.6, hhpWk: 6.19, cumHhp: 231.5, feedPerDayGm: 113, currentFeedPerEggGm: 86, cumFeedPerEggGm: 96, eggWeightGm: 58.7, bodyWeightGm: 1548),
    ProductionWeekStandard(week: 60, cummDeplPct: 3.20, hdpPct: 91.9, hhpWk: 6.12, cumHhp: 262.1, feedPerDayGm: 113, currentFeedPerEggGm: 87, cumFeedPerEggGm: 99, eggWeightGm: 58.8, bodyWeightGm: 1550),
    ProductionWeekStandard(week: 70, cummDeplPct: 4.50, hdpPct: 88.0, hhpWk: 5.80, cumHhp: 322.0, feedPerDayGm: 114, currentFeedPerEggGm: 100, cumFeedPerEggGm: 110, eggWeightGm: 59.5, bodyWeightGm: 1558),
    ProductionWeekStandard(week: 80, cummDeplPct: 6.00, hdpPct: 83.0, hhpWk: 5.40, cumHhp: 378.0, feedPerDayGm: 114, currentFeedPerEggGm: 115, cumFeedPerEggGm: 118, eggWeightGm: 60.0, bodyWeightGm: 1562),
    ProductionWeekStandard(week: 90, cummDeplPct: 7.50, hdpPct: 79.0, hhpWk: 5.10, cumHhp: 430.0, feedPerDayGm: 114, currentFeedPerEggGm: 130, cumFeedPerEggGm: 122, eggWeightGm: 60.4, bodyWeightGm: 1566),
    ProductionWeekStandard(week: 100, cummDeplPct: 9.00, hdpPct: 75.3, hhpWk: 4.80, cumHhp: 490.04, feedPerDayGm: 114, currentFeedPerEggGm: 151, cumFeedPerEggGm: 125, eggWeightGm: 60.7, bodyWeightGm: 1570),
  ];

  static const List<VaccineScheduleItem> vaccines = [
    VaccineScheduleItem(ageLabel: 'Day 1-2', dayFrom: 1, dayTo: 2, vaccine: "Marek's Booster (HVT + SB1)", dose: '0.2 ML', route: 'S/C Injection'),
    VaccineScheduleItem(ageLabel: 'Day 5-6', dayFrom: 5, dayTo: 6, vaccine: 'ND Killed', dose: '0.25 ML', route: 'S/C Injection'),
    VaccineScheduleItem(ageLabel: 'Day 5-6', dayFrom: 5, dayTo: 6, vaccine: 'Lasota', route: 'I/O'),
    VaccineScheduleItem(ageLabel: 'Day 11-12', dayFrom: 11, dayTo: 12, vaccine: 'Touching / Debeaking'),
    VaccineScheduleItem(ageLabel: 'Day 14', dayFrom: 14, dayTo: 14, vaccine: 'IBD Standard', route: 'I/O'),
    VaccineScheduleItem(ageLabel: 'Day 24', dayFrom: 24, dayTo: 24, vaccine: 'IBD Plus', route: 'D/W'),
    VaccineScheduleItem(ageLabel: 'Day 30', dayFrom: 30, dayTo: 30, vaccine: 'IB + Lasota Booster', route: 'D/W'),
    VaccineScheduleItem(ageLabel: 'Day 45', dayFrom: 45, dayTo: 45, vaccine: 'Fowl Pox', dose: '0.02 ML', route: 'Wing Web Prick'),
    VaccineScheduleItem(ageLabel: 'Day 56', dayFrom: 56, dayTo: 56, vaccine: 'Lasota Booster', route: 'D/W'),
    VaccineScheduleItem(ageLabel: '9th Week', week: 9, vaccine: 'Infectious Coryza Killed', dose: '0.5 ML', route: 'S/C Injection', optional: true),
    VaccineScheduleItem(ageLabel: '10th Week', week: 10, vaccine: 'Deworming'),
    VaccineScheduleItem(ageLabel: '10th Week', week: 10, vaccine: 'R2B', dose: '0.5 ML', route: 'S/C or I/M'),
    VaccineScheduleItem(ageLabel: '10th Week', week: 10, vaccine: 'Fowl Pox Booster', dose: '0.02 ML', route: 'Wing Web Prick'),
    VaccineScheduleItem(ageLabel: '11th Week', week: 11, vaccine: 'Debeaking (if needed)'),
    VaccineScheduleItem(ageLabel: '12th Week', week: 12, vaccine: 'IB (Live) Booster', route: 'D/W'),
    VaccineScheduleItem(ageLabel: '13th Week', week: 13, vaccine: 'Infectious Coryza Killed', dose: '0.5 ML', route: 'S/C Injection', optional: true),
    VaccineScheduleItem(ageLabel: '14th Week', week: 14, vaccine: 'Deworming'),
    VaccineScheduleItem(ageLabel: '14th Week', week: 14, vaccine: 'Lasota Booster', route: 'D/W'),
    VaccineScheduleItem(ageLabel: '15th Week', week: 15, vaccine: 'ND Killed', dose: '0.5 ML', route: 'S/C Injection'),
    VaccineScheduleItem(ageLabel: 'Every 10 weeks from wk 35', week: 35, vaccine: 'Lasota (repeat)', route: 'D/W', recurring: true, recurEveryWeeksFrom: 10),
  ];

  static const List<String> disinfectionSteps = [
    'Take out movable equipment & fittings; soak, pressure wash, then soak in disinfectant.',
    'Remove all litter and brush down dust.',
    'Dispose of litter far from the farm.',
    'Pressure wash house surfaces (roof & gutters) with clean water.',
    'Empty, clean and fumigate bulk feed bins.',
    'Drain, flush and disinfect the entire water system.',
    'Burn cages and shed surfaces with a flame gun.',
    'Add disinfectant to water and pressure wash the house again.',
    'Spray dry floors and walls with disinfectant solution.',
    'Re-assemble equipment, fittings and curtains.',
    'Fumigate house and equipment with formaldehyde gas.',
    'Spray disinfectant in a 20 ft (6 m) area around the house.',
    'Use insecticide and rodenticide where needed.',
    'Leave the building sealed for several days.',
    '20–24 hours before housing, spray house with suitable disinfectant.',
  ];

  static RearingWeekStandard? rearingForWeek(int week) {
    try {
      return rearing.firstWhere((e) => e.week == week);
    } catch (_) {
      return null;
    }
  }

  static ProductionWeekStandard productionForWeek(int week) {
    if (week < 19) {
      return productionCore.first;
    }
    ProductionWeekStandard? lower;
    ProductionWeekStandard? upper;
    for (final p in productionCore) {
      if (p.week == week) return p;
      if (p.week < week) lower = p;
      if (p.week > week && upper == null) upper = p;
    }
    if (lower == null) return productionCore.first;
    if (upper == null) return productionCore.last;
    final t = (week - lower.week) / (upper.week - lower.week);
    double lerp(double a, double b) => a + (b - a) * t;
    return ProductionWeekStandard(
      week: week,
      cummDeplPct: lerp(lower.cummDeplPct, upper.cummDeplPct),
      hdpPct: lerp(lower.hdpPct, upper.hdpPct),
      hhpWk: lerp(lower.hhpWk, upper.hhpWk),
      cumHhp: lerp(lower.cumHhp, upper.cumHhp),
      feedPerDayGm: lerp(lower.feedPerDayGm, upper.feedPerDayGm),
      currentFeedPerEggGm: lerp(lower.currentFeedPerEggGm, upper.currentFeedPerEggGm),
      cumFeedPerEggGm: lerp(lower.cumFeedPerEggGm, upper.cumFeedPerEggGm),
      eggWeightGm: lerp(lower.eggWeightGm, upper.eggWeightGm),
      bodyWeightGm: lerp(lower.bodyWeightGm, upper.bodyWeightGm),
    );
  }

  static double requiredFeedGmPerBird(int ageDays) {
    final week = ((ageDays - 1) / 7).floor() + 1;
    if (week <= 18) {
      return rearingForWeek(week)?.feedPerDayGm ?? 66;
    }
    return productionForWeek(week).feedPerDayGm;
  }

  static double requiredProductionPct(int ageDays) {
    final week = ((ageDays - 1) / 7).floor() + 1;
    if (week < 19) return 0;
    return productionForWeek(week).hdpPct;
  }
}
