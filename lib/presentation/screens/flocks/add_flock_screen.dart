import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../../core/i18n/locale_provider.dart';
import '../../../core/utils/guard.dart';
import '../../../core/theme/app_theme.dart';
import '../../../data/models/farm.dart';
import '../../../data/models/flock.dart';
import '../../../data/reference/bv300_standards.dart';
import '../../providers/app_state.dart';

class AddFlockScreen extends StatefulWidget {
  const AddFlockScreen({super.key, required this.farm});

  final Farm farm;

  @override
  State<AddFlockScreen> createState() => _AddFlockScreenState();
}

class _AddFlockScreenState extends State<AddFlockScreen> {
  final _formKey = GlobalKey<FormState>();
  final _flockNo = TextEditingController();
  final _shedNo = TextEditingController();
  final _chicks = TextEditingController();
  final _avgWeight = TextEditingController();
  final _ageValue = TextEditingController(text: '1');

  /// true = day-old fresh chicks; false = bought at older age
  bool _freshChicks = true;
  bool _ageInWeeks = false;
  DateTime _arrivalDate = DateTime.now();
  late List<bool> _checklist;
  bool _saving = false;
  int _step = 0;

  @override
  void initState() {
    super.initState();
    _checklist = List.filled(Bv300Standards.disinfectionSteps.length, false);
  }

  @override
  void dispose() {
    _flockNo.dispose();
    _shedNo.dispose();
    _chicks.dispose();
    _avgWeight.dispose();
    _ageValue.dispose();
    super.dispose();
  }

  int get _ageAtPurchaseDays {
    if (_freshChicks) return 1;
    final v = int.tryParse(_ageValue.text.trim()) ?? 1;
    if (v < 1) return 1;
    return _ageInWeeks ? v * 7 : v;
  }

  DateTime get _hatchDate => Flock.hatchFromArrival(
        arrivalDate: _arrivalDate,
        ageAtPurchaseDays: _ageAtPurchaseDays,
      );

  int get _previewAgeDays {
    final now = DateTime.now();
    return now
            .difference(DateTime(
                _hatchDate.year, _hatchDate.month, _hatchDate.day))
            .inDays +
        1;
  }

