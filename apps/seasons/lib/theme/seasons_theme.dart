import 'package:flutter/material.dart';

import 'seasons_colors.dart';

ThemeData seasonsTheme() {
  const plum = SeasonsColors.plum;
  return ThemeData(
    useMaterial3: true,
    brightness: Brightness.light,
    scaffoldBackgroundColor: SeasonsColors.cream,
    fontFamily: 'Inter',
    colorScheme: const ColorScheme.light(
      primary: plum,
      onPrimary: SeasonsColors.creamButton,
      surface: SeasonsColors.card,
      onSurface: plum,
    ),
    textSelectionTheme: const TextSelectionThemeData(
      cursorColor: plum,
      selectionColor: SeasonsColors.lilac,
    ),
  );
}

class SeasonsType {
  const SeasonsType._();

  static const TextStyle eyebrow = TextStyle(
    fontFamily: 'Inter',
    fontWeight: FontWeight.w700,
    fontSize: 10,
    height: 1.4,
    letterSpacing: 1.6,
    color: SeasonsColors.muted,
  );

  static const TextStyle title = TextStyle(
    fontFamily: 'DM Serif Display',
    fontSize: 43,
    height: 48 / 43,
    color: SeasonsColors.plum,
  );

  static const TextStyle body = TextStyle(
    fontFamily: 'Inter',
    fontSize: 14,
    height: 20 / 14,
    color: SeasonsColors.muted,
  );

  static const TextStyle label = TextStyle(
    fontFamily: 'Inter',
    fontWeight: FontWeight.w600,
    fontSize: 14,
    height: 18 / 14,
    color: SeasonsColors.plum,
  );
}
