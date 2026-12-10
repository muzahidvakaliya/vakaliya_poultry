import 'dart:convert';
import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/i18n/locale_provider.dart';
import '../../core/utils/guard.dart';
import '../../domain/services/export_service.dart';
import '../../domain/services/legacy_data.dart';
import '../providers/app_state.dart';
import '../../data/models/farm.dart';
import '../providers/auth_state.dart';
import 'photo_picker.dart';

/// Account actions used by the side menu.
class AccountActions {
  static Future<void> exportData(BuildContext context) {
    final state = context.read<AppState>();
    return guard(context, () async {
      final json = await state.exportBackupJson();
      await ExportService.exportJsonBackup(json);
    });
  }

  static Future<void> changeProfilePhoto(BuildContext context) async {
    final auth = context.read<AuthState>();
    final t = context.read<LocaleProvider>().t;
    final messenger = ScaffoldMessenger.of(context);
    await guard(context, () async {
      final choice = await PhotoPicker.show(context, canRemove: auth.user?.photoId != null);
      if (choice == PhotoAction.remove) {
        await auth.removePhoto();
      } else if (choice is PickedPhoto) {
        await auth.uploadPhoto(choice.bytes, choice.filename);
        messenger.showSnackBar(SnackBar(content: Text(t('photo_saved'))));
      }
    });
  }

  static Future<void> changeFarmPhoto(BuildContext context, Farm farm) async {
    final state = context.read<AppState>();
    final t = context.read<LocaleProvider>().t;
    final messenger = ScaffoldMessenger.of(context);
    await guard(context, () async {
      final choice = await PhotoPicker.show(context, canRemove: farm.photoId != null);
      if (choice == PhotoAction.remove) {
        await state.removeFarmPhoto(farm);
      } else if (choice is PickedPhoto) {
        await state.setFarmPhoto(farm, choice.bytes, choice.filename);
        messenger.showSnackBar(SnackBar(content: Text(t('photo_saved'))));
      }
    });
  }

  static Future<void> logout(BuildContext context) async {
    final t = context.read<LocaleProvider>().t;
    final ok = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(t('logout')),
        content: Text(t('logout_confirm')),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dialogContext, false), child: Text(t('cancel'))),
          ElevatedButton(onPressed: () => Navigator.pop(dialogContext, true), child: Text(t('logout'))),
        ],
      ),
    );
    if (ok == true && context.mounted) {
      final auth = context.read<AuthState>();
      Navigator.of(context).popUntil((r) => r.isFirst);
      await auth.logout();
    }
  }

  /// Sends farms saved on this phone by the old app version (or a backup file) to the server.
  static Future<void> uploadOldData(BuildContext context) async {
    final t = context.read<LocaleProvider>().t;
    final state = context.read<AppState>();
    var raw = await LegacyData.read();
    final fromPhone = raw != null;
    if (raw == null) {
      final picked = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['json'],
        withData: true,
      );
      if (picked == null || picked.files.isEmpty) return;
      final file = picked.files.single;
      raw = file.bytes != null
          ? utf8.decode(file.bytes!)
          : (file.path != null ? await File(file.path!).readAsString() : null);
      if (raw == null) return;
    }
    if (!context.mounted) return;
    final ok = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(t('upload_old_data')),
        content: Text(fromPhone ? t('upload_found_on_phone') : t('upload_from_file')),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dialogContext, false), child: Text(t('cancel'))),
          ElevatedButton(onPressed: () => Navigator.pop(dialogContext, true), child: Text(t('upload'))),
        ],
      ),
    );
    if (ok != true || !context.mounted) return;
    final data = raw;
    final messenger = ScaffoldMessenger.of(context);
    await guard(context, () async {
      final result = await state.importLegacyJson(data);
      if (fromPhone) await LegacyData.markUploaded();
      messenger.showSnackBar(SnackBar(
        content: Text(t('upload_done', {
          'farms': '${result.farms}',
          'flocks': '${result.flocks}',
          'records': '${result.records}',
        })),
      ));
    });
  }
}
