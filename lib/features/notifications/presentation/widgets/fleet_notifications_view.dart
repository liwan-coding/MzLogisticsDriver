import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';

import '../../../../core/l10n/app_strings.dart';
import '../../../../core/l10n/date_format.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text.dart';
import '../../../../core/utils/breakpoints.dart';
import '../../../../shared/models/app_notification.dart';
import '../../../../shared/widgets/pressable_scale.dart';

/// Simple list-style notifications matching the attached mock.
class FleetNotificationsView extends StatefulWidget {
  const FleetNotificationsView({
    super.key,
    required this.items,
    required this.strings,
    required this.onOpen,
    required this.onRefresh,
    required this.onMarkAllRead,
    this.usingSamples = false,
  });

  final List<AppNotification> items;
  final AppStrings strings;
  final ValueChanged<AppNotification> onOpen;
  final Future<void> Function() onRefresh;
  final Future<void> Function() onMarkAllRead;
  final bool usingSamples;

  static const SystemUiOverlayStyle overlay = SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.dark,
    statusBarBrightness: Brightness.light,
    systemNavigationBarColor: AppColors.white,
    systemNavigationBarIconBrightness: Brightness.dark,
  );

  @override
  State<FleetNotificationsView> createState() => _FleetNotificationsViewState();
}

class _FleetNotificationsViewState extends State<FleetNotificationsView> {
  bool _marking = false;

