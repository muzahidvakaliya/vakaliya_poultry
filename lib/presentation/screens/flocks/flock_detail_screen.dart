import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/i18n/locale_provider.dart';
import '../../../core/theme/app_theme.dart';
import '../../../domain/services/export_service.dart';
import '../../../domain/services/flock_calculator.dart';
import '../../providers/app_state.dart';
import '../../widgets/common_widgets.dart';
import '../daily/daily_entry_sheet.dart';
import '../daily/quick_add_sheets.dart';
import '../daily/today_entry_screen.dart';
import '../reports/reports_screen.dart';
import '../stock/stock_sheets.dart';
import '../vaccination/vaccination_screen.dart';

class FlockDetailScreen extends StatelessWidget {
  const FlockDetailScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final t = context.watch<LocaleProvider>().t;
    final flock = state.selectedFlock;
    final farm = state.selectedFarm;
    final summary = state.flockSummary;

    if (flock == null || farm == null || summary == null) {
      return const Scaffold(
        body: Center(child: Text('No flock selected')),
      );
    }

    final metrics = FlockCalculator.computeDays(flock, state.dailyRecords);
    final latest = metrics.isEmpty ? null : metrics.last;

    return Scaffold(
      appBar: AppBar(
        title: Text('${t('flock_no')} ${flock.flockNo}'),
        actions: [
          IconButton(
            tooltip: 'Export CSV',
            icon: const Icon(Icons.ios_share_outlined),
            onPressed: () async {
              await ExportService.exportFlockCsv(
                farm: farm,
                flock: flock,
                records: state.dailyRecords,
              );
            },
          ),
          PopupMenuButton<String>(
            onSelected: (v) async {
              if (v == 'report') {
                Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const ReportsScreen()),
                );
              } else if (v == 'vaccine') {
                Navigator.of(context).push(
                  MaterialPageRoute(
                      builder: (_) => const VaccinationScreen()),
                );
              }
            },
            itemBuilder: (_) => [
              PopupMenuItem(value: 'report', child: Text(t('reports'))),
              PopupMenuItem(
                  value: 'vaccine', child: Text(t('vaccinations'))),
            ],
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: [
          _HeroBanner(summary: summary, flockNo: flock.flockNo),
          const SizedBox(height: 12),
          ElevatedButton.icon(
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const TodayEntryScreen()),
            ),
            icon: const Icon(Icons.edit_note, size: 26),
            label: Column(
              children: [
                Text(t('today_entry'),
                    style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
                Text(t('today_entry_button_sub'),
                    style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w400)),
              ],
            ),
            style: ElevatedButton.styleFrom(
              minimumSize: const Size.fromHeight(64),
            ),
          ),
          const SizedBox(height: 16),
          GridView.count(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisCount: 2,
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
            childAspectRatio: 1.35,
            children: [
              StatCard(
                label: t('birds_in_hand'),
                value: '${summary.birdsInHand}',
                icon: Icons.pets,
                subtitle: '${t('of')} ${flock.chicksReceived}',
              ),
              StatCard(
                label: t('depletion'),
                value: '${summary.depletionPct.toStringAsFixed(1)}%',
                icon: Icons.trending_down,
                color: AppColors.danger,
                subtitle:
                    '${summary.totalMortality} ${t('mort')} · ${summary.totalCulls} ${t('culls')}',
              ),
              StatCard(
                label: t('total_eggs'),
                value: '${summary.totalEggs}',
                icon: Icons.egg_outlined,
                color: AppColors.accent,
                subtitle:
                    '${t('avg_prod')} ${summary.avgProductionPct.toStringAsFixed(1)}%',
              ),
              StatCard(
                label: t('feed_used'),
                value: '${summary.totalFeedKg.toStringAsFixed(1)} kg',
                icon: Icons.rice_bowl_outlined,
                subtitle:
                    'Avg ${summary.avgFeedPerBirdGm.toStringAsFixed(0)} g/bird',
              ),
            ],
          ),
          if (latest != null) ...[
            SectionHeader(title: t('today_vs_required')),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.border),
              ),
              child: Column(
                children: [
                  _CompareRow(
                    label: t('feed_per_bird'),
                    actual:
                        '${latest.gmsFeedPerBird.toStringAsFixed(0)} g',
                    required:
                        '${latest.requiredFeedGmPerBird.toStringAsFixed(0)} g',
                  ),
                  const Divider(height: 20),
                  _CompareRow(
                    label: t('production'),
                    actual:
                        '${latest.productionPct.toStringAsFixed(1)}%',
                    required:
                        '${latest.requiredProductionPct.toStringAsFixed(1)}%',
                  ),
                  const Divider(height: 20),
                  _CompareRow(
                    label: t('required_feed_flock'),
                    actual: '${latest.record.feedKg.toStringAsFixed(1)} kg',
                    required:
                        '${latest.requiredFeedKgTotal.toStringAsFixed(1)} kg',
                  ),
                ],
              ),
            ),
          ],
          SectionHeader(title: t('stock')),
          GridView.count(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisCount: 2,
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
            childAspectRatio: 1.15,
            children: [
              InkWell(
                borderRadius: BorderRadius.circular(16),
                onTap: () => showFeedPurchaseSheet(context),
                child: StatCard(
                  label: t('feed_stock'),
                  value: '${state.feedStockKg.toStringAsFixed(1)} kg',
                  icon: Icons.inventory_2_outlined,
                  color: state.feedStockKg < 0 ? AppColors.danger : AppColors.primary,
                  subtitle: '+ ${t('add_feed_stock')}',
                ),
              ),
              InkWell(
                borderRadius: BorderRadius.circular(16),
                onTap: () => showEggSaleSheet(context),
                child: StatCard(
                  label: t('egg_stock'),
                  value: '${state.eggStock}',
                  icon: Icons.egg_alt_outlined,
                  color: AppColors.accent,
                  subtitle: '${t('eggs_as_trays', {
                    'trays': '${state.eggStock ~/ AppConstants.eggsPerTray}',
                    'eggs': '${state.eggStock % AppConstants.eggsPerTray}',
                  })} · ${t('sell_eggs')}',
                ),
              ),
            ],
          ),
          SectionHeader(title: t('quick_actions')),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              _ActionChip(
                icon: Icons.heart_broken_outlined,
                label: t('add_mortality'),
                color: AppColors.danger,
                onTap: () => showMortalitySheet(context),
              ),
              _ActionChip(
                icon: Icons.egg_outlined,
                label: t('add_eggs'),
                color: AppColors.accent,
                onTap: () => showEggsSheet(context),
              ),
              _ActionChip(
                icon: Icons.add_shopping_cart_outlined,
                label: t('add_feed_stock'),
                onTap: () => showFeedPurchaseSheet(context),
              ),
              _ActionChip(
                icon: Icons.sell_outlined,
                label: t('sell_eggs'),
                color: AppColors.accent,
                onTap: () => showEggSaleSheet(context),
              ),
              _ActionChip(
                icon: Icons.edit_calendar_outlined,
                label: t('daily_entry'),
                onTap: () => showDailyEntrySheet(context),
              ),
              _ActionChip(
                icon: Icons.vaccines_outlined,
                label: t('next_vaccine'),
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                        builder: (_) => const VaccinationScreen()),
                  );
                },
              ),
              _ActionChip(
                icon: Icons.bar_chart_outlined,
                label: t('reports'),
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const ReportsScreen()),
                  );
                },
              ),
            ],
          ),
          if (summary.nextVaccine != null) ...[
            SectionHeader(title: t('next_vaccination')),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFFFFF8E8),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: const Color(0xFFE8D4A8)),
              ),
              child: Row(
                children: [
                  const Icon(Icons.vaccines, color: AppColors.accent),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          summary.nextVaccine!.vaccine,
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                        Text(
                          '${summary.nextVaccine!.ageLabel}'
                          '${summary.nextVaccine!.route != null ? ' · ${summary.nextVaccine!.route}' : ''}',
                          style: const TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
          SectionHeader(
            title: t('daily_log'),
            trailing: TextButton(
              onPressed: () => showDailyEntrySheet(context),
              child: Text(t('add')),
            ),
          ),
          if (metrics.isEmpty)
            Text(
              t('no_daily_yet'),
              style: const TextStyle(color: AppColors.textSecondary),
            )
          else
            ...metrics.reversed.take(14).map((m) {
              return Container(
                margin: const EdgeInsets.only(bottom: 10),
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppColors.white,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: AppColors.border),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          DateFormat('dd MMM').format(m.record.date),
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          '${t('day')} ${m.record.ageInDays}',
                          style: const TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 13,
                          ),
                        ),
                        const Spacer(),
                        Text(
                          '${m.birdsInHand} ${t('birds')}',
                          style: const TextStyle(
                            fontWeight: FontWeight.w600,
                            color: AppColors.primary,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '${t('feed')} ${m.record.feedKg.toStringAsFixed(1)} kg (${m.gmsFeedPerBird.toStringAsFixed(0)} g/b) · '
                      '${t('eggs')} ${m.record.eggsCollected} (${m.productionPct.toStringAsFixed(1)}%) · '
                      '${t('mort')} ${m.record.mortality} · ${t('culls')} ${m.record.culls}',
                      style: const TextStyle(
                        fontSize: 13,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    if (m.record.remark != null &&
                        m.record.remark!.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.only(top: 4),
                        child: Text(
                          m.record.remark!,
                          style: const TextStyle(fontSize: 12),
                        ),
                      ),
                  ],
                ),
              );
            }),
        ],
      ),
    );
  }
}

