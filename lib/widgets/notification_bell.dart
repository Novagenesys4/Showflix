import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

import '../core/app_palette.dart';
import '../providers/notifications_provider.dart';
import 'app_buttons.dart';

/// Cloche de notifications avec compteur de messages non lus.
class NotificationBell extends ConsumerWidget {
  const NotificationBell({super.key, this.size = 40, this.iconSize = 20});

  final double size;
  final double iconSize;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final palette = AppPalette.of(context);
    final count = ref.watch(unreadNotificationsCountProvider);

    return Stack(
      clipBehavior: Clip.none,
      children: [
        SurfaceIconButton(
          icon: Icons.notifications_none_rounded,
          tooltip: count == 0
              ? 'Notifications'
              : '$count notification${count > 1 ? 's' : ''} non lue'
                    '${count > 1 ? 's' : ''}',
          size: size,
          iconSize: iconSize,
          onPressed: () => context.push('/notifications'),
        ),
        if (count > 0)
          Positioned(
            top: -3,
            right: -3,
            child: IgnorePointer(
              child: Container(
                constraints: const BoxConstraints(minWidth: 18, minHeight: 18),
                padding: const EdgeInsets.symmetric(horizontal: 4),
                decoration: BoxDecoration(
                  color: palette.secondary,
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(color: palette.background, width: 1.5),
                ),
                child: Center(
                  child: Text(
                    count > 99 ? '99+' : '$count',
                    style: GoogleFonts.oswald(
                      fontSize: 9.5,
                      height: 1,
                      fontWeight: FontWeight.w700,
                      color: palette.onSecondary,
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}
