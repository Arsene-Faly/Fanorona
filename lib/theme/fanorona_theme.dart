// lib/theme/fanorona_theme.dart

import 'package:flutter/material.dart';

class FanoronaColors {
  FanoronaColors._();

  static const darkBg      = Color(0xFF0F0A05);
  static const panelBg     = Color(0xFF1C1208);
  static const panelBg2    = Color(0xFF2A1D0F);
  static const borderColor = Color(0xFF3A2810);
  static const gold        = Color(0xFFD4A853);
  static const goldLight   = Color(0xFFF4C975);
  static const accent      = Color(0xFFE05C2A);
  static const accentGreen = Color(0xFF2E7D56);
  static const chainPurple = Color(0xFFC77DFF);
  static const textPrimary = Color(0xFFF0E6D3);
  static const textMuted   = Color(0xFF9A8870);
  static const textDim     = Color(0xFF5A4A38);
  static const errorColor  = Color(0xFFE74C3C);
  static const successColor = Color(0xFF52B788);
  static const warningColor = Color(0xFFF4A261);
}

class FanoronaTheme {
  FanoronaTheme._();

  static ThemeData get theme {
    return ThemeData(
      scaffoldBackgroundColor: FanoronaColors.darkBg,
      colorScheme: const ColorScheme.dark(
        primary: FanoronaColors.gold,
        secondary: FanoronaColors.accent,
        surface: FanoronaColors.panelBg,
        error: FanoronaColors.errorColor,
      ),
      textTheme: const TextTheme(
        bodyLarge: TextStyle(fontFamily: 'serif', color: FanoronaColors.textPrimary, fontSize: 14),
        bodyMedium: TextStyle(fontFamily: 'serif', color: FanoronaColors.textPrimary, fontSize: 12),
        bodySmall: TextStyle(fontFamily: 'serif', color: FanoronaColors.textMuted, fontSize: 10),
        titleLarge: TextStyle(fontFamily: 'serif', color: FanoronaColors.gold, fontSize: 28, letterSpacing: 4),
        titleMedium: TextStyle(fontFamily: 'serif', color: FanoronaColors.gold, fontSize: 18, letterSpacing: 2),
        titleSmall: TextStyle(fontFamily: 'serif', color: FanoronaColors.textMuted, fontSize: 10, letterSpacing: 2),
        labelSmall: TextStyle(fontFamily: 'serif', color: FanoronaColors.textMuted, fontSize: 9, letterSpacing: 1.5),
      ),
      dividerColor: FanoronaColors.borderColor,
      useMaterial3: true,
    );
  }
}