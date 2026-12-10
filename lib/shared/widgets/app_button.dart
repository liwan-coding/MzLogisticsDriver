import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_text.dart';

class AppButton extends StatelessWidget {
  const AppButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.busy = false,
    this.tone = AppButtonTone.primary,
    this.icon,
  });

  final String label;
  final VoidCallback? onPressed;
  final bool busy;
  final AppButtonTone tone;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final enabled = onPressed != null && !busy;
    final colors = switch (tone) {
      // Primary actions lean charcoal; orange reserved for accents.
      AppButtonTone.primary => (AppColors.ink, AppColors.white),
      AppButtonTone.navy => (AppColors.inkSoft, AppColors.white),
      AppButtonTone.danger => (AppColors.danger, AppColors.white),
      AppButtonTone.ghost => (AppColors.white, AppColors.ink),
    };

    final child = busy
        ? SizedBox(
            width: 22,
            height: 22,
            child: CircularProgressIndicator(
              strokeWidth: 2.4,
              color: colors.$2,
            ),
          )
        : Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (icon != null) ...[
                Icon(icon, size: 22),
                const SizedBox(width: 8),
              ],
              Flexible(child: Text(label, textAlign: TextAlign.center)),
            ],
          );

    return SizedBox(
      width: double.infinity,
      height: AppSpacing.touch,
      child: FilledButton(
        onPressed: enabled
            ? () {
                HapticFeedback.lightImpact();
                onPressed!();
              }
            : null,
        style: FilledButton.styleFrom(
          backgroundColor: colors.$1,
          foregroundColor: colors.$2,
          disabledBackgroundColor: AppColors.line,
          disabledForegroundColor: AppColors.muted,
          elevation: 0,
          shadowColor: Colors.transparent,
          // Fully stadium / pill ends (not mild 12–16 radius).
          shape: tone == AppButtonTone.ghost
              ? const StadiumBorder(
                  side: BorderSide(color: AppColors.line),
                )
              : const StadiumBorder(),
          textStyle: AppText.button,
        ),
        child: child,
      ),
    );
  }
}

enum AppButtonTone { primary, navy, danger, ghost }
