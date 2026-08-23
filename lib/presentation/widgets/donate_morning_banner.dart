import 'dart:async';

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/i18n/locale_provider.dart';
import '../../core/utils/donate_helper.dart';

/// Yellow morning donate strip on the home (farms) page.
/// Shows once per calendar day; X closes it; auto-closes after 1 minute.
class DonateMorningBanner extends StatefulWidget {
  const DonateMorningBanner({super.key});

  @override
  State<DonateMorningBanner> createState() => _DonateMorningBannerState();
}

class _DonateMorningBannerState extends State<DonateMorningBanner> {
  static const _prefKey = 'donate_banner_dismissed_day';

  bool _visible = false;
  bool _loaded = false;
  Timer? _autoClose;

  @override
  void initState() {
    super.initState();
    _checkShouldShow();
  }

  @override
  void dispose() {
    _autoClose?.cancel();
    super.dispose();
  }

  Future<void> _checkShouldShow() async {
    final prefs = await SharedPreferences.getInstance();
    final today = DateFormat('yyyy-MM-dd').format(DateTime.now());
    final dismissed = prefs.getString(_prefKey);
    final show = dismissed != today;
    if (!mounted) return;
    setState(() {
      _visible = show;
      _loaded = true;
    });
    if (show) {
      _autoClose?.cancel();
      _autoClose = Timer(const Duration(minutes: 1), _dismiss);
    }
  }

  Future<void> _dismiss() async {
    _autoClose?.cancel();
    final prefs = await SharedPreferences.getInstance();
    final today = DateFormat('yyyy-MM-dd').format(DateTime.now());
    await prefs.setString(_prefKey, today);
    if (mounted) setState(() => _visible = false);
  }

  @override
  Widget build(BuildContext context) {
    if (!_loaded || !_visible) return const SizedBox.shrink();
    final locale = context.watch<LocaleProvider>();
    final t = locale.t;

    return Material(
      color: const Color(0xFFFFF3B0),
      child: SafeArea(
        bottom: false,
        child: InkWell(
          onTap: () => DonateHelper.openUpi(context, locale),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(12, 8, 4, 8),
            child: Row(
              children: [
                const Icon(Icons.volunteer_activism,
                    color: Color(0xFF8A6D00), size: 20),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    t('donate_banner'),
                    style: const TextStyle(
                      color: Color(0xFF5C4A00),
                      fontWeight: FontWeight.w600,
                      fontSize: 13,
                    ),
                  ),
                ),
                TextButton(
                  onPressed: () => DonateHelper.openUpi(context, locale),
                  style: TextButton.styleFrom(
                    foregroundColor: const Color(0xFF8A6D00),
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    minimumSize: Size.zero,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                  child: Text(
                    t('donate_now'),
                    style: const TextStyle(
                        fontWeight: FontWeight.w700, fontSize: 13),
                  ),
                ),
                IconButton(
                  tooltip: t('close'),
                  icon: const Icon(Icons.close, size: 20),
                  color: const Color(0xFF5C4A00),
                  visualDensity: VisualDensity.compact,
                  onPressed: _dismiss,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
