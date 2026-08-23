import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';

import '../constants/app_constants.dart';
import '../i18n/locale_provider.dart';

class DonateHelper {
  static Future<void> openUpi(BuildContext context, LocaleProvider locale) async {
    final uri = Uri.parse(AppConstants.donateUpiUrl);
    try {
      final launched = await launchUrl(
        uri,
        mode: LaunchMode.externalApplication,
      );
      if (!launched && context.mounted) {
        await _fallback(context, locale);
      }
    } catch (_) {
      if (context.mounted) await _fallback(context, locale);
    }
  }

  static Future<void> _fallback(
      BuildContext context, LocaleProvider locale) async {
    await Clipboard.setData(
      const ClipboardData(text: AppConstants.donateUpiId),
    );
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(locale.t('donate_upi_copied'))),
    );
  }
}
