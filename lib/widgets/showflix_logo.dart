import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../core/app_palette.dart';

class ShowFlixLogo extends StatelessWidget {
  const ShowFlixLogo({super.key, this.fontSize = 26});

  final double fontSize;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'ShowFlix',
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            'SHOW',
            style: GoogleFonts.anton(
              fontSize: fontSize,
              height: 1,
              letterSpacing: 0.4,
              color: BrandColors.purple,
            ),
          ),
          Text(
            'FLIX',
            style: GoogleFonts.anton(
              fontSize: fontSize,
              height: 1,
              letterSpacing: 0.4,
              color: BrandColors.pink,
            ),
          ),
        ],
      ),
    );
  }
}
