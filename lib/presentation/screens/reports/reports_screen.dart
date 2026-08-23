import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/theme/app_theme.dart';
import '../../../data/reference/bv300_standards.dart';
import '../../../domain/services/export_service.dart';
import '../../../domain/services/flock_calculator.dart';
import '../../providers/app_state.dart';
import '../../widgets/common_widgets.dart';

class ReportsScreen extends StatelessWidget {
  const ReportsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final flock = state.selectedFlock;
    final farm = state.selectedFarm;
    final summary = state.flockSummary;

    if (flock == null || farm == null || summary == null) {
      return const Scaffold(body: Center(child: Text('No flock')));
    }

    final metrics = FlockCalculator.computeDays(flock, state.dailyRecords);
    final laying = metrics.where((m) => m.record.ageInDays >= 126).toList();
    final growingSummary = _GrowingSummary.from(flock, metrics);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Reports'),
        actions: [
          IconButton(
            icon: const Icon(Icons.ios_share_outlined),
            onPressed: () => ExportService.exportFlockCsv(
              farm: farm,
              flock: flock,
              records: state.dailyRecords,
            ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const SectionHeader(title: 'Performance vs BV 300 ideal'),
          Container(
            height: 220,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.border),
            ),
            child: laying.length < 2
                ? const Center(
                    child: Text(
                      'Add laying-period egg data (from ~19 weeks) to see production chart.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: AppColors.textSecondary),
                    ),
                  )
                : LineChart(
                    LineChartData(
                      gridData: const FlGridData(show: true, drawVerticalLine: false),
                      titlesData: FlTitlesData(
                        topTitles: const AxisTitles(
                            sideTitles: SideTitles(showTitles: false)),
                        rightTitles: const AxisTitles(
                            sideTitles: SideTitles(showTitles: false)),
                        bottomTitles: AxisTitles(
                          sideTitles: SideTitles(
                            showTitles: true,
                            reservedSize: 28,
                            interval: (laying.length / 4).clamp(1, 20).toDouble(),
                            getTitlesWidget: (v, _) {
                              final i = v.toInt();
                              if (i < 0 || i >= laying.length) {
                                return const SizedBox.shrink();
                              }
                              return Text(
                                'D${laying[i].record.ageInDays}',
                                style: const TextStyle(fontSize: 10),
                              );
                            },
                          ),
                        ),
                      ),
                      borderData: FlBorderData(show: false),
                      lineBarsData: [
                        LineChartBarData(
                          spots: [
                            for (var i = 0; i < laying.length; i++)
                              FlSpot(i.toDouble(), laying[i].productionPct),
                          ],
                          color: AppColors.primary,
                          barWidth: 3,
                          dotData: const FlDotData(show: false),
                        ),
                        LineChartBarData(
                          spots: [
                            for (var i = 0; i < laying.length; i++)
                              FlSpot(
                                i.toDouble(),
                                laying[i].requiredProductionPct,
                              ),
                          ],
                          color: AppColors.accent,
                          barWidth: 2,
                          dashArray: [6, 4],
                          dotData: const FlDotData(show: false),
                        ),
                      ],
                    ),
                  ),
          ),
          const SizedBox(height: 8),
          const Row(
            children: [
              _Legend(color: AppColors.primary, label: 'Actual HDP %'),
              SizedBox(width: 16),
              _Legend(color: AppColors.accent, label: 'Ideal HDP %'),
            ],
          ),
          const SectionHeader(title: 'Growing summary (0–18 wk)'),
          _InfoCard(rows: [
            ('Chicks purchased', '${flock.chicksReceived}'),
            ('Depleted', '${summary.totalMortality + summary.totalCulls}'),
            ('% Depletion', '${summary.depletionPct.toStringAsFixed(2)}%'),
            ('Feed consumed (kg)', summary.totalFeedKg.toStringAsFixed(1)),
            (
              'Avg feed / bird (kg)',
              growingSummary.avgFeedPerBirdKg.toStringAsFixed(2)
            ),
            ('Birds in hand', '${summary.birdsInHand}'),
          ]),
          const SectionHeader(title: 'Required feed & production (today)'),
          Builder(builder: (_) {
            final age = flock.ageInDays();
            final birds = summary.birdsInHand;
            final reqGm = Bv300Standards.requiredFeedGmPerBird(age);
            final reqPct = Bv300Standards.requiredProductionPct(age);
            return _InfoCard(rows: [
              ('Age', '$age days · ${flock.ageInWeeks()} weeks'),
              ('Required feed / bird', '${reqGm.toStringAsFixed(0)} g'),
              (
                'Required feed (flock)',
                '${((reqGm * birds) / 1000).toStringAsFixed(1)} kg'
              ),
              ('Required production', '${reqPct.toStringAsFixed(1)}%'),
              (
                'Required eggs today',
                '${((reqPct / 100) * birds).round()}'
              ),
            ]);
          }),
          const SectionHeader(title: 'Week standards (rearing)'),
          ...Bv300Standards.rearing.take(6).map((w) {
            return ListTile(
              dense: true,
              contentPadding: EdgeInsets.zero,
              title: Text('Week ${w.week} · ${w.feedType}'),
              subtitle: Text(
                'BW ${w.bodyWeightAvgGm} g · Feed ${w.feedPerDayGm} g/d · Livability ${w.livabilityPct}%',
              ),
            );
          }),
          TextButton(
            onPressed: () => showModalBottomSheet(
              context: context,
              isScrollControlled: true,
              builder: (_) => const _FullStandardsSheet(),
            ),
            child: const Text('View full BV 300 standards'),
          ),
        ],
      ),
    );
  }
}