  Future<void> _pickArrival() async {
    final d = await showDatePicker(
      context: context,
      initialDate: _arrivalDate,
      firstDate: DateTime(2018),
      lastDate: DateTime.now().add(const Duration(days: 7)),
    );
    if (d != null) setState(() => _arrivalDate = d);
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) {
      setState(() => _step = 0);
      return;
    }
    setState(() => _saving = true);
    try {
      final state = context.read<AppState>();
      Flock? flock;
      final ok = await guard(context, () async {
        flock = await state.addFlock(
            farmId: widget.farm.id,
            flockNo: _flockNo.text,
            shedNo: _shedNo.text,
            hatchDate: _hatchDate,
            purchaseDate: _arrivalDate,
            ageAtPurchaseDays: _ageAtPurchaseDays,
            chicksReceived: int.parse(_chicks.text.trim()),
            avgWeight: _avgWeight.text.trim().isEmpty
                ? null
                : double.tryParse(_avgWeight.text.trim()),
            disinfectionChecklist: _checklist,
          );
        await state.selectFlock(flock!);
      });
      if (ok && mounted) Navigator.of(context).pop();
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = context.watch<LocaleProvider>().t;
    return Scaffold(
      appBar: AppBar(title: Text(t('add_flock'))),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
            child: Row(
              children: [
                _StepChip(
                    label: t('details'), active: _step == 0, done: _step > 0),
                const SizedBox(width: 8),
                _StepChip(
                    label: t('disinfection'),
                    active: _step == 1,
                    done: false),
              ],
            ),
          ),
          Expanded(
            child: _step == 0 ? _detailsForm(t) : _disinfectionForm(t),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  if (_step == 1)
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => setState(() => _step = 0),
                        child: Text(t('back')),
                      ),
                    ),
                  if (_step == 1) const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: _saving
                          ? null
                          : () {
                              if (_step == 0) {
                                if (_formKey.currentState!.validate()) {
                                  setState(() => _step = 1);
                                }
                              } else {
                                _save();
                              }
                            },
                      child: Text(_step == 0
                          ? t('next')
                          : (_saving ? t('saving') : t('create_flock'))),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _detailsForm(String Function(String, [Map<String, String>?]) t) {
    final weeks = ((_previewAgeDays - 1) / 7).floor() + 1;
    return Form(
      key: _formKey,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          TextFormField(
            controller: _flockNo,
            decoration: InputDecoration(labelText: '${t('flock_no')} *'),
            validator: (v) =>
                (v == null || v.trim().isEmpty) ? t('required') : null,
          ),
          const SizedBox(height: 14),
          TextFormField(
            controller: _shedNo,
            decoration: InputDecoration(labelText: '${t('shed_no')} *'),
            validator: (v) =>
                (v == null || v.trim().isEmpty) ? t('required') : null,
          ),
          const SizedBox(height: 16),
          Text(
            t('bird_age_title'),
            style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
          ),
          const SizedBox(height: 4),
          Text(
            t('bird_age_hint'),
            style: const TextStyle(color: AppColors.textSecondary, fontSize: 13),
          ),
          const SizedBox(height: 10),
          SegmentedButton<bool>(
            segments: [
              ButtonSegment(
                value: true,
                label: Text(t('bird_age_fresh'), textAlign: TextAlign.center),
                icon: const Icon(Icons.egg_alt_outlined, size: 18),
              ),
              ButtonSegment(
                value: false,
                label: Text(t('bird_age_older'), textAlign: TextAlign.center),
                icon: const Icon(Icons.pets_outlined, size: 18),
              ),
            ],
            selected: {_freshChicks},
            onSelectionChanged: (s) =>
                setState(() => _freshChicks = s.first),
            style: const ButtonStyle(
              visualDensity: VisualDensity.compact,
              textStyle: WidgetStatePropertyAll(TextStyle(fontSize: 12)),
            ),
          ),
          const SizedBox(height: 14),
          ListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(t('arrival_date')),
            subtitle: Text(DateFormat('dd MMM yyyy').format(_arrivalDate)),
            trailing: const Icon(Icons.calendar_today_outlined),
            onTap: _pickArrival,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
              side: const BorderSide(color: AppColors.border),
            ),
          ),
          if (!_freshChicks) ...[
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _ageValue,
                    decoration: InputDecoration(
                      labelText: '${t('age_at_purchase')} *',
                    ),
                    keyboardType: TextInputType.number,
                    onChanged: (_) => setState(() {}),
                    validator: (v) {
                      if (_freshChicks) return null;
                      if (v == null || v.trim().isEmpty) return t('required');
                      if (int.tryParse(v.trim()) == null ||
                          int.parse(v.trim()) <= 0) {
                        return t('enter_valid_number');
                      }
                      return null;
                    },
                  ),
                ),
                const SizedBox(width: 10),
                SegmentedButton<bool>(
                  segments: [
                    ButtonSegment(
                        value: false, label: Text(t('age_unit_days'))),
                    ButtonSegment(
                        value: true, label: Text(t('age_unit_weeks'))),
                  ],
                  selected: {_ageInWeeks},
                  onSelectionChanged: (s) =>
                      setState(() => _ageInWeeks = s.first),
                ),
              ],
            ),
          ],
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.chip,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${t('computed_hatch')}: ${DateFormat('dd MMM yyyy').format(_hatchDate)}',
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 4),
                Text(
                  t('current_age_preview', {
                    'weeks': '$weeks',
                    'days': '$_previewAgeDays',
                  }),
                  style: const TextStyle(
                      fontSize: 13, color: AppColors.textSecondary),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          TextFormField(
            controller: _chicks,
            decoration:
                InputDecoration(labelText: '${t('birds_received')} *'),
            keyboardType: TextInputType.number,
            validator: (v) {
              if (v == null || v.trim().isEmpty) return t('required');
              if (int.tryParse(v.trim()) == null || int.parse(v.trim()) <= 0) {
                return t('enter_valid_number');
              }
              return null;
            },
          ),
          const SizedBox(height: 14),
          TextFormField(
            controller: _avgWeight,
            decoration: InputDecoration(labelText: t('avg_weight_gm')),
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
          ),
        ],
      ),
    );
  }

  Widget _disinfectionForm(String Function(String, [Map<String, String>?]) t) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text(
          t('disinfection_title'),
          style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16),
        ),
        const SizedBox(height: 4),
        Text(
          t('disinfection_hint'),
          style: const TextStyle(color: AppColors.textSecondary),
        ),
        const SizedBox(height: 12),
        ...List.generate(Bv300Standards.disinfectionSteps.length, (i) {
          return CheckboxListTile(
            value: _checklist[i],
            onChanged: (v) => setState(() => _checklist[i] = v ?? false),
            controlAffinity: ListTileControlAffinity.leading,
            contentPadding: EdgeInsets.zero,
            title: Text(
              '${i + 1}. ${Bv300Standards.disinfectionSteps[i]}',
              style: const TextStyle(fontSize: 13),
            ),
          );
        }),
      ],
    );
  }
}

class _StepChip extends StatelessWidget {
  const _StepChip({
    required this.label,
    required this.active,
    required this.done,
  });

  final String label;
  final bool active;
  final bool done;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color: active || done ? AppColors.chip : AppColors.white,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: active ? AppColors.primary : AppColors.border,
          ),
        ),
        child: Text(
          label,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontWeight: FontWeight.w600,
            color: active ? AppColors.primary : AppColors.textSecondary,
          ),
        ),
      ),
    );
  }
}
