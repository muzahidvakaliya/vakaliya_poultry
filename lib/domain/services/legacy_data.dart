import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';

/// Data saved on the phone by app versions before the server sync.
/// After it has been uploaded, the file is renamed so it is never uploaded twice.
class LegacyData {
  static const fileName = 'vakaliya_poultry_db.json';

  static Future<File?> _file() async {
    if (kIsWeb) return null;
    try {
      final dir = await getApplicationDocumentsDirectory();
      return File('${dir.path}/$fileName');
    } catch (_) {
      return null;
    }
  }

  /// The old data file's text, or null when there is none (or it holds no farms).
  static Future<String?> read() async {
    final f = await _file();
    if (f == null || !await f.exists()) return null;
    final raw = await f.readAsString();
    return raw.contains('"farms"') && !raw.contains('"farms": []') ? raw : null;
  }

  static Future<void> markUploaded() async {
    final f = await _file();
    if (f != null && await f.exists()) {
      await f.rename('${f.path}.uploaded-${DateTime.now().millisecondsSinceEpoch}');
    }
  }
}
