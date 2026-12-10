import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../core/l10n/app_strings.dart';
import '../../../../core/l10n/date_format.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text.dart';
import '../../../../core/utils/breakpoints.dart';
import '../../../../shared/models/app_notification.dart';
import '../../../../shared/widgets/pressable_scale.dart';

enum NotificationReadFilter { all, unread, read }

/// Notifications dashboard aligned with [FleetTripsView] design language.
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
  NotificationReadFilter _filter = NotificationReadFilter.all;
  bool _marking = false;

  List<AppNotification> get _filtered {
    return widget.items.where((item) {
      return switch (_filter) {
        NotificationReadFilter.all => true,
        NotificationReadFilter.unread => item.isUnread,
        NotificationReadFilter.read => !item.isUnread,
      };
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';
    final desktop = Breakpoints.isDesktop(context);
    final items = widget.items;
    final unread = items.where((item) => item.isUnread).length;
    final read = items.length - unread;
    final filtered = _filtered;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: FleetNotificationsView.overlay,
      child: ColoredBox(
        color: AppColors.surface,
        child: RefreshIndicator(
          color: AppColors.primary,
          backgroundColor: AppColors.white,
          onRefresh: widget.onRefresh,
          child: CustomScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            slivers: [
              SliverToBoxAdapter(
                child: _NotificationsHeader(
                  isArabic: isArabic,
                  unread: unread,
                  canMarkAll:
                      !widget.usingSamples && unread > 0 && !_marking,
                  marking: _marking,
                  markAllLabel: widget.strings.t('notifications.mark_all'),
                  onMarkAll: () async {
                    setState(() => _marking = true);
                    try {
                      await widget.onMarkAllRead();
                    } finally {
                      if (mounted) setState(() => _marking = false);
                    }
                  },
                ),
              ),
              SliverPadding(
                padding: EdgeInsets.fromLTRB(
                  desktop ? 28 : 16,
                  8,
                  desktop ? 28 : 16,
                  desktop ? 40 : 24,
                ),
                sliver: SliverToBoxAdapter(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (widget.usingSamples) ...[
                        _SampleNote(isArabic: isArabic),
                        const SizedBox(height: 16),
                      ],
                      _StatsRow(
                        total: items.length,
                        unread: unread,
                        read: read,
                        isArabic: isArabic,
                      ),
                      const SizedBox(height: 16),
                      _FilterStrip(
                        filter: _filter,
                        isArabic: isArabic,
                        onChanged: (v) => setState(() => _filter = v),
                      ),
                      const SizedBox(height: 22),
                      _SectionTitle(
                        title: isArabic ? 'صندوق التنبيهات' : 'Inbox',
                        trailing: '${filtered.length}',
                      ),
                      const SizedBox(height: 12),
                      if (items.isEmpty)
                        _EmptyPanel(
                          icon: Icons.notifications_none_rounded,
                          title: widget.strings.t('notifications.empty'),
                          subtitle: isArabic
                              ? 'ستظهر هنا تعيينات الرحلات والتحديثات المهمة.'
                              : 'Trip assignments and important updates will appear here.',
                        )
                      else if (filtered.isEmpty)
                        _EmptyPanel(
                          icon: Icons.filter_alt_off_rounded,
                          title: isArabic
                              ? 'لا تنبيهات في هذا التبويب'
                              : 'Nothing in this tab',
                          subtitle: isArabic
                              ? 'بدّل التصفية لعرض الكل أو المقروء أو غير المقروء.'
                              : 'Switch the filter to see all, unread, or read items.',
                          actionLabel: isArabic ? 'عرض الكل' : 'Show all',
                          onAction: () => setState(
                            () => _filter = NotificationReadFilter.all,
                          ),
                        )
                      else
                        Column(
                          children: [
                            for (var i = 0; i < filtered.length; i++) ...[
                              if (i > 0) const SizedBox(height: 10),
                              _NotificationCard(
                                item: filtered[i],
                                strings: widget.strings,
                                onTap: () => widget.onOpen(filtered[i]),
                              ),
                            ],
                          ],
                        ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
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
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(14),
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

class _NotificationsHeader extends StatelessWidget {
  const _NotificationsHeader({
    required this.isArabic,
    required this.unread,
    required this.canMarkAll,
    required this.marking,
    required this.markAllLabel,
    required this.onMarkAll,
  });

  final bool isArabic;
  final int unread;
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
        8,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isArabic ? 'مركز التنبيهات' : 'Alert center',
                  style: AppText.caption.copyWith(
                    color: AppColors.muted,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  isArabic ? 'التنبيهات' : 'Notifications',
                  style: AppText.heading.copyWith(
                    fontSize: desktop ? 28 : 24,
                    letterSpacing: -0.5,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  unread > 0
                      ? (isArabic
                          ? '$unread تنبيه غير مقروء'
                          : '$unread unread alert${unread == 1 ? '' : 's'}')
                      : (isArabic
                          ? 'لا توجد تنبيهات غير مقروءة'
                          : 'You are caught up'),
                  style: AppText.bodyMuted,
                ),
              ],
            ),
          ),
          if (canMarkAll || marking)
            TextButton(
              onPressed: canMarkAll ? onMarkAll : null,
              child: marking
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : Text(
                      markAllLabel,
                      style: AppText.caption.copyWith(
                        color: AppColors.primaryDark,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
            ),
        ],
      ),
    );
  }
}

class _StatsRow extends StatelessWidget {
  const _StatsRow({
    required this.total,
    required this.unread,
    required this.read,
    required this.isArabic,
  });

  final int total;
  final int unread;
  final int read;
  final bool isArabic;

  @override
  Widget build(BuildContext context) {
    final items = [
      (total, isArabic ? 'الكل' : 'All', AppColors.ink),
      (unread, isArabic ? 'غير مقروء' : 'Unread', AppColors.primary),
      (read, isArabic ? 'مقروء' : 'Read', AppColors.info),
    ];
    return Row(
      children: [
        for (var i = 0; i < items.length; i++) ...[
          if (i > 0) const SizedBox(width: 10),
          Expanded(
            child: Container(
              padding: const EdgeInsets.fromLTRB(14, 14, 14, 14),
              decoration: BoxDecoration(
                color: AppColors.white,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: AppColors.line),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${items[i].$1}',
                    style: AppText.display.copyWith(
                      color: items[i].$3,
                      fontSize: 28,
                      height: 1,
                      letterSpacing: -1,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    items[i].$2,
                    style: AppText.caption.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ],
    );
  }
}

class _FilterStrip extends StatelessWidget {
  const _FilterStrip({
    required this.filter,
    required this.isArabic,
    required this.onChanged,
  });

  final NotificationReadFilter filter;
  final bool isArabic;
  final ValueChanged<NotificationReadFilter> onChanged;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          _Chip(
            label: isArabic ? 'الكل' : 'All',
            selected: filter == NotificationReadFilter.all,
            onTap: () => onChanged(NotificationReadFilter.all),
          ),
          const SizedBox(width: 8),
          _Chip(
            label: isArabic ? 'غير مقروء' : 'Unread',
            selected: filter == NotificationReadFilter.unread,
            onTap: () => onChanged(NotificationReadFilter.unread),
          ),
          const SizedBox(width: 8),
          _Chip(
            label: isArabic ? 'مقروء' : 'Read',
            selected: filter == NotificationReadFilter.read,
            onTap: () => onChanged(NotificationReadFilter.read),
          ),
        ],
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return PressableScale(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: selected ? AppColors.ink : AppColors.white,
          borderRadius: BorderRadius.circular(99),
          border: Border.all(
            color: selected ? AppColors.ink : AppColors.line,
          ),
        ),
        child: Text(
          label,
          style: AppText.caption.copyWith(
            color: selected ? AppColors.white : AppColors.inkSoft,
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle({required this.title, this.trailing});

  final String title;
  final String? trailing;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Text(
          title,
          style: AppText.title.copyWith(fontSize: 15, letterSpacing: -0.2),
        ),
        if (trailing != null) ...[
          const Spacer(),
          Text(
            trailing!,
            style: AppText.caption.copyWith(
              color: AppColors.ink,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ],
    );
  }
}

class _NotificationCard extends StatelessWidget {
  const _NotificationCard({
    required this.item,
    required this.strings,
    required this.onTap,
  });

  final AppNotification item;
  final AppStrings strings;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final locale = Localizations.localeOf(context).languageCode;
    final title = item.textTitle(locale);
    final body = item.textBody(locale);
    final when = formatTripDate(item.createdAt, locale);
    final unread = item.isUnread;

    return PressableScale(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        width: double.infinity,
        padding: const EdgeInsets.fromLTRB(16, 16, 14, 16),
        decoration: BoxDecoration(
          color: unread ? AppColors.primarySoft : AppColors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: unread ? AppColors.primaryMuted : AppColors.line,
          ),
          boxShadow: [
            BoxShadow(
              color: AppColors.ink.withValues(alpha: unread ? 0.05 : 0.03),
              blurRadius: 16,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: unread ? AppColors.ink : AppColors.surfaceAlt,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(
                unread
                    ? Icons.notifications_active_rounded
                    : Icons.notifications_none_rounded,
                color: unread ? AppColors.primary : AppColors.muted,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          title.isEmpty
                              ? strings.t('notifications.title')
                              : title,
                          style: AppText.title.copyWith(fontSize: 15),
                        ),
                      ),
                      if (unread)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.primary,
                            borderRadius: BorderRadius.circular(99),
                          ),
                          child: Text(
                            strings.t('notifications.unread'),
                            style: AppText.caption.copyWith(
                              color: AppColors.white,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                    ],
                  ),
                  if (body.isNotEmpty) ...[
                    const SizedBox(height: 6),
                    Text(
                      body,
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                      style: AppText.bodyMuted,
                    ),
                  ],
                  if (when != null) ...[
                    const SizedBox(height: 10),
                    Text(
                      when,
                      style: AppText.caption.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _EmptyPanel extends StatelessWidget {
  const _EmptyPanel({
    required this.icon,
    required this.title,
    required this.subtitle,
    this.actionLabel,
    this.onAction,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(28),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: AppColors.line),
      ),
      child: Column(
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              color: AppColors.surfaceAlt,
              borderRadius: BorderRadius.circular(18),
            ),
            child: Icon(icon, color: AppColors.muted),
          ),
          const SizedBox(height: 14),
          Text(title, style: AppText.title, textAlign: TextAlign.center),
          const SizedBox(height: 6),
          Text(
            subtitle,
            style: AppText.bodyMuted,
            textAlign: TextAlign.center,
          ),
          if (actionLabel != null && onAction != null) ...[
            const SizedBox(height: 16),
            TextButton(onPressed: onAction, child: Text(actionLabel!)),
          ],
        ],
      ),
    );
  }
}
