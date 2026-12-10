import 'package:flutter/material.dart';

/// Runs a server action and shows its error message (no internet, server refused, ...)
/// instead of crashing. Returns true when it worked.
Future<bool> guard(BuildContext context, Future<void> Function() action) async {
  try {
    await action();
    return true;
  } catch (e) {
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString()), backgroundColor: const Color(0xFFD64545)),
      );
    }
    return false;
  }
}
