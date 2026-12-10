import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/utils/guard.dart';
import '../../../core/i18n/locale_provider.dart';
import '../../../core/theme/app_theme.dart';
import '../../../domain/services/daily_entry_calculator.dart';
import '../../providers/app_state.dart';
import '../../widgets/common_widgets.dart';

/// The easy daily screen: the farmer types today's mortality and eggs collected;
/// birds, production %, feed used, feed stock and egg stock update by themselves.
class TodayEntryScreen extends StatefulWidget {
  const TodayEntryScreen({super.key});

  @override
  State<TodayEntryScreen> createState() => _TodayEntryScreenState();
}

class _TodayEntryScreenState extends State<TodayEntryScreen> {
  DateTime _date = DateTime.now();
  TodayEntryContext? _ctx;
  bool _saving = false;

  final _mortality = TextEditingController();
  final _eggs = TextEditingController();
  final _culls = TextEditingController();
  final _feed = TextEditingController();
  final _remark = TextEditingController();

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _mortality.dispose();
    _eggs.dispose();
    _culls.dispose();
    _feed.dispose();
    _remark.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    TodayEntryContext? ctx;
    final ok = await guard(context, () async {
      ctx = await context.read<AppState>().loadTodayContext(_date);
    });
    if (!mounted) return;
    if (!ok || ctx == null) {
      Navigator.of(context).pop();
      return;
    }
    final c = ctx!;
    final e = c.existing;
    _mortality.text = e != null ? '${e.mortality}' : '';
    _eggs.text = e != null ? '${e.eggsCollected}' : '';
    _culls.text = e != null && e.culls > 0 ? '${e.culls}' : '';
    final typedFeed = c.enteredFeedKg;
    _feed.text = typedFeed != null ? _fmt(typedFeed) : '';
    _remark.text = e?.remark ?? '';
    setState(() => _ctx = c);
  }

  static String _fmt(double v) =>
      v == v.roundToDouble() ? v.toStringAsFixed(0) : v.toStringAsFixed(1);

  static int _int(TextEditingController c) => int.tryParse(c.text.trim()) ?? 0;

  DailyEntryInput get _input => DailyEntryInput(
        date: _date,
        mortality: _int(_mortality),
        eggs: _int(_eggs),
        culls: _int(_culls),
        feedKg: _feed.text.trim().isEmpty
            ? null
            : double.tryParse(_feed.text.trim().replaceAll(',', '.')),
      );

  Future<void> _pickDate() async {
    final d = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(2018),
      lastDate: DateTime.now(),
    );
    if (d == null) return;
    setState(() {
      _date = d;
      _ctx = null;
    });
    await _load();
  }

  Future<void> _save(LocaleProvider locale) async {
    final ctx = _ctx;
    if (ctx == null) return;
    setState(() => _saving = true);
    final state = context.read<AppState>();
    final remark = _remark.text.trim();
    DailyEntryResult? result;
    await guard(context, () async {
      result = await state.saveTodayEntry(ctx, _input, remark: remark.isEmpty ? null : remark);
    });
    if (!mounted) return;
    setState(() => _saving = false);
    final saved = result;
    if (saved == null || !saved.canSave) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(locale.t('today_saved', {
        'feed': _fmt(saved.feedStockAfterKg),
        'eggs': '${saved.eggStockAfter}',
      })),
    ));
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final locale = context.watch<LocaleProvider>();
    final t = locale.t;
    final state = context.watch<AppState>();
    final flock = state.selectedFlock;
    final ctx = _ctx;

    if (flock == null) {
      return const Scaffold(body: Center(child: Text('No flock selected')));
    }
    if (ctx == null) {
      return Scaffold(
        appBar: AppBar(title: Text(t('today_entry'))),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    final r = state.previewTodayEntry(ctx, _input);
    final eggs = _int(_eggs);

    return Scaffold(
      appBar: AppBar(title: Text('${t('today_entry')} · ${flock.flockNo}')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: [
          Text(t('today_entry_sub'),
              style: const TextStyle(color: AppColors.textSecondary)),
          const SizedBox(height: 8),
          ListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(DateFormat('EEE, dd MMM yyyy').format(_date),
                style: const TextStyle(fontWeight: FontWeight.w700)),
            subtitle: Text(t('birds_start_of_day', {
              'day': '${r.ageDays}',
              'week': '${r.ageWeeks}',
              'birds': '${r.openingBirds}',
            })),
            trailing: const Icon(Icons.calendar_today_outlined),
            onTap: _pickDate,
          ),
          const SizedBox(height: 4),
          _BigNumberField(
            controller: _mortality,
            label: t('mortality_today'),
            icon: Icons.heart_broken_outlined,
            color: AppColors.danger,
            autofocus: ctx.existing == null,
            onChanged: () => setState(() {}),
          ),
          const SizedBox(height: 12),
          _BigNumberField(
            controller: _eggs,
            label: t('eggs_today'),
            icon: Icons.egg_outlined,
            color: AppColors.accent,
            helper: eggs > 0
                ? t('eggs_as_trays', {
                    'trays': '${eggs ~/ AppConstants.eggsPerTray}',
                    'eggs': '${eggs % AppConstants.eggsPerTray}',
                  })
                : null,
            onChanged: () => setState(() {}),
          ),
          const SizedBox(height: 8),
          Theme(
            data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
            child: ExpansionTile(
              tilePadding: EdgeInsets.zero,
              title: Text(t('more_optional'),
                  style: const TextStyle(fontWeight: FontWeight.w600)),
              initiallyExpanded:
                  _culls.text.isNotEmpty || _feed.text.isNotEmpty,
              children: [
                TextField(
                  controller: _culls,
                  decoration: InputDecoration(labelText: t('culls')),
                  keyboardType: TextInputType.number,
                  onChanged: (_) => setState(() {}),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _feed,
                  decoration: InputDecoration(
                    labelText: t('feed_used_kg'),
                    helperText: _feed.text.trim().isEmpty
                        ? t('feed_auto_hint', {'kg': _fmt(r.feedKg)})
                        : null,
                  ),
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                  onChanged: (_) => setState(() {}),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _remark,
                  decoration: InputDecoration(labelText: t('remark')),
                ),
                const SizedBox(height: 8),
              ],
            ),
          ),
          for (final e in r.errors)
            _IssueBanner(text: t(e.key, e.params), error: true),
          for (final w in r.warnings)
            _IssueBanner(text: t(w.key, w.params), error: false),
          SectionHeader(title: t('auto_updates')),
          GridView.count(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisCount: 2,
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
            childAspectRatio: 1.15,
            children: [
              StatCard(
                label: t('birds_in_hand'),
                value: '${r.closingBirds}',
                icon: Icons.pets,
                subtitle: '${t('of')} ${r.openingBirds}',
              ),
              StatCard(
                label: t('production'),
                value: '${r.productionPct.toStringAsFixed(1)}%',
                icon: Icons.trending_up,
                color: AppColors.accent,
                subtitle: r.standardProductionPct > 0
                    ? t('production_std',
                        {'pct': r.standardProductionPct.toStringAsFixed(1)})
                    : null,
              ),
              StatCard(
                label: t('feed_used'),
                value: '${_fmt(r.feedKg)} kg',
                icon: Icons.rice_bowl_outlined,
                subtitle:
                    '${r.feedPerBirdGm.toStringAsFixed(0)} g/bird · ${t('feed_src_${r.feedSourceName}')}',
              ),
              StatCard(
                label: t('feed_stock'),
                value: '${_fmt(r.feedStockAfterKg)} kg',
                icon: Icons.inventory_2_outlined,
                color: r.feedStockAfterKg < 0
                    ? AppColors.danger
                    : AppColors.primary,
                subtitle: r.feedDaysLeft != null
                    ? t('days_left', {'days': r.feedDaysLeft!.toStringAsFixed(1)})
                    : null,
              ),
              StatCard(
                label: t('egg_stock'),
                value: '${r.eggStockAfter}',
                icon: Icons.egg_alt_outlined,
                color: AppColors.accent,
                subtitle: t('eggs_as_trays', {
                  'trays': '${r.eggStockAfter ~/ AppConstants.eggsPerTray}',
                  'eggs': '${r.eggStockAfter % AppConstants.eggsPerTray}',
                }),
              ),
              StatCard(
                label: t('mortality'),
                value: '${r.mortalityPct.toStringAsFixed(2)}%',
                icon: Icons.heart_broken_outlined,
                color: AppColors.danger,
                subtitle: '${_int(_mortality)} ${t('mort')} · ${_int(_culls)} ${t('culls')}',
              ),
            ],
          ),
          const SizedBox(height: 20),
          ElevatedButton.icon(
            onPressed: _saving || !r.canSave ? null : () => _save(locale),
            icon: const Icon(Icons.check),
            label: Text(_saving ? t('saving') : t('save_today')),
            style: ElevatedButton.styleFrom(
              minimumSize: const Size.fromHeight(52),
            ),
          ),
        ],
      ),
    );
  }
}

class _BigNumberField extends StatelessWidget {
  const _BigNumberField({
    required this.controller,
    required this.label,
    required this.icon,
    required this.color,
    required this.onChanged,
    this.helper,
    this.autofocus = false,
  });

  final TextEditingController controller;
  final String label;
  final IconData icon;
  final Color color;
  final VoidCallback onChanged;
  final String? helper;
  final bool autofocus;

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      autofocus: autofocus,
      keyboardType: TextInputType.number,
      style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w700),
      decoration: InputDecoration(
        labelText: label,
        hintText: '0',
        helperText: helper,
        prefixIcon: Icon(icon, color: color),
      ),
      onChanged: (_) => onChanged(),
    );
  }
}

class _IssueBanner extends StatelessWidget {
  const _IssueBanner({required this.text, required this.error});

  final String text;
  final bool error;

  @override
  Widget build(BuildContext context) {
    final color = error ? AppColors.danger : AppColors.accent;
    return Container(
      margin: const EdgeInsets.only(top: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.4)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(error ? Icons.error_outline : Icons.warning_amber_rounded,
              color: color, size: 20),
          const SizedBox(width: 8),
          Expanded(child: Text(text)),
        ],
      ),
    );
  }
}
