import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/utils/guard.dart';
import '../../../core/i18n/locale_provider.dart';
import '../../../core/theme/app_theme.dart';
import '../../../data/models/daily_record.dart';
import '../../providers/app_state.dart';

Future<void> showDailyEntrySheet(BuildContext context,
    {DailyRecord? existing}) {
  return showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: AppColors.white,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (_) => DailyEntrySheet(existing: existing),
  );
}

class DailyEntrySheet extends StatefulWidget {
  const DailyEntrySheet({super.key, this.existing});

  final DailyRecord? existing;

  @override
  State<DailyEntrySheet> createState() => _DailyEntrySheetState();
}

class _DailyEntrySheetState extends State<DailyEntrySheet> {
  late DateTime _date;
  final _feed = TextEditingController();
  final _eggs = TextEditingController();
  final _mort = TextEditingController();
  final _culls = TextEditingController();
  final _weight = TextEditingController();
  final _remark = TextEditingController();
  bool _saving = false;
  bool _useTray = false;

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    _date = e?.date ?? DateTime.now();
    _feed.text = e?.feedKg.toString() ?? '';
    _eggs.text = e?.eggsCollected.toString() ?? '';
    _mort.text = e?.mortality.toString() ?? '';
    _culls.text = e?.culls.toString() ?? '';
    _weight.text = e?.bodyWeightGm?.toString() ?? '';
    _remark.text = e?.remark ?? '';
  }

  @override
  void dispose() {
    _feed.dispose();
    _eggs.dispose();
    _mort.dispose();
    _culls.dispose();
    _weight.dispose();
    _remark.dispose();
    super.dispose();
  }

  int get _eggTotal {
    final n = int.tryParse(_eggs.text.trim()) ?? 0;
    if (n <= 0) return 0;
    return _useTray ? n * AppConstants.eggsPerTray : n;
  }

  Future<void> _save() async {
    setState(() => _saving = true);
    try {
      final trays = int.tryParse(_eggs.text.trim()) ?? 0;
      var remark = _remark.text.trim();
      if (_useTray && trays > 0) {
        final trayNote = '$trays tray(s) × ${AppConstants.eggsPerTray}';
        remark = remark.isEmpty ? trayNote : '$remark · $trayNote';
      }
      final state = context.read<AppState>();
      final ok = await guard(context, () => state.saveDailyRecord(
            date: _date,
            feedKg: double.tryParse(_feed.text.trim()) ?? 0,
            eggs: _eggTotal,
            mortality: int.tryParse(_mort.text.trim()) ?? 0,
            culls: int.tryParse(_culls.text.trim()) ?? 0,
            bodyWeightGm: double.tryParse(_weight.text.trim()),
            remark: remark.isEmpty ? null : remark,
            existing: widget.existing,
          ));
      if (ok && mounted) Navigator.pop(context);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = context.watch<LocaleProvider>().t;
    final flock = context.watch<AppState>().selectedFlock;
    final age = flock?.ageInDays(_date) ?? 0;
    final bottom = MediaQuery.of(context).viewInsets.bottom;
    final trays = int.tryParse(_eggs.text.trim()) ?? 0;

    return Padding(
      padding: EdgeInsets.fromLTRB(16, 16, 16, 16 + bottom),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              t('daily_flock_entry'),
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 4),
            Text(
              t('age_auto_hint', {'age': '$age'}),
              style: const TextStyle(color: AppColors.textSecondary),
            ),
            const SizedBox(height: 16),
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(t('date')),
              subtitle: Text(DateFormat('dd MMM yyyy').format(_date)),
              trailing: const Icon(Icons.calendar_today_outlined),
              onTap: () async {
                final d = await showDatePicker(
                  context: context,
                  initialDate: _date,
                  firstDate: flock?.hatchDate ?? DateTime(2018),
                  lastDate: DateTime.now().add(const Duration(days: 1)),
                );
                if (d != null) setState(() => _date = d);
              },
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _feed,
              decoration: InputDecoration(
                labelText: t('feed_in_kg'),
                helperText: t('feed_helper'),
              ),
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
            ),
            const SizedBox(height: 12),
            Text(
              t('entry_mode'),
              style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
            ),
            const SizedBox(height: 8),
            SegmentedButton<bool>(
              segments: [
                ButtonSegment(
                  value: false,
                  label: Text(t('egg_count')),
                ),
                ButtonSegment(
                  value: true,
                  label: Text(t('tray')),
                ),
              ],
              selected: {_useTray},
              onSelectionChanged: (s) => setState(() => _useTray = s.first),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _eggs,
              decoration: InputDecoration(
                labelText: _useTray ? t('trays') : t('eggs_collected'),
                helperText: _useTray ? t('tray_hint') : t('eggs_helper'),
              ),
              keyboardType: TextInputType.number,
              onChanged: (_) => setState(() {}),
            ),
            if (_useTray && trays > 0) ...[
              const SizedBox(height: 8),
              Text(
                t('eggs_from_trays', {
                  'trays': '$trays',
                  'eggs': '$_eggTotal',
                }),
                style: const TextStyle(
                  fontWeight: FontWeight.w600,
                  color: AppColors.primary,
                ),
              ),
            ],
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _mort,
                    decoration: InputDecoration(labelText: t('mortality')),
                    keyboardType: TextInputType.number,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextField(
                    controller: _culls,
                    decoration: InputDecoration(labelText: t('culls')),
                    keyboardType: TextInputType.number,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _weight,
              decoration: InputDecoration(labelText: t('body_weight_gm')),
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _remark,
              decoration: InputDecoration(labelText: t('remark')),
              maxLines: 2,
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: _saving ? null : _save,
              child: Text(_saving ? t('saving') : t('save_entry')),
            ),
          ],
        ),
      ),
    );
  }
}
