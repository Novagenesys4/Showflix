import 'package:flutter/material.dart';

import '../core/app_palette.dart';

abstract final class AppSnackBar {
  static void show(
    BuildContext context,
    String message, {
    bool error = false,
    SnackBarAction? action,
  }) {
    final palette = AppPalette.of(context);
    final messenger = ScaffoldMessenger.maybeOf(context);
    if (messenger == null) return;
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Row(
            children: [
              Icon(
                error
                    ? Icons.error_outline_rounded
                    : Icons.check_circle_outline_rounded,
                size: 20,
                color: error ? palette.error : palette.success,
              ),
              const SizedBox(width: 10),
              Expanded(child: Text(message)),
            ],
          ),
          action: action,
        ),
      );
  }
}
