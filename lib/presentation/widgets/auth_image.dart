import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';
import '../providers/auth_state.dart';

/// A stored picture (profile / farm photo). Pictures need a login to view, so they are downloaded
/// with the token and kept in memory; a new upload gets a new id, so cached pictures never go stale.
class AuthImage extends StatelessWidget {
  const AuthImage({
    super.key,
    required this.photoId,
    this.size = 48,
    this.circle = false,
    this.icon = Icons.person,
    this.initial,
  });

  final String? photoId;
  final double size;
  final bool circle;
  final IconData icon;
  final String? initial;

  static final Map<String, Future<Uint8List?>> _cache = {};

  /// Forget downloaded pictures (e.g. on logout).
  static void clearCache() => _cache.clear();

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(circle ? size / 2 : 14);
    final placeholder = Container(
      width: size,
      height: size,
      decoration: BoxDecoration(color: AppColors.chip, borderRadius: radius),
      alignment: Alignment.center,
      child: initial != null && initial!.isNotEmpty
          ? Text(initial!,
              style: TextStyle(fontSize: size * 0.42, fontWeight: FontWeight.w700, color: AppColors.primary))
          : Icon(icon, color: AppColors.primary, size: size * 0.5),
    );
    final id = photoId;
    if (id == null || id.isEmpty) return placeholder;

    final api = context.read<AuthState>().api;
    final future = _cache.putIfAbsent(id, () => api.getBytes('/images/$id'));
    return FutureBuilder<Uint8List?>(
      future: future,
      builder: (context, snap) {
        final bytes = snap.data;
        if (bytes == null) {
          if (snap.connectionState == ConnectionState.done) _cache.remove(id); // retry next time
          return placeholder;
        }
        return ClipRRect(
          borderRadius: radius,
          child: Image.memory(bytes, width: size, height: size, fit: BoxFit.cover, gaplessPlayback: true),
        );
      },
    );
  }
}
