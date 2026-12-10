import 'package:flutter/material.dart';

class AppColors {
  const AppColors._();

  // Soft brand accent for CTAs only — never used as dark panels.
  static const Color primary = Color(0xFFF25C05);
  static const Color primaryDark = Color(0xFFD94E00);
  static const Color primarySoft = Color(0xFFFFF1E6);
  static const Color primaryMuted = Color(0xFFFFD8B8);

  // Light DeliTruck neutrals (white chrome, soft gray canvas).
  static const Color ink = Color(0xFF1A1A1A);
  static const Color muted = Color(0xFF9A9A9A);
  static const Color surface = Color(0xFFF5F5F5);
  static const Color surfaceAlt = Color(0xFFF0F0F0);
  static const Color card = Color(0xFFFFFFFF);
  static const Color line = Color(0xFFE8E8E8);
  static const Color white = Color(0xFFFFFFFF);
  static const Color onPrimary = Color(0xFFFFFFFF);

  static const Color success = Color(0xFF1F8A4C);
  static const Color successSoft = Color(0xFFE4F6EC);
  static const Color danger = Color(0xFFD6453D);
  static const Color dangerSoft = Color(0xFFFDECEC);
  static const Color info = Color(0xFF2F6F9F);

  /// Kept for older call sites that still name the brand color amber/navy.
  static const Color amber = primary;
  static const Color onAccent = onPrimary;
  static const Color navy = ink;
  static const Color navyMuted = Color(0xFFB0B0B0);
  static const Color accentFrom = Color(0xFFFF8A3D);
  static const Color accentTo = primaryDark;

  static const LinearGradient accentGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [accentFrom, accentTo],
  );
}
