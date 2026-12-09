import 'package:flutter/material.dart';

import '../core/app_palette.dart';

class StarRating extends StatelessWidget {
  const StarRating({
    super.key,
    required this.value,
    this.onChanged,
    this.size = 22,
    this.spacing = 4,
    this.activeColor,
    this.inactiveColor,
  });

  final double? value;
  final ValueChanged<double?>? onChanged;
  final double size;
  final double spacing;
  final Color? activeColor;
  final Color? inactiveColor;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    final current = value ?? 0;
    final color = activeColor ?? palette.star;
    final empty = inactiveColor ?? palette.outlineVariant;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var index = 1; index <= 5; index++)
          Padding(
            padding: EdgeInsets.only(right: index == 5 ? 0 : spacing),
            child: onChanged == null
                ? Icon(
                    current >= index - 0.25
                        ? Icons.star_rounded
                        : (current >= index - 0.75
                            ? Icons.star_half_rounded
                            : Icons.star_outline_rounded),
                    size: size,
                    color: current >= index - 0.75 ? color : empty,
                  )
                : InkResponse(
                    onTap: () => onChanged!(index.toDouble()),
                    radius: size * 0.8,
                    child: Icon(
                      current >= index
                          ? Icons.star_rounded
                          : (current >= index - 0.5
                              ? Icons.star_half_rounded
                              : Icons.star_outline_rounded),
                      size: size,
                      color: current >= index - 0.5 ? color : empty,
                    ),
                  ),
          ),
      ],
    );
  }
}

class RatingPill extends StatelessWidget {
  const RatingPill({
    super.key,
    required this.note,
    this.compact = false,
  });

  final double note;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    final value = note == note.roundToDouble()
        ? note.toStringAsFixed(0)
        : note.toStringAsFixed(1);
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 6 : 8,
        vertical: compact ? 3 : 4,
      ),
      decoration: BoxDecoration(
        color: palette.surfaceLowest.withValues(alpha: 0.94),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: palette.outlineVariant),
        boxShadow: [
          BoxShadow(
            color: palette.shadow,
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.star_rounded, size: compact ? 11 : 13, color: palette.star),
          const SizedBox(width: 3),
          Text(
            value,
            style: TextStyle(
              fontSize: compact ? 10.5 : 12,
              fontWeight: FontWeight.w700,
              color: palette.onSurface,
              height: 1,
            ),
          ),
        ],
      ),
    );
  }
}
