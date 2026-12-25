import 'package:flutter/material.dart';

class AppColors {
  static const Color ground = Color(0xFF14121D);
  static const Color surface = Color(0xFF201D2D);
  static const Color raised = Color(0xFF2F2A41); // buttons and messages
  static const Color hero = Color(0xFF3D3558);
  static const Color heroTile = Color(0xFF4B4364); // small boxes on hero
  static const Color text = Color(0xFFDDD3DA);
  static const Color muted = Color(0xFFA99FB4); // small text
  static const Color accent = Color(0xFFD6AE98); // primary
  static const Color lavender = Color(0xFF9C86B6); // secondary
  static const Color onAccent = Color(0xFF1D1826); // text on both

  // Sleep phases in the report
  static const Color phaseAwake = text;
  static const Color phaseRem = accent;
  static const Color phaseLight = lavender;
  static const Color phaseDeep = Color(0xFF6474A8);

  // Month calendar: warmer means closer to the goal
  static const Color goalUnder80 = Color(0xFF393250);
  static const Color goalFrom80 = Color(0xFF5D4F73);
  static const Color goalFrom90 = Color(0xFFA88D9C);
  static const Color goalReached = accent;
}

final ThemeData appTheme = ThemeData(
  scaffoldBackgroundColor: AppColors.ground,
  colorScheme: const ColorScheme.dark(
    primary: AppColors.accent,
    onPrimary: AppColors.onAccent,
    secondary: AppColors.lavender,
    onSecondary: AppColors.onAccent,
    surface: AppColors.surface,
    onSurface: AppColors.text,
  ),
  appBarTheme: const AppBarTheme(
    backgroundColor: AppColors.ground,
    centerTitle: false,
    titleSpacing: 20, // in line with the cards
  ),
);
