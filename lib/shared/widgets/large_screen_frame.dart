import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/utils/breakpoints.dart';

/// Soft dashboard frame on wide viewports — not a phone-in-desktop shell.
class LargeScreenFrame extends StatelessWidget {
  const LargeScreenFrame({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (!Breakpoints.isDesktop(context)) {
      return child;
    }

    return ColoredBox(
      color: AppColors.surfaceAlt,
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: Breakpoints.frameMaxWidth),
          child: child,
        ),
      ),
    );
  }
}
