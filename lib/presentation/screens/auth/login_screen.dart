import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/i18n/locale_provider.dart';
import '../../../core/theme/app_theme.dart';
import '../../providers/auth_state.dart';

/// Log in or create an account. All farm data is kept on the server under this account.
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _form = GlobalKey<FormState>();
  bool _register = false;
  bool _busy = false;
  bool _showPassword = false;
  String? _error;

  final _username = TextEditingController();
  final _password = TextEditingController();
  final _firstName = TextEditingController();
  final _lastName = TextEditingController();
  final _phone = TextEditingController();
  final _email = TextEditingController();
  late final TextEditingController _server;

  @override
  void initState() {
    super.initState();
    _server = TextEditingController(text: context.read<AuthState>().serverUrl);
  }

  @override
  void dispose() {
    for (final c in [_username, _password, _firstName, _lastName, _phone, _email, _server]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_form.currentState!.validate()) return;
    final auth = context.read<AuthState>();
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      if (_server.text.trim() != auth.serverUrl) await auth.setServerUrl(_server.text);
      if (_register) {
        await auth.register(
          firstName: _firstName.text,
          lastName: _lastName.text,
          phoneNumber: _phone.text,
          email: _email.text,
          password: _password.text,
        );
      } else {
        await auth.login(_username.text, _password.text);
      }
    } catch (e) {
      if (mounted) setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final locale = context.watch<LocaleProvider>();
    final t = locale.t;
    String? required(String? v) => v == null || v.trim().isEmpty ? t('required') : null;

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Form(
                key: _form,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Icon(Icons.egg_alt, size: 56, color: AppColors.primary),
                    const SizedBox(height: 8),
                    Text(t('app_name'),
                        textAlign: TextAlign.center,
                        style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800)),
                    Text(_register ? t('create_account_sub') : t('login_sub'),
                        textAlign: TextAlign.center,
                        style: const TextStyle(color: AppColors.textSecondary)),
                    const SizedBox(height: 16),
                    Wrap(
                      alignment: WrapAlignment.center,
                      spacing: 8,
                      children: [
                        for (final code in ['en', 'hi', 'gu'])
                          ChoiceChip(
                            label: Text(t(code == 'en' ? 'english' : code == 'hi' ? 'hindi' : 'gujarati')),
                            selected: locale.code == code,
                            onSelected: (_) => locale.setLocale(code),
                          ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    if (_register) ...[
                      TextFormField(
                        controller: _firstName,
                        decoration: InputDecoration(labelText: '${t('first_name')} *'),
                        validator: required,
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _lastName,
                        decoration: InputDecoration(labelText: t('last_name')),
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _phone,
                        decoration: InputDecoration(labelText: '${t('mobile_number')} *'),
                        keyboardType: TextInputType.phone,
                        validator: (v) => RegExp(r'^[0-9]{10,15}$').hasMatch(v?.trim() ?? '')
                            ? null
                            : t('mobile_invalid'),
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _email,
                        decoration: InputDecoration(labelText: t('email_optional')),
                        keyboardType: TextInputType.emailAddress,
                      ),
                    ] else
                      TextFormField(
                        controller: _username,
                        decoration: InputDecoration(labelText: t('login_username')),
                        keyboardType: TextInputType.emailAddress,
                        autofillHints: const [AutofillHints.username],
                        validator: required,
                      ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _password,
                      obscureText: !_showPassword,
                      decoration: InputDecoration(
                        labelText: _register ? t('password_min') : t('password'),
                        suffixIcon: IconButton(
                          icon: Icon(_showPassword ? Icons.visibility_off : Icons.visibility),
                          onPressed: () => setState(() => _showPassword = !_showPassword),
                        ),
                      ),
                      autofillHints: const [AutofillHints.password],
                      validator: (v) => _register && (v ?? '').length < 8
                          ? t('password_min')
                          : required(v),
                      onFieldSubmitted: (_) => _submit(),
                    ),
                    if (_error != null) ...[
                      const SizedBox(height: 12),
                      Text(_error!, style: const TextStyle(color: AppColors.danger)),
                    ],
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: _busy ? null : _submit,
                      style: ElevatedButton.styleFrom(minimumSize: const Size.fromHeight(50)),
                      child: Text(_busy
                          ? t('please_wait')
                          : _register
                              ? t('create_account')
                              : t('login')),
                    ),
                    TextButton(
                      onPressed: _busy
                          ? null
                          : () => setState(() {
                                _register = !_register;
                                _error = null;
                              }),
                      child: Text(_register ? t('have_account') : t('no_account')),
                    ),
                    Theme(
                      data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
                      child: ExpansionTile(
                        tilePadding: EdgeInsets.zero,
                        title: Text(t('server_settings'),
                            style: const TextStyle(fontSize: 14, color: AppColors.textSecondary)),
                        children: [
                          TextField(
                            controller: _server,
                            decoration: InputDecoration(
                              labelText: t('server_address'),
                              helperText: t('server_address_hint'),
                              helperMaxLines: 3,
                            ),
                            keyboardType: TextInputType.url,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
