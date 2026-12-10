import 'package:flutter/material.dart';

class Breakpoints {
  const Breakpoints._();

  /// Phone / compact layout below this width.
  static const double compact = 900;

  /// Wider professional dashboard frame on desktop.
  static const double frameMaxWidth = 1280;

  static const double sidebarWidth = 232;

  static bool isDesktop(BuildContext context) {
    return MediaQuery.sizeOf(context).width >= compact;
  }
}
