import 'package:flutter/material.dart';

class AppColors {
  const AppColors._();

  // DeliTruck-like neutrals (visual tokens only).
  static const Color primary = Color(0xFF111111);
  static const Color primaryDark = Color(0xFF000000);
  static const Color primarySoft = Color(0xFFF2F2F2);
  static const Color primaryMuted = Color(0xFFD9D9D9);

  static const Color ink = Color(0xFF111111);
  static const Color muted = Color(0xFF9A9A9A);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color surfaceAlt = Color(0xFFF5F5F5);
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
  static const Color accentFrom = Color(0xFF333333);
  static const Color accentTo = primaryDark;

  static const LinearGradient accentGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [accentFrom, accentTo],
  );
}
