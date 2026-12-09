import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../core/app_palette.dart';
import '../../data/models/user_profile.dart';
import '../../widgets/avatar_view.dart';

class LoginTransitionScreen extends StatelessWidget {
  const LoginTransitionScreen({super.key, required this.profile});

  final UserProfile profile;

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final avatarSize = math.max(
      0.0,
      math.min(208.0, math.min(size.width - 48, size.height * 0.28)),
    );

    return Scaffold(
      backgroundColor: BrandColors.ink,
      body: SafeArea(
        child: Center(
          child: Semantics(
            liveRegion: true,
            label: 'Connexion au compte en cours',
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Semantics(
                  image: true,
                  label: 'Avatar de ${profile.pseudo}',
                  child: AvatarView(
                    avatar: profile.avatar,
                    fallbackText: profile.pseudo,
                    size: avatarSize,
                    radius: 12,
                  ),
                ),
                const SizedBox(height: 40),
                SizedBox.square(
                  dimension: 72,
                  child: CircularProgressIndicator(
                    strokeWidth: 4.5,
                    color: BrandColors.pink,
                    backgroundColor: Colors.white.withValues(alpha: 0.08),
                    semanticsLabel: 'Chargement',
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