class _GrowingSummary {
  _GrowingSummary({required this.avgFeedPerBirdKg});

  final double avgFeedPerBirdKg;

  factory _GrowingSummary.from(
      dynamic flock, List<DayMetrics> metrics) {
    final birds = flock.chicksReceived as int;
    final feed =
        metrics.fold<double>(0, (s, m) => s + m.record.feedKg);
    return _GrowingSummary(
      avgFeedPerBirdKg: birds > 0 ? feed / birds : 0,
    );
  }
}

class _InfoCard extends StatelessWidget {
  const _InfoCard({required this.rows});

  final List<(String, String)> rows;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: [
          for (var i = 0; i < rows.length; i++) ...[
            Row(
              children: [
                Expanded(
                  child: Text(rows[i].$1,
                      style: const TextStyle(color: AppColors.textSecondary)),
                ),
                Text(rows[i].$2,
                    style: const TextStyle(fontWeight: FontWeight.w600)),
              ],
            ),
            if (i < rows.length - 1) const Divider(height: 18),
          ],
        ],
      ),
    );
  }
}

class _Legend extends StatelessWidget {
  const _Legend({required this.color, required this.label});

  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(width: 14, height: 3, color: color),
        const SizedBox(width: 6),
        Text(label, style: const TextStyle(fontSize: 12)),
      ],
    );
  }
}

class _FullStandardsSheet extends StatelessWidget {
  const _FullStandardsSheet();

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.85,
      builder: (_, controller) {
        return ListView(
          controller: controller,
          padding: const EdgeInsets.all(16),
          children: [
            const Text('Rearing performance',
                style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
            ...Bv300Standards.rearing.map((w) => ListTile(
                  title: Text('Week ${w.week}'),
                  subtitle: Text(
                    '${w.feedType} · BW ${w.bodyWeightAvgGm}g · Feed ${w.feedPerDayGm}g/d · Cum ${w.feedCumulativeGm}g',
                  ),
                )),
            const SizedBox(height: 12),
            const Text('Production objectives',
                style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
            ...Bv300Standards.productionCore.map((w) => ListTile(
                  title: Text('Week ${w.week}'),
                  subtitle: Text(
                    'HDP ${w.hdpPct}% · Feed ${w.feedPerDayGm}g · Egg ${w.eggWeightGm}g · BW ${w.bodyWeightGm}g',
                  ),
                )),
          ],
        );
      },
    );
  }
}
