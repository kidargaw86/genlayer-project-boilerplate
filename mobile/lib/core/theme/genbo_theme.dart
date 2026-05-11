import 'package:flutter/material.dart';
import 'package:mobile/core/theme/genbo_colors.dart';

ThemeData buildGenboTheme() {
  const primary = GenboColors.coral;
  final base = ColorScheme.fromSeed(
    seedColor: primary,
    primary: primary,
    brightness: Brightness.light,
  );

  return ThemeData(
    useMaterial3: true,
    colorScheme: base.copyWith(surface: Colors.white),
    scaffoldBackgroundColor: Colors.white,
    appBarTheme: const AppBarTheme(
      backgroundColor: Colors.white,
      foregroundColor: GenboColors.label,
      elevation: 0,
      centerTitle: false,
      titleTextStyle: TextStyle(
        color: GenboColors.label,
        fontSize: 18,
        fontWeight: FontWeight.w600,
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: primary,
        foregroundColor: Colors.white,
        disabledBackgroundColor: GenboColors.dividerMuted,
        padding: const EdgeInsets.symmetric(vertical: 14),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        textStyle: const TextStyle(fontWeight: FontWeight.w600, fontSize: 16),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(foregroundColor: primary),
    ),
    checkboxTheme: CheckboxThemeData(
      fillColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.selected)) {
          return primary;
        }
        return null;
      }),
    ),
    textTheme: Typography.blackMountainView.copyWith(
      bodyLarge: const TextStyle(color: GenboColors.label),
      bodyMedium: const TextStyle(color: GenboColors.label),
    ),
    inputDecorationTheme: const InputDecorationTheme(
      border: UnderlineInputBorder(
        borderSide: BorderSide(color: GenboColors.dividerMuted),
      ),
    ),
    chipTheme: ChipThemeData(
      backgroundColor: Colors.white,
      selectedColor: GenboColors.coral.withValues(alpha: 0.18),
      checkmarkColor: GenboColors.coral,
      labelStyle: const TextStyle(color: GenboColors.label),
      side: const BorderSide(color: GenboColors.dividerMuted),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
    ),
  );
}
