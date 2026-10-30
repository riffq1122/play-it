import 'package:flutter/material.dart';

import 'clay_colors.dart';

abstract final class AppTheme {
  static ThemeData light() {
    const c = ClayColors.light;
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      fontFamily: 'Fredoka',
      scaffoldBackgroundColor: c.background,
      colorScheme:
          ColorScheme.fromSeed(
            seedColor: ClayColors.royal,
            brightness: Brightness.light,
          ).copyWith(
            primary: ClayColors.primary,
            onPrimary: ClayColors.navy,
            surface: c.surface,
            onSurface: c.ink,
          ),
      extensions: const [c],
    );
  }
}
