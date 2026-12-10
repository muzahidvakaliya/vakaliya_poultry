import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/utils/guard.dart';
import '../../../core/i18n/locale_provider.dart';
import '../../../core/theme/app_theme.dart';
import '../../providers/app_state.dart';

Future<void> showFeedPurchaseSheet(BuildContext context) => _show(context, const _FeedPurchaseSheet());

Future<void> showEggSaleSheet(BuildContext context) => _show(context, const _EggSaleSheet());

Future<void> _show(BuildContext context, Widget sheet) {
  return showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: AppColors.white,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (_) => sheet,
  );
}

double? _num(TextEditingController c) =>
    double.tryParse(c.text.trim().replaceAll(',', '.'));

class _DateTile extends StatelessWidget {
  const _DateTile({required this.date, required this.onChanged});

  final DateTime date;
  final ValueChanged<DateTime> onChanged;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      title: Text(DateFormat('dd MMM yyyy').format(date)),
      trailing: const Icon(Icons.calendar_today_outlined),
      onTap: () async {
        final d = await showDatePicker(
          context: context,
          initialDate: date,
          firstDate: DateTime(2018),
          lastDate: DateTime.now(),
        );
        if (d != null) onChanged(d);
      },
    );
  }
}

class _FeedPurchaseSheet extends StatefulWidget {
  const _FeedPurchaseSheet();

  @override
  State<_FeedPurchaseSheet> createState() => _FeedPurchaseSheetState();
}

class _FeedPurchaseSheetState extends State<_FeedPurchaseSheet> {
  DateTime _date = DateTime.now();
  final _kg = TextEditingController();
  final _price = TextEditingController();
  final _note = TextEditingController();
  bool _saving = false;

  @override
  void dispose() {
    _kg.dispose();
    _price.dispose();
    _note.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = context.watch<LocaleProvider>().t;
    final stock = context.watch<AppState>().feedStockKg;
    final bottom = MediaQuery.of(context).viewInsets.bottom;
    final kg = _num(_kg) ?? 0;
    return Padding(
      padding: EdgeInsets.fromLTRB(16, 16, 16, 16 + bottom),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(t('add_feed_stock'),
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
          Text('${t('feed_stock')}: ${stock.toStringAsFixed(1)} kg',
              style: const TextStyle(color: AppColors.textSecondary)),
          _DateTile(date: _date, onChanged: (d) => setState(() => _date = d)),
          TextField(
            controller: _kg,
            autofocus: true,
            decoration: InputDecoration(labelText: '${t('feed_kg_bought')} *'),
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            onChanged: (_) => setState(() {}),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _price,
            decoration: InputDecoration(labelText: t('price_per_kg')),
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _note,
            decoration: InputDecoration(labelText: t('remark')),
          ),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: _saving || kg <= 0
                ? null
                : () async {
                    setState(() => _saving = true);
                    final state = context.read<AppState>();
                    final ok = await guard(context, () => state.addFeedPurchase(
                          kg: kg,
                          pricePerKg: _num(_price),
                          date: _date,
                          note: _note.text.trim().isEmpty ? null : _note.text.trim(),
                        ));
                    if (!context.mounted) return;
                    if (ok) {
                      Navigator.pop(context);
                    } else {
                      setState(() => _saving = false);
                    }
                  },
            child: Text(_saving ? t('saving') : t('add_feed_stock')),
          ),
        ],
      ),
    );
  }
}

class _EggSaleSheet extends StatefulWidget {
  const _EggSaleSheet();

  @override
  State<_EggSaleSheet> createState() => _EggSaleSheetState();
}

class _EggSaleSheetState extends State<_EggSaleSheet> {
  DateTime _date = DateTime.now();
  final _count = TextEditingController();
  final _price = TextEditingController();
  final _note = TextEditingController();
  bool _useTray = false;
  bool _saving = false;

  @override
  void dispose() {
    _count.dispose();
    _price.dispose();
    _note.dispose();
    super.dispose();
  }

  int get _eggs {
    final n = int.tryParse(_count.text.trim()) ?? 0;
    if (n <= 0) return 0;
    return _useTray ? n * AppConstants.eggsPerTray : n;
  }

  @override
  Widget build(BuildContext context) {
    final t = context.watch<LocaleProvider>().t;
    final stock = context.watch<AppState>().eggStock;
    final bottom = MediaQuery.of(context).viewInsets.bottom;
    final eggs = _eggs;
    return Padding(
      padding: EdgeInsets.fromLTRB(16, 16, 16, 16 + bottom),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(t('sell_eggs'),
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
          Text('${t('egg_stock')}: $stock',
              style: const TextStyle(color: AppColors.textSecondary)),
          _DateTile(date: _date, onChanged: (d) => setState(() => _date = d)),
          SegmentedButton<bool>(
            segments: [
              ButtonSegment(value: false, label: Text(t('egg_count'))),
              ButtonSegment(value: true, label: Text(t('tray'))),
            ],
            selected: {_useTray},
            onSelectionChanged: (s) => setState(() => _useTray = s.first),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _count,
            autofocus: true,
            decoration: InputDecoration(
              labelText: _useTray ? '${t('trays')} *' : '${t('eggs_sold')} *',
              helperText: _useTray && eggs > 0 ? '= $eggs' : null,
            ),
            keyboardType: TextInputType.number,
            onChanged: (_) => setState(() {}),
          ),
          if (eggs > stock)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(t('eggs_more_than_stock', {'eggs': '$stock'}),
                  style: const TextStyle(color: AppColors.danger)),
            ),
          const SizedBox(height: 12),
          TextField(
            controller: _price,
            decoration: InputDecoration(labelText: t('price_per_egg')),
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _note,
            decoration: InputDecoration(labelText: t('remark')),
          ),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: _saving || eggs <= 0
                ? null
                : () async {
                    setState(() => _saving = true);
                    final state = context.read<AppState>();
                    final ok = await guard(context, () => state.sellEggs(
                          eggs: eggs,
                          pricePerEgg: _num(_price),
                          date: _date,
                          note: _note.text.trim().isEmpty ? null : _note.text.trim(),
                        ));
                    if (!context.mounted) return;
                    if (ok) {
                      Navigator.pop(context);
                    } else {
                      setState(() => _saving = false);
                    }
                  },
            child: Text(_saving ? t('saving') : t('sell_eggs')),
          ),
        ],
      ),
    );
  }
}
