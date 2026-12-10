import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/i18n/locale_provider.dart';
import '../../../core/utils/guard.dart';
import '../../providers/app_state.dart';

class AddFarmScreen extends StatefulWidget {
  const AddFarmScreen({super.key});

  @override
  State<AddFarmScreen> createState() => _AddFarmScreenState();
}

class _AddFarmScreenState extends State<AddFarmScreen> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _location = TextEditingController();
  final _owner = TextEditingController();
  final _phone = TextEditingController();
  bool _saving = false;

  @override
  void dispose() {
    _name.dispose();
    _location.dispose();
    _owner.dispose();
    _phone.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    try {
      final state = context.read<AppState>();
      final ok = await guard(context, () => state.addFarm(
            name: _name.text,
            location: _location.text,
            ownerName: _owner.text,
            phone: _phone.text,
          ));
      if (ok && mounted) Navigator.of(context).pop();
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = context.watch<LocaleProvider>().t;
    return Scaffold(
      appBar: AppBar(title: Text(t('add_farm'))),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: _name,
              decoration: InputDecoration(
                labelText: '${t('farm_name')} *',
                hintText: t('farm_example'),
              ),
              textCapitalization: TextCapitalization.words,
              validator: (v) =>
                  (v == null || v.trim().isEmpty) ? t('required') : null,
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _location,
              decoration: InputDecoration(
                labelText: t('location'),
                hintText: t('village_hint'),
              ),
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _owner,
              decoration: InputDecoration(labelText: t('owner_name')),
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _phone,
              decoration: InputDecoration(labelText: t('phone')),
              keyboardType: TextInputType.phone,
            ),
            const SizedBox(height: 28),
            ElevatedButton(
              onPressed: _saving ? null : _save,
              child: Text(_saving ? t('saving') : t('save_farm')),
            ),
          ],
        ),
      ),
    );
  }
}
