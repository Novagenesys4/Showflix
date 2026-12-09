import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../core/app_palette.dart';

class AuthHero extends StatelessWidget {
  const AuthHero({
    super.key,
    required this.asset,
    this.height = 330,
    this.alignment = Alignment.topCenter,
  });

  final String asset;
  final double height;
  final Alignment alignment;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return SizedBox(
      height: height,
      width: double.infinity,
      child: Stack(
        fit: StackFit.expand,
        children: [
          Image.asset(
            asset,
            fit: BoxFit.cover,
            alignment: alignment,
            errorBuilder: (_, __, ___) => Container(
              decoration: const BoxDecoration(gradient: BrandColors.gradient),
            ),
          ),
          DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  (isDark ? Colors.black : Colors.white).withValues(
                    alpha: isDark ? 0.42 : 0.28,
                  ),
                  (isDark ? Colors.black : Colors.white).withValues(
                    alpha: isDark ? 0.18 : 0.10,
                  ),
                  palette.background.withValues(alpha: 0.55),
                  palette.background,
                ],
                stops: const [0, 0.38, 0.78, 1],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class RememberMeTile extends StatelessWidget {
  const RememberMeTile({
    super.key,
    required this.value,
    required this.onChanged,
    this.compact = false,
  });

  final bool value;
  final ValueChanged<bool> onChanged;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    return InkWell(
      onTap: () => onChanged(!value),
      borderRadius: BorderRadius.circular(8),
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: compact ? 4 : 2),
        child: Row(
          children: [
            SizedBox(
              width: compact ? 16 : 24,
              height: compact ? 16 : 24,
              child: Checkbox(
                value: value,
                onChanged: (next) => onChanged(next ?? false),
                materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                visualDensity: VisualDensity.compact,
              ),
            ),
            SizedBox(width: compact ? 8 : 10),
            Expanded(
              child: Text(
                'Se souvenir de moi',
                style: GoogleFonts.oswald(
                  fontSize: compact ? 14 : 13.5,
                  fontWeight: FontWeight.w400,
                  color: palette.onSurfaceVariant,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class AuthDividerLabel extends StatelessWidget {
  const AuthDividerLabel(this.label, {super.key});

  final String label;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    return Row(
      children: [
        const Expanded(child: Divider()),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Text(
            label,
            style: GoogleFonts.oswald(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: palette.onSurfaceVariant,
            ),
          ),
        ),
        const Expanded(child: Divider()),
      ],
    );
  }
}