  @override
  Widget build(BuildContext context) {
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';
    final desktop = Breakpoints.isDesktop(context);
    final items = widget.items;
    final unread = items.where((item) => item.isUnread).length;
    final canMarkAll = unread > 0 && !_marking;
    final hPad = desktop ? 28.0 : 16.0;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: FleetNotificationsView.overlay,
      child: ColoredBox(
        color: AppColors.white,
        child: RefreshIndicator(
          color: AppColors.primary,
          backgroundColor: AppColors.white,
          onRefresh: widget.onRefresh,
          child: CustomScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            slivers: [
              SliverToBoxAdapter(
                child: _ListHeader(
                  isArabic: isArabic,
                  canMarkAll: canMarkAll,
                  marking: _marking,
                  markAllLabel: isArabic
                      ? 'تعليم الكل كمقروء'
                      : 'Mark all as read',
                  onMarkAll: () async {
                    if (widget.usingSamples) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            isArabic
                                ? 'تنبيهات تجريبية للمعاينة فقط'
                                : 'Sample notifications for preview only',
                          ),
                          behavior: SnackBarBehavior.floating,
                          backgroundColor: AppColors.ink,
                        ),
                      );
                      return;
                    }
                    setState(() => _marking = true);
                    try {
                      await widget.onMarkAllRead();
                    } finally {
                      if (mounted) setState(() => _marking = false);
                    }
                  },
                ),
              ),
              if (widget.usingSamples)
                SliverToBoxAdapter(
                  child: Padding(
                    padding: EdgeInsets.fromLTRB(hPad, 0, hPad, 8),
                    child: _SampleNote(isArabic: isArabic),
                  ),
                ),
              if (items.isEmpty)
                SliverFillRemaining(
                  hasScrollBody: false,
                  child: _EmptyPanel(
                    title: widget.strings.t('notifications.empty'),
                    subtitle: isArabic
                        ? 'ستظهر هنا تعيينات الرحلات والتحديثات المهمة.'
                        : 'Trip assignments and important updates will appear here.',
                  ),
                )
              else
                SliverPadding(
                  padding: EdgeInsets.fromLTRB(hPad, 4, hPad, desktop ? 40 : 28),
                  sliver: SliverList.separated(
                    itemCount: items.length,
                    separatorBuilder: (_, _) => const Divider(
                      height: 1,
                      thickness: 1,
                      color: AppColors.line,
                    ),
                    itemBuilder: (context, index) {
                      final item = items[index];
                      return _NotificationRow(
                        item: item,
                        strings: widget.strings,
                        isArabic: isArabic,
                        onTap: () => widget.onOpen(item),
                      );
                    },
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ListHeader extends StatelessWidget {
  const _ListHeader({
    required this.isArabic,
    required this.canMarkAll,
    required this.marking,
    required this.markAllLabel,
    required this.onMarkAll,
  });

  final bool isArabic;
  final bool canMarkAll;
  final bool marking;
  final String markAllLabel;
  final VoidCallback onMarkAll;

  @override
  Widget build(BuildContext context) {
    final desktop = Breakpoints.isDesktop(context);
    return Padding(
      padding: EdgeInsets.fromLTRB(
        desktop ? 28 : 16,
        MediaQuery.paddingOf(context).top + 14,
        desktop ? 28 : 16,
        12,
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              isArabic ? 'التنبيهات' : 'Notifications',
              style: AppText.heading.copyWith(
                fontSize: desktop ? 28 : 24,
                letterSpacing: -0.5,
              ),
            ),
          ),
          if (canMarkAll || marking)
            TextButton(
              onPressed: canMarkAll ? onMarkAll : null,
              style: TextButton.styleFrom(
                foregroundColor: AppColors.primary,
                padding: const EdgeInsets.symmetric(horizontal: 8),
                minimumSize: Size.zero,
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
              child: marking
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : Text(
                      markAllLabel,
                      style: AppText.caption.copyWith(
                        color: AppColors.primary,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
            ),
        ],
      ),
    );
  }
}

class _SampleNote extends StatelessWidget {
  const _SampleNote({required this.isArabic});

  final bool isArabic;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.line),
      ),
      child: Text(
        isArabic
            ? 'معاينة بعينات — تُستبدل عند وصول تنبيهات حقيقية'
            : 'Sample preview — replaced when live alerts arrive',
        style: AppText.caption.copyWith(
          color: AppColors.muted,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

class _NotificationRow extends StatelessWidget {
  const _NotificationRow({
    required this.item,
    required this.strings,
    required this.isArabic,
    required this.onTap,
  });

  final AppNotification item;
  final AppStrings strings;
  final bool isArabic;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final locale = Localizations.localeOf(context).languageCode;
    final title = item.textTitle(locale);
    final body = item.textBody(locale);
    final time = _relativeTime(item.createdAt, locale, isArabic);
    final style = _iconStyleFor(item, indexHint: item.id.hashCode);

    return PressableScale(
      onTap: onTap,
      child: ColoredBox(
        color: item.isUnread ? AppColors.primarySoft.withValues(alpha: 0.35) : AppColors.white,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 14),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: style.bg,
                  shape: BoxShape.circle,
                ),
                child: Icon(style.icon, color: style.fg, size: 22),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title.isEmpty
                          ? strings.t('notifications.title')
                          : title,
                      style: AppText.title.copyWith(
                        fontSize: 15,
                        fontWeight:
                            item.isUnread ? FontWeight.w800 : FontWeight.w700,
                      ),
                    ),
                    if (body.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Text(
                        body,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: AppText.bodyMuted.copyWith(height: 1.35),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: 10),
              Text(
                time,
                style: AppText.caption.copyWith(
                  color: AppColors.muted,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _IconStyle {
  const _IconStyle(this.icon, this.fg, this.bg);
  final IconData icon;
  final Color fg;
  final Color bg;
}

_IconStyle _iconStyleFor(AppNotification item, {required int indexHint}) {
  final title = '${item.titleAr ?? ''}${item.titleEn ?? ''}${item.title}'
      .toLowerCase();
  if (title.contains('تعيين') || title.contains('assign')) {
    return const _IconStyle(
      Icons.local_shipping_rounded,
      AppColors.primary,
      AppColors.primarySoft,
    );
  }
  if (title.contains('تسليم') || title.contains('deliver')) {
    return const _IconStyle(
      Icons.check_circle_rounded,
      AppColors.success,
      AppColors.successSoft,
    );
  }
  if (title.contains('مغادرة') || title.contains('depart') || title.contains('remind')) {
    return const _IconStyle(
      Icons.schedule_rounded,
      AppColors.info,
      Color(0xFFE0F2FE),
    );
  }
  if (title.contains('نظام') || title.contains('system') || title.contains('update')) {
    return const _IconStyle(
      Icons.settings_rounded,
      AppColors.inkSoft,
      AppColors.surfaceAlt,
    );
  }
  // Stable color rotation for other types.
  final palette = <_IconStyle>[
    const _IconStyle(
      Icons.notifications_active_rounded,
      AppColors.primary,
      AppColors.primarySoft,
    ),
    const _IconStyle(
      Icons.info_rounded,
      AppColors.info,
      Color(0xFFE0F2FE),
    ),
    const _IconStyle(
      Icons.campaign_rounded,
      Color(0xFF7C3AED),
      Color(0xFFF3E8FF),
    ),
  ];
  return palette[indexHint.abs() % palette.length];
}

String _relativeTime(String? raw, String locale, bool isArabic) {
  if (raw == null || raw.trim().isEmpty) return '';
  final parsed = DateTime.tryParse(raw);
  if (parsed == null) return latinDigits(raw);
  final local = parsed.toLocal();
  final now = DateTime.now();
  final diff = now.difference(local);

  if (diff.inMinutes < 1) {
    return isArabic ? 'الآن' : 'Now';
  }
  if (diff.inMinutes < 60) {
    final m = diff.inMinutes;
    return isArabic ? 'منذ $m د' : '${m}m';
  }
  if (diff.inHours < 24) {
    final h = diff.inHours;
    return isArabic ? 'منذ $h س' : '${h}h';
  }
  if (diff.inDays < 7) {
    final d = diff.inDays;
    return isArabic ? 'منذ $d ي' : '${d}d';
  }
  return latinDigits(DateFormat.MMMd(locale).format(local));
}

class _EmptyPanel extends StatelessWidget {
  const _EmptyPanel({required this.title, required this.subtitle});

  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 56,
              height: 56,
              decoration: const BoxDecoration(
                color: AppColors.surfaceAlt,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.notifications_none_rounded,
                color: AppColors.muted,
              ),
            ),
            const SizedBox(height: 14),
            Text(title, style: AppText.title, textAlign: TextAlign.center),
            const SizedBox(height: 6),
            Text(
              subtitle,
              style: AppText.bodyMuted,
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
