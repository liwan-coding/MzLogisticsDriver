import 'package:flutter/material.dart';

class AppColors {
  const AppColors._();

  // Grab-like light green brand (accents / CTAs / selected nav).
  static const Color primary = Color(0xFF00B14F);
  static const Color primaryDark = Color(0xFF009643);
  static const Color primarySoft = Color(0xFFE6F8EE);
  static const Color primaryMuted = Color(0xFFB8EBCB);

  // Light neutrals — no dark panels.
  static const Color ink = Color(0xFF1F2933);
  static const Color muted = Color(0xFF7B8794);
  static const Color surface = Color(0xFFF3F6F4);
  static const Color surfaceAlt = Color(0xFFE8EEEA);
  static const Color card = Color(0xFFFFFFFF);
  static const Color line = Color(0xFFDCE5DF);
  static const Color white = Color(0xFFFFFFFF);
  static const Color onPrimary = Color(0xFFFFFFFF);

  static const Color success = Color(0xFF00B14F);
  static const Color successSoft = Color(0xFFE6F8EE);
  static const Color danger = Color(0xFFE04F4F);
  static const Color dangerSoft = Color(0xFFFDECEC);
  static const Color info = Color(0xFF2F80A8);

  /// Kept for older call sites that still name the brand color amber/navy.
  static const Color amber = primary;
  static const Color onAccent = onPrimary;
  static const Color navy = ink;
  static const Color navyMuted = Color(0xFF9AA5B1);
  static const Color accentFrom = Color(0xFF2AD06D);
  static const Color accentTo = primaryDark;

  static const LinearGradient accentGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [accentFrom, accentTo],
  );
}