class _HeroBanner extends StatelessWidget {
  const _HeroBanner({required this.summary, required this.flockNo});

  final FlockSummary summary;
  final String flockNo;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Flock $flockNo',
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Age ${summary.ageWeeks} weeks · ${summary.ageDays} days',
                  style: const TextStyle(color: AppColors.textSecondary),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: AppColors.chip,
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Text(
              'BV 300',
              style: TextStyle(
                fontWeight: FontWeight.w700,
                color: AppColors.primary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CompareRow extends StatelessWidget {
  const _CompareRow({
    required this.label,
    required this.actual,
    required this.required,
  });

  final String label;
  final String actual;
  final String required;

  @override
  Widget build(BuildContext context) {
    final t = context.watch<LocaleProvider>().t;
    return Row(
      children: [
        Expanded(
          child: Text(label,
              style: const TextStyle(color: AppColors.textSecondary)),
        ),
        // Flexible so long translations wrap instead of overflowing on small phones.
        Flexible(
          child: Text('${t('actual')} $actual',
              textAlign: TextAlign.end,
              style: const TextStyle(fontWeight: FontWeight.w600)),
        ),
        const SizedBox(width: 12),
        Flexible(
          child: Text('${t('req')} $required',
              textAlign: TextAlign.end,
              style: const TextStyle(color: AppColors.primary)),
        ),
      ],
    );
  }
}

class _ActionChip extends StatelessWidget {
  const _ActionChip({
    required this.icon,
    required this.label,
    required this.onTap,
    this.color,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final c = color ?? AppColors.primary;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Ink(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.border),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 18, color: c),
            const SizedBox(width: 8),
            Text(label, style: const TextStyle(fontWeight: FontWeight.w600)),
          ],
        ),
      ),
    );
  }
}
