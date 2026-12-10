import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/utils/guard.dart';
import '../../../core/i18n/locale_provider.dart';
import '../../../core/theme/app_theme.dart';
import '../../providers/app_state.dart';

Future<void> showMortalitySheet(BuildContext context) {
  return showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: AppColors.white,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (_) => const _MortalitySheet(),
  );
}

Future<void> showEggsSheet(BuildContext context) {
  return showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: AppColors.white,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (_) => const _EggsSheet(),
  );
}

class _MortalitySheet extends StatefulWidget {
  const _MortalitySheet();

  @override
  State<_MortalitySheet> createState() => _MortalitySheetState();
}

class _MortalitySheetState extends State<_MortalitySheet> {
  DateTime _date = DateTime.now();
  final _mort = TextEditingController();
  final _culls = TextEditingController(text: '0');
  final _remark = TextEditingController();
  bool _saving = false;

  @override
  void dispose() {
    _mort.dispose();
    _culls.dispose();
    _remark.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = context.watch<LocaleProvider>().t;
    final bottom = MediaQuery.of(context).viewInsets.bottom;
    return Padding(
      padding: EdgeInsets.fromLTRB(16, 16, 16, 16 + bottom),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(t('add_mortality_title'),
              style:
                  const TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
          const SizedBox(height: 12),
          ListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(DateFormat('dd MMM yyyy').format(_date)),
            trailing: const Icon(Icons.calendar_today_outlined),
            onTap: () async {
              final d = await showDatePicker(
                context: context,
                initialDate: _date,
                firstDate: DateTime(2018),
                lastDate: DateTime.now(),
              );
              if (d != null) setState(() => _date = d);
            },
          ),
          TextField(
            controller: _mort,
            decoration: InputDecoration(labelText: '${t('mortality')} *'),
            keyboardType: TextInputType.number,
            autofocus: true,
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _culls,
            decoration: InputDecoration(labelText: t('culls')),
            keyboardType: TextInputType.number,
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _remark,
            decoration: InputDecoration(labelText: t('remark')),
          ),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: _saving
                ? null
                : () async {
                    final m = int.tryParse(_mort.text.trim()) ?? 0;
                    if (m <= 0 &&
                        (int.tryParse(_culls.text.trim()) ?? 0) <= 0) {
                      return;
                    }
                    setState(() => _saving = true);
                    final state = context.read<AppState>();
                    final ok = await guard(context, () => state.addMortality(
                          date: _date,
                          mortality: m,
                          culls: int.tryParse(_culls.text.trim()) ?? 0,
                          remark: _remark.text.trim().isEmpty
                              ? null
                              : _remark.text.trim(),
                        ));
                    if (!context.mounted) return;
                    if (ok) {
                      Navigator.pop(context);
                    } else {
                      setState(() => _saving = false);
                    }
                  },
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.danger),
            child: Text(_saving ? t('saving') : t('save_mortality')),
          ),
        ],
      ),
    );
  }
}

class _EggsSheet extends StatefulWidget {
  const _EggsSheet();

  @override
  State<_EggsSheet> createState() => _EggsSheetState();
}

class _EggsSheetState extends State<_EggsSheet> {
  DateTime _date = DateTime.now();
  final _value = TextEditingController();
  final _remark = TextEditingController();
  bool _saving = false;
  /// true = trays (×30), false = raw egg count
  bool _useTray = false;

  @override
  void dispose() {
    _value.dispose();
    _remark.dispose();
    super.dispose();
  }

  int get _eggTotal {
    final n = int.tryParse(_value.text.trim()) ?? 0;
    if (n <= 0) return 0;
    return _useTray ? n * AppConstants.eggsPerTray : n;
  }

  @override
  Widget build(BuildContext context) {
    final t = context.watch<LocaleProvider>().t;
    final bottom = MediaQuery.of(context).viewInsets.bottom;
    final summary = context.watch<AppState>().flockSummary;
    final trays = int.tryParse(_value.text.trim()) ?? 0;

    return Padding(
      padding: EdgeInsets.fromLTRB(16, 16, 16, 16 + bottom),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(t('add_eggs_title'),
              style:
                  const TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
          if (summary != null)
            Text(
              t('birds_prod_hint', {'count': '${summary.birdsInHand}'}),
              style: const TextStyle(color: AppColors.textSecondary),
            ),
          const SizedBox(height: 12),
          ListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(DateFormat('dd MMM yyyy').format(_date)),
            trailing: const Icon(Icons.calendar_today_outlined),
            onTap: () async {
              final d = await showDatePicker(
                context: context,
                initialDate: _date,
                firstDate: DateTime(2018),
                lastDate: DateTime.now(),
              );
              if (d != null) setState(() => _date = d);
            },
          ),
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
                icon: const Icon(Icons.egg_outlined, size: 18),
              ),
              ButtonSegment(
                value: true,
                label: Text(t('tray')),
                icon: const Icon(Icons.grid_view_outlined, size: 18),
              ),
            ],
            selected: {_useTray},
            onSelectionChanged: (s) => setState(() => _useTray = s.first),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _value,
            decoration: InputDecoration(
              labelText: _useTray
                  ? '${t('trays')} *'
                  : '${t('eggs_collected')} *',
              helperText: _useTray ? t('tray_hint') : null,
            ),
            keyboardType: TextInputType.number,
            autofocus: true,
            onChanged: (_) => setState(() {}),
          ),
          if (_useTray && trays > 0) ...[
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.chip,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                t('eggs_from_trays', {
                  'trays': '$trays',
                  'eggs': '$_eggTotal',
                }),
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
            ),
          ],
          const SizedBox(height: 12),
          TextField(
            controller: _remark,
            decoration: InputDecoration(labelText: t('remark')),
          ),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: _saving
                ? null
                : () async {
                    final eggs = _eggTotal;
                    if (eggs <= 0) return;
                    setState(() => _saving = true);
                    final remarkExtra = _useTray
                        ? '$trays tray(s) × ${AppConstants.eggsPerTray}'
                        : null;
                    final remark = [
                      if (_remark.text.trim().isNotEmpty) _remark.text.trim(),
                      if (remarkExtra != null) remarkExtra,
                    ].join(' · ');
                    final state = context.read<AppState>();
                    final ok = await guard(context, () => state.addEggs(
                          date: _date,
                          eggs: eggs,
                          remark: remark.isEmpty ? null : remark,
                        ));
                    if (!context.mounted) return;
                    if (ok) {
                      Navigator.pop(context);
                    } else {
                      setState(() => _saving = false);
                    }
                  },
            child: Text(_saving ? t('saving') : t('save_eggs')),
          ),
        ],
      ),
    );
  }
}
