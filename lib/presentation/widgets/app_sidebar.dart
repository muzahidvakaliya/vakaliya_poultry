import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/i18n/locale_provider.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/donate_helper.dart';
import '../providers/auth_state.dart';
import 'account_actions.dart';
import 'auth_image.dart';

/// The app's settings menu. A slide-out drawer on phones; on wide screens it is shown
/// permanently on the left of the farms screen ([permanent] = true).
class AppSidebar extends StatelessWidget {
  const AppSidebar({super.key, this.permanent = false});

  final bool permanent;

  @override
  Widget build(BuildContext context) {
    final locale = context.watch<LocaleProvider>();
    final t = locale.t;
    final auth = context.watch<AuthState>();
    final user = auth.user;
    final name = '${user?.firstName ?? ''} ${user?.lastName ?? ''}'.trim();
    final contact = (user?.phoneNumber?.isNotEmpty ?? false) ? user!.phoneNumber! : (user?.email ?? '');

    /// Runs a menu action. On phones the drawer closes first; the action then runs on the
    /// navigator's context, which (unlike the closed drawer's) stays alive for its dialogs.
    void run(Future<void> Function(BuildContext) action) {
      final navigator = Navigator.of(context);
      if (!permanent) navigator.pop();
      action(navigator.context);
    }

    final menu = ListView(
      padding: EdgeInsets.zero,
      children: [
        Container(
          padding: EdgeInsets.fromLTRB(16, 16 + (permanent ? 0 : MediaQuery.of(context).padding.top), 16, 16),
          color: AppColors.primary,
          child: Row(
            children: [
              Semantics(
                button: true,
                label: t('change_photo'),
                child: InkWell(
                  customBorder: const CircleBorder(),
                  onTap: () => AccountActions.changeProfilePhoto(context),
                  child: Stack(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(2),
                        decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
                        child: AuthImage(
                          photoId: user?.photoId,
                          size: 52,
                          circle: true,
                          initial: name.isEmpty ? '?' : name[0].toUpperCase(),
                        ),
                      ),
                      Positioned(
                        right: 0,
                        bottom: 0,
                        child: Container(
                          padding: const EdgeInsets.all(4),
                          decoration: const BoxDecoration(color: AppColors.accent, shape: BoxShape.circle),
                          child: const Icon(Icons.photo_camera, size: 12, color: Colors.white),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(name.isEmpty ? t('app_name') : name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w700)),
                    Text('$contact · ${user?.role ?? ''}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(color: Colors.white.withValues(alpha: 0.85), fontSize: 13)),
                  ],
                ),
              ),
            ],
          ),
        ),
        _Section(t('language')),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Wrap(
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
        ),
        _Section(t('your_data')),
        ListTile(
          leading: const Icon(Icons.ios_share_outlined, color: AppColors.primary),
          title: Text(t('export_backup')),
          subtitle: Text(t('export_server_sub'), maxLines: 2, overflow: TextOverflow.ellipsis),
          onTap: () => run(AccountActions.exportData),
        ),
        ListTile(
          leading: const Icon(Icons.cloud_upload_outlined, color: AppColors.primary),
          title: Text(t('upload_old_data')),
          subtitle: Text(t('upload_old_data_sub'), maxLines: 2, overflow: TextOverflow.ellipsis),
          onTap: () => run(AccountActions.uploadOldData),
        ),
        _Section(t('about_developer')),
        ListTile(
          leading: const Icon(Icons.info_outline, color: AppColors.primary),
          title: Text(t('about_developer')),
          onTap: () => run((c) => Navigator.of(c).pushNamed('/about')),
        ),
        ListTile(
          leading: const Icon(Icons.volunteer_activism, color: AppColors.accent),
          title: Text(t('donate_developer')),
          subtitle: Text(t('donate_subtitle')),
          onTap: () => run((c) => DonateHelper.openUpi(c, c.read<LocaleProvider>())),
        ),
        const Divider(),
        ListTile(
          dense: true,
          leading: const Icon(Icons.dns_outlined, size: 20, color: AppColors.textSecondary),
          title: Text(t('server_address'), style: const TextStyle(fontSize: 13)),
          subtitle: Text(auth.serverUrl, style: const TextStyle(fontSize: 12)),
        ),
        ListTile(
          leading: const Icon(Icons.logout, color: AppColors.danger),
          title: Text(t('logout'), style: const TextStyle(color: AppColors.danger, fontWeight: FontWeight.w600)),
          onTap: () => run(AccountActions.logout),
        ),
        const SizedBox(height: 16),
      ],
    );

    if (permanent) {
      return Material(
        color: AppColors.white,
        child: SizedBox(width: 300, child: menu),
      );
    }
    return Drawer(backgroundColor: AppColors.white, child: menu);
  }
}

class _Section extends StatelessWidget {
  const _Section(this.title);
  final String title;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 6),
      child: Text(title.toUpperCase(),
          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, letterSpacing: 0.6, color: AppColors.textSecondary)),
    );
  }
}
