import 'dart:convert';
import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/i18n/locale_provider.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/donate_helper.dart';
import '../../../domain/services/export_service.dart';
import '../../providers/app_state.dart';
import '../../widgets/common_widgets.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final locale = context.watch<LocaleProvider>();
    final t = locale.t;

    return Scaffold(
      appBar: AppBar(title: Text(t('settings_backup'))),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          SectionHeader(title: t('language')),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.border),
            ),
            child: Wrap(
              spacing: 8,
              children: [
                ChoiceChip(
                  label: Text(t('english')),
                  selected: locale.code == 'en',
                  onSelected: (_) => locale.setLocale('en'),
                ),
                ChoiceChip(
                  label: Text(t('hindi')),
                  selected: locale.code == 'hi',
                  onSelected: (_) => locale.setLocale('hi'),
                ),
                ChoiceChip(
                  label: Text(t('gujarati')),
                  selected: locale.code == 'gu',
                  onSelected: (_) => locale.setLocale('gu'),
                ),
              ],
            ),
          ),
          SectionHeader(title: t('about_developer')),
          ListTile(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
              side: const BorderSide(color: AppColors.border),
            ),
            tileColor: AppColors.white,
            leading: const Icon(Icons.volunteer_activism,
                color: Color(0xFFE8A317)),
            title: Text(t('donate_developer')),
            subtitle: Text(t('donate_subtitle')),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => DonateHelper.openUpi(context, locale),
          ),
          const SizedBox(height: 10),
          ListTile(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
              side: const BorderSide(color: AppColors.border),
            ),
            tileColor: AppColors.white,
            leading: const Icon(Icons.info_outline, color: AppColors.primary),
            title: Text(t('about_developer')),
            subtitle: const Text('Muzahid Vakaliya'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => Navigator.of(context).pushNamed('/about'),
          ),
          SectionHeader(title: t('data_storage')),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.border),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${t('active_source')}: ${state.repo.activeSourceName}',
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 8),
                Text(
                  t('storage_help'),
                  style: const TextStyle(
                      color: AppColors.textSecondary, fontSize: 13),
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  children: [
                    ChoiceChip(
                      label: Text(t('local')),
                      selected: state.repo.backend == DataBackend.local,
                      onSelected: (_) =>
                          state.setBackend(DataBackend.local),
                    ),
                    ChoiceChip(
                      label: Text(t('drive_backup')),
                      selected: state.repo.backend == DataBackend.drive,
                      onSelected: (_) =>
                          state.setBackend(DataBackend.drive),
                    ),
                    ChoiceChip(
                      label: Text(t('api_mongo_soon')),
                      selected: state.repo.backend == DataBackend.api,
                      onSelected: (_) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text(t('api_not_ready'))),
                        );
                      },
                    ),
                  ],
                ),
              ],
            ),
          ),
          SectionHeader(title: t('backup_drive')),
          ListTile(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
              side: const BorderSide(color: AppColors.border),
            ),
            tileColor: AppColors.white,
            leading: const Icon(Icons.cloud_upload_outlined,
                color: AppColors.primary),
            title: Text(t('export_backup')),
            subtitle: Text(t('export_backup_sub')),
            onTap: () async {
              final json = await state.exportBackupJson();
              await ExportService.exportJsonBackup(json);
            },
          ),
          const SizedBox(height: 10),
          ListTile(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
              side: const BorderSide(color: AppColors.border),
            ),
            tileColor: AppColors.white,
            leading: const Icon(Icons.cloud_download_outlined,
                color: AppColors.primary),
            title: Text(t('import_backup')),
            subtitle: Text(t('import_backup_sub')),
            onTap: () async {
              final result = await FilePicker.platform.pickFiles(
                type: FileType.custom,
                allowedExtensions: ['json'],
              );
              if (result == null || result.files.isEmpty) return;
              final path = result.files.single.path;
              if (path == null) return;
              final raw = await File(path).readAsString();
              jsonDecode(raw);
              if (!context.mounted) return;
              final ok = await showDialog<bool>(
                context: context,
                builder: (_) => AlertDialog(
                  title: Text(t('restore_title')),
                  content: Text(t('restore_message')),
                  actions: [
                    TextButton(
                        onPressed: () => Navigator.pop(context, false),
                        child: Text(t('cancel'))),
                    ElevatedButton(
                        onPressed: () => Navigator.pop(context, true),
                        child: Text(t('restore'))),
                  ],
                ),
              );
              if (ok == true) {
                await state.importBackupJson(raw);
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text(t('backup_restored'))),
                  );
                }
              }
            },
          ),
          SectionHeader(title: t('mongo_map')),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.border),
            ),
            child: Text(
              t('mongo_map_body'),
              style: const TextStyle(height: 1.4, fontSize: 13),
            ),
          ),
        ],
      ),
    );
  }
}
