import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_text.dart';

class PageHeader extends StatelessWidget {
  const PageHeader({
    super.key,
    required this.title,
    this.subtitle,
    this.subtitleAbove = false,
    this.largeTitle = false,
    this.showBack = false,
    this.extra,
  });

  final String title;
  final String? subtitle;
  final bool subtitleAbove;
  final bool largeTitle;
  final bool showBack;
  final Widget? extra;

  static const SystemUiOverlayStyle overlay = SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.dark,
    statusBarBrightness: Brightness.light,
    systemNavigationBarColor: AppColors.white,
    systemNavigationBarIconBrightness: Brightness.dark,
  );

  @override
  Widget build(BuildContext context) {
    final canPop = showBack && Navigator.of(context).canPop();
    final titleStyle = (largeTitle ? AppText.display : AppText.heading).copyWith(
      color: AppColors.ink,
      fontSize: largeTitle ? 28 : AppText.headingSize,
      letterSpacing: -0.5,
    );
    final subtitleStyle = AppText.caption.copyWith(
      color: AppColors.muted,
      fontWeight: FontWeight.w600,
    );

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: overlay,
      child: Container(
        width: double.infinity,
        padding: EdgeInsets.fromLTRB(
          AppSpacing.lg,
          MediaQuery.paddingOf(context).top + 10,
          AppSpacing.lg,
          16,
        ),
        decoration: const BoxDecoration(
          color: AppColors.white,
          border: Border(
            bottom: BorderSide(color: AppColors.line),
          ),
        ),
        child: Stack(
          alignment: Alignment.center,
          children: [
            Padding(
              padding: EdgeInsets.symmetric(horizontal: canPop ? 44 : 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (subtitle != null && subtitleAbove) ...[
                    Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: Text(subtitle!, style: subtitleStyle),
                    ),
                    const SizedBox(height: 6),
                  ],
                  Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: Text(title, style: titleStyle),
                  ),
                  if (subtitle != null && !subtitleAbove) ...[
                    const SizedBox(height: 4),
                    Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: Text(subtitle!, style: subtitleStyle),
                    ),
                  ],
                  if (extra != null) ...[
                    const SizedBox(height: 10),
                    extra!,
                  ],
                ],
              ),
            ),
            if (canPop)
              PositionedDirectional(
                start: 0,
                top: 0,
                child: _HeaderIconButton(
                  icon: Icons.arrow_back_rounded,
                  onTap: () => Navigator.of(context).maybePop(),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _HeaderIconButton extends StatelessWidget {
  const _HeaderIconButton({required this.icon, required this.onTap});

  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: const BorderSide(color: AppColors.line),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: SizedBox(
          width: 40,
          height: 40,
          child: Center(
            child: Icon(icon, color: AppColors.ink, size: 22),
          ),
        ),
      ),
    );
  }
}
