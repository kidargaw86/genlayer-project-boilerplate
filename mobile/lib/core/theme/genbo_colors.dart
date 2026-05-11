import 'package:flutter/material.dart';

/// Brand palette aligned with the Genbo sign-in reference design.
abstract final class GenboColors {
  static const Color coral = Color(0xFFE76F51);
  static const Color coralDark = Color(0xFFD85A3C);
  static const Color label = Color(0xFF4A4A4A);
  static const Color hint = Color(0xFF9E9E9E);
  static const Color dividerMuted = Color(0xFFBDBDBD);
  static const Color warningBanner = Color(0xFFE65100);

  /// Softer than pure white: very light coral wash (lighter than [coral] header).
  static const Color surfaceWash = Color(0xFFFFF6F4);

  /// Circular avatar behind location pins on address cards (soft tint).
  static const Color locationPinAvatarFill = Color(0xFFFFF4F2);
}
