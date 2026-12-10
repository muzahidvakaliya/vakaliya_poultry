import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';

import '../../core/i18n/locale_provider.dart';

/// A picked photo, ready to upload.
class PickedPhoto {
  final List<int> bytes;
  final String filename;
  const PickedPhoto(this.bytes, this.filename);
}

enum PhotoAction { pick, remove }

/// Bottom sheet: take photo (phones only) / choose from gallery / remove.
/// Photos are shrunk to 1280 px so uploads stay small on mobile data.
class PhotoPicker {
  static const maxBytes = 5 * 1024 * 1024;

  static bool get _hasCamera =>
      !kIsWeb && (defaultTargetPlatform == TargetPlatform.android || defaultTargetPlatform == TargetPlatform.iOS);

  /// Returns the chosen photo, [PhotoAction.remove], or null when cancelled.
  static Future<Object?> show(BuildContext context, {required bool canRemove}) async {
    final t = context.read<LocaleProvider>().t;
    final source = await showModalBottomSheet<Object>(
      context: context,
      showDragHandle: true,
      builder: (sheet) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (_hasCamera)
              ListTile(
                leading: const Icon(Icons.photo_camera_outlined),
                title: Text(t('take_photo')),
                onTap: () => Navigator.pop(sheet, ImageSource.camera),
              ),
            ListTile(
              leading: const Icon(Icons.photo_library_outlined),
              title: Text(t('choose_photo')),
              onTap: () => Navigator.pop(sheet, ImageSource.gallery),
            ),
            if (canRemove)
              ListTile(
                leading: const Icon(Icons.delete_outline, color: Color(0xFFD64545)),
                title: Text(t('remove_photo'), style: const TextStyle(color: Color(0xFFD64545))),
                onTap: () => Navigator.pop(sheet, PhotoAction.remove),
              ),
          ],
        ),
      ),
    );
    if (source == PhotoAction.remove) return PhotoAction.remove;
    if (source is! ImageSource) return null;

    final file = await ImagePicker().pickImage(source: source, maxWidth: 1280, maxHeight: 1280, imageQuality: 85);
    if (file == null) return null;
    final bytes = await file.readAsBytes();
    if (bytes.length > maxBytes) throw Exception(t('photo_too_big'));
    final name = file.name.isNotEmpty ? file.name : 'photo.jpg';
    return PickedPhoto(bytes, name);
  }
}
