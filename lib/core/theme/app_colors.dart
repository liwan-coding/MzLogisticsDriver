import 'package:flutter/material.dart';

class AppColors {
  const AppColors._();

  // Accent — used sparingly (CTAs, live dots, key highlights).
  static const Color primary = Color(0xFFE85D04);
  static const Color primaryDark = Color(0xFFC44D00);
  static const Color primarySoft = Color(0xFFFFF4EC);
  static const Color primaryMuted = Color(0xFFFFD9BF);

  // Deep charcoal / navy for emphasis (headers, sidebar, primary text).
  static const Color ink = Color(0xFF0F172A);
  static const Color inkSoft = Color(0xFF1E293B);
  static const Color muted = Color(0xFF64748B);
  static const Color surface = Color(0xFFF8FAFC);
  static const Color surfaceAlt = Color(0xFFF1F5F9);
  static const Color card = Color(0xFFFFFFFF);
  static const Color line = Color(0xFFE2E8F0);
  static const Color white = Color(0xFFFFFFFF);
  static const Color onPrimary = Color(0xFFFFFFFF);

  static const Color success = Color(0xFF0F766E);
  static const Color successSoft = Color(0xFFCCFBF1);
  static const Color danger = Color(0xFFDC2626);
  static const Color dangerSoft = Color(0xFFFEE2E2);
  static const Color info = Color(0xFF0369A1);

  /// Kept for older call sites that still name the brand color amber/navy.
  static const Color amber = primary;
  static const Color onAccent = onPrimary;
  static const Color navy = ink;
  static const Color navyMuted = Color(0xFF94A3B8);
  static const Color accentFrom = Color(0xFFF48C06);
  static const Color accentTo = primaryDark;

  static const LinearGradient accentGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [accentFrom, accentTo],
  );
}
