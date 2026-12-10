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
      fontWeight: FontWeight.w900,
      letterSpacing: -0.5,
      fontSize: largeTitle ? 28 : 22,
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
          MediaQuery.paddingOf(context).top + 12,
          AppSpacing.lg,
          16,
        ),
        color: AppColors.surface,
        child: Stack(
          alignment: Alignment.center,
          children: [
            Padding(
              padding: EdgeInsets.symmetric(horizontal: canPop ? 48 : 0),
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
                child: Material(
                  color: AppColors.white,
                  shape: const CircleBorder(
                    side: BorderSide(color: AppColors.line),
                  ),
                  child: InkWell(
                    customBorder: const CircleBorder(),
                    onTap: () => Navigator.of(context).maybePop(),
                    child: const SizedBox(
                      width: 42,
                      height: 42,
                      child: Icon(
                        Icons.arrow_back_rounded,
                        color: AppColors.ink,
                        size: 22,
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
