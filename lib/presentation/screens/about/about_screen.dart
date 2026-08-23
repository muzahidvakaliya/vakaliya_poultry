import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/i18n/locale_provider.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/donate_helper.dart';
import '../../widgets/common_widgets.dart';

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  Future<void> _copy(BuildContext context, String text) async {
    await Clipboard.setData(ClipboardData(text: text));
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(text)),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = context.watch<LocaleProvider>().t;
    const year = AppConstants.copyrightYear;

    return Scaffold(
      appBar: AppBar(title: Text(t('about_developer'))),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF1B7A4E), Color(0xFF2E9B67)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  t('app_name'),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  '© $year ${AppConstants.copyrightOwner}',
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.9),
                  ),
                ),
                Text(
                  t('rights_reserved'),
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.85),
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),
          SectionHeader(title: t('about_app')),
          _Card(
            child: Text(
              t('about_app_body'),
              style: const TextStyle(height: 1.45),
            ),
          ),
          SectionHeader(title: t('donate_developer')),
          _Card(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  t('donate_subtitle'),
                  style: const TextStyle(color: AppColors.textSecondary),
                ),
                const SizedBox(height: 12),
                ElevatedButton.icon(
                  onPressed: () {
                    final locale = context.read<LocaleProvider>();
                    DonateHelper.openUpi(context, locale);
                  },
                  icon: const Icon(Icons.volunteer_activism),
                  label: Text(t('donate_now')),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFE8A317),
                    foregroundColor: Colors.white,
                  ),
                ),
              ],
            ),
          ),
          SectionHeader(title: t('developer')),
          _Card(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  AppConstants.developerName,
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 12),
                _ContactRow(
                  icon: Icons.email_outlined,
                  label: t('email'),
                  value: AppConstants.developerEmail,
                  onCopy: () => _copy(context, AppConstants.developerEmail),
                ),
                const Divider(height: 20),
                _ContactRow(
                  icon: Icons.phone_outlined,
                  label: t('mobile'),
                  value: AppConstants.developerMobile,
                  onCopy: () => _copy(context, AppConstants.developerMobile),
                ),
                const Divider(height: 20),
                _ContactRow(
                  icon: Icons.location_on_outlined,
                  label: t('office'),
                  value: AppConstants.developerOffice,
                  onCopy: () => _copy(context, AppConstants.developerOffice),
                ),
              ],
            ),
          ),
          SectionHeader(title: t('copyright')),
          _Card(
            child: Text(
              '© $year ${AppConstants.copyrightOwner} / ${AppConstants.developerName}.\n'
              '${t('rights_reserved')}\n\n'
              'BV 300 reference standards are based on Venkateshwara Hatcheries '
              'flock record guidelines for farmer management use.',
              style: const TextStyle(
                  height: 1.45, color: AppColors.textSecondary),
            ),
          ),
        ],
      ),
    );
  }
}

class _Card extends StatelessWidget {
  const _Card({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: child,
    );
  }
}

class _ContactRow extends StatelessWidget {
  const _ContactRow({
    required this.icon,
    required this.label,
    required this.value,
    this.onCopy,
  });

  final IconData icon;
  final String label;
  final String value;
  final VoidCallback? onCopy;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, color: AppColors.primary, size: 22),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label,
                  style: const TextStyle(
                      color: AppColors.textSecondary, fontSize: 12)),
              Text(value, style: const TextStyle(fontWeight: FontWeight.w600)),
            ],
          ),
        ),
        if (onCopy != null)
          IconButton(
            icon: const Icon(Icons.copy, size: 18),
            onPressed: onCopy,
          ),
      ],
    );
  }
}
