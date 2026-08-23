import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

class LocaleProvider extends ChangeNotifier {
  static const _prefKey = 'app_locale';
  static const supported = ['en', 'hi', 'gu'];

  String _code = 'en';
  Map<String, String> _strings = {};
  bool ready = false;

  String get code => _code;

  Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getString(_prefKey);
    await setLocale(saved ?? 'en', persist: false);
    ready = true;
    notifyListeners();
  }

  Future<void> setLocale(String code, {bool persist = true}) async {
    final c = supported.contains(code) ? code : 'en';
    final raw = await rootBundle.loadString('assets/i18n/$c.json');
    final map = jsonDecode(raw) as Map<String, dynamic>;
    _strings = map.map((k, v) => MapEntry(k, '$v'));
    _code = c;
    if (persist) {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_prefKey, c);
    }
    notifyListeners();
  }

  String t(String key, [Map<String, String>? params]) {
    var value = _strings[key] ?? key;
    if (params != null) {
      params.forEach((k, v) {
        value = value.replaceAll('{$k}', v);
      });
    }
    return value;
  }
}
