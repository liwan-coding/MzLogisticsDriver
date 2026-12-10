import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../core/l10n/app_strings.dart';
import '../../../../core/l10n/date_format.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text.dart';
import '../../../../core/utils/breakpoints.dart';
import '../../../../shared/models/trip.dart';
import '../../../../shared/models/trip_status.dart';
import '../../../../shared/widgets/pressable_scale.dart';

/// Complete trips dashboard redesign (desktop multi-column + mobile timeline).
class FleetTripsView extends StatelessWidget {
  const FleetTripsView({
    super.key,
    required this.greeting,
    required this.dateLabel,
    required this.strings,
    required this.current,
    required this.assigned,
    required this.activeCount,
    required this.usingSamples,
    required this.onOpenTrip,
    required this.onRefresh,
    required this.userInitial,
    required this.notificationCount,
    required this.onNotifications,
  });

  final String greeting;
  final String dateLabel;
  final AppStrings strings;
  final Trip? current;
  final List<Trip> assigned;
  final int activeCount;
  final bool usingSamples;
  final ValueChanged<Trip> onOpenTrip;
  final Future<void> Function() onRefresh;
  final String userInitial;
  final int notificationCount;
  final VoidCallback onNotifications;

  static const SystemUiOverlayStyle overlay = SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.dark,
    statusBarBrightness: Brightness.light,
    systemNavigationBarColor: AppColors.white,
    systemNavigationBarIconBrightness: Brightness.dark,
  );

  @override
  Widget build(BuildContext context) {
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';
    final desktop = Breakpoints.isDesktop(context);
    final inTransitCount = [
      ?current,
      ...assigned,
    ].where((t) => t.status.displayStage == TripStatus.inTransit).length;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: overlay,
      child: ColoredBox(
        color: AppColors.surface,
        child: RefreshIndicator(
          color: AppColors.primary,
          backgroundColor: AppColors.white,
          onRefresh: onRefresh,
          child: CustomScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            slivers: [
              SliverToBoxAdapter(
                child: _DashboardHeader(
                  greeting: greeting,
                  dateLabel: dateLabel,
                  userInitial: userInitial,
                  notificationCount: notificationCount,
                  onNotifications: onNotifications,
                  isArabic: isArabic,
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
                      if (usingSamples) ...[
                        _SampleNote(isArabic: isArabic),
                        const SizedBox(height: 16),
                      ],
                      _StatsRow(
                        active: activeCount,
                        inTransit: inTransitCount,
                        queue: assigned.length,
                        isArabic: isArabic,
                      ),
                      const SizedBox(height: 22),
                      if (desktop)
                        _DesktopBody(
                          current: current,
                          assigned: assigned,
                          strings: strings,
                          isArabic: isArabic,
                          onOpenTrip: onOpenTrip,
                        )
                      else
                        _MobileBody(
                          current: current,
                          assigned: assigned,
                          strings: strings,
                          isArabic: isArabic,
                          onOpenTrip: onOpenTrip,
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

class _DashboardHeader extends StatelessWidget {
  const _DashboardHeader({
    required this.greeting,
    required this.dateLabel,
    required this.userInitial,
    required this.notificationCount,
    required this.onNotifications,
    required this.isArabic,
  });

  final String greeting;
  final String dateLabel;
  final String userInitial;
  final int notificationCount;
  final VoidCallback onNotifications;
  final bool isArabic;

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
        children: [
          CircleAvatar(
            radius: 24,
            backgroundColor: AppColors.ink,
            child: Text(
              userInitial,
              style: AppText.title.copyWith(color: AppColors.white),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  dateLabel,
                  style: AppText.caption.copyWith(
                    color: AppColors.muted,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  greeting,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppText.heading.copyWith(
                    fontSize: desktop ? 24 : 20,
                    letterSpacing: -0.4,
                  ),
                ),
              ],
            ),
          ),
          Material(
            color: AppColors.white,
            shape: const CircleBorder(
              side: BorderSide(color: AppColors.line),
            ),
            child: InkWell(
              customBorder: const CircleBorder(),
              onTap: onNotifications,
              child: SizedBox(
                width: 46,
                height: 46,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    const Icon(
                      Icons.notifications_none_rounded,
                      color: AppColors.ink,
                    ),
                    if (notificationCount > 0)
                      PositionedDirectional(
                        top: 10,
                        end: 10,
                        child: Container(
                          width: 9,
                          height: 9,
                          decoration: const BoxDecoration(
                            color: AppColors.primary,
                            shape: BoxShape.circle,
                          ),
                        ),
                      ),
                  ],
                ),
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
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.line),
      ),
      child: Text(
        isArabic
            ? 'معاينة بعينات — تُستبدل عند وصول رحلات حقيقية'
            : 'Sample preview — replaced when live trips arrive',
        style: AppText.caption.copyWith(
          color: AppColors.muted,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

class _StatsRow extends StatelessWidget {
  const _StatsRow({
    required this.active,
    required this.inTransit,
    required this.queue,
    required this.isArabic,
  });

  final int active;
  final int inTransit;
  final int queue;
  final bool isArabic;

  @override
  Widget build(BuildContext context) {
    final items = [
      (active, isArabic ? 'نشطة' : 'Active', AppColors.ink),
      (inTransit, isArabic ? 'في الطريق' : 'En route', AppColors.primary),
      (queue, isArabic ? 'طابور' : 'Queue', AppColors.info),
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

class _DesktopBody extends StatelessWidget {
  const _DesktopBody({
    required this.current,
    required this.assigned,
    required this.strings,
    required this.isArabic,
    required this.onOpenTrip,
  });

  final Trip? current;
  final List<Trip> assigned;
  final AppStrings strings;
  final bool isArabic;
  final ValueChanged<Trip> onOpenTrip;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          flex: 5,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _SectionTitle(
                title: isArabic ? 'الرحلة الجارية' : 'Active trip',
              ),
              const SizedBox(height: 12),
              if (current != null)
                _PremiumActiveTrip(
                  trip: current!,
                  strings: strings,
                  onTap: () => onOpenTrip(current!),
                )
              else
                _EmptyPanel(
                  title: strings.t('home.no_current'),
                  subtitle: strings.t('home.no_current_hint'),
                ),
            ],
          ),
        ),
        const SizedBox(width: 20),
        Expanded(
          flex: 4,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _SectionTitle(
                title: strings.t('home.assigned'),
                trailing: '${assigned.length}',
              ),
              const SizedBox(height: 12),
              _TimelineQueue(
                trips: assigned,
                strings: strings,
                isArabic: isArabic,
                onOpenTrip: onOpenTrip,
                emptyTitle: isArabic
                    ? 'لا رحلات في الطابور'
                    : 'Queue is empty',
                emptySubtitle: isArabic
                    ? 'ستظهر التعيينات الجديدة هنا.'
                    : 'New assignments will show up here.',
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _MobileBody extends StatelessWidget {
  const _MobileBody({
    required this.current,
    required this.assigned,
    required this.strings,
    required this.isArabic,
    required this.onOpenTrip,
  });

  final Trip? current;
  final List<Trip> assigned;
  final AppStrings strings;
  final bool isArabic;
  final ValueChanged<Trip> onOpenTrip;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _SectionTitle(
          title: isArabic ? 'الرحلة الجارية' : 'Active trip',
        ),
        const SizedBox(height: 12),
        if (current != null)
          _PremiumActiveTrip(
            trip: current!,
            strings: strings,
            onTap: () => onOpenTrip(current!),
          )
        else
          _EmptyPanel(
            title: strings.t('home.no_current'),
            subtitle: strings.t('home.no_current_hint'),
          ),
        const SizedBox(height: 26),
        _SectionTitle(
          title: strings.t('home.assigned'),
          trailing: '${assigned.length}',
        ),
        const SizedBox(height: 12),
        _TimelineQueue(
          trips: assigned,
          strings: strings,
          isArabic: isArabic,
          onOpenTrip: onOpenTrip,
          emptyTitle: isArabic ? 'لا رحلات في الطابور' : 'Queue is empty',
          emptySubtitle: isArabic
              ? 'ستظهر التعيينات الجديدة هنا.'
              : 'New assignments will show up here.',
        ),
      ],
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
          style: AppText.title.copyWith(
            fontSize: 15,
            letterSpacing: -0.2,
          ),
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

class _PremiumActiveTrip extends StatelessWidget {
  const _PremiumActiveTrip({
    required this.trip,
    required this.strings,
    required this.onTap,
  });

  final Trip trip;
  final AppStrings strings;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final pickup = _place(trip.pickupCity, trip.pickupLabel);
    final delivery = _place(trip.deliveryCity, trip.deliveryLabel);
    final progress =
        ((trip.status.progressIndex + 1) / TripStatus.visibleFlow.length)
            .clamp(0.18, 1.0);
    final date = formatTripDate(
      trip.tripDateRaw,
      Localizations.localeOf(context).languageCode,
    );

    return PressableScale(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(24),
          boxShadow: [
            BoxShadow(
              color: AppColors.ink.withValues(alpha: 0.06),
              blurRadius: 28,
              offset: const Offset(0, 12),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    color: AppColors.ink,
                    borderRadius: BorderRadius.circular(99),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 7,
                        height: 7,
                        decoration: const BoxDecoration(
                          color: AppColors.primary,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        strings.t('home.live'),
                        style: AppText.caption.copyWith(
                          color: AppColors.white,
                          fontWeight: FontWeight.w800,
                          fontSize: 11,
                        ),
                      ),
                    ],
                  ),
                ),
                const Spacer(),
                Text(
                  strings.t(trip.status.labelKey),
                  style: AppText.caption.copyWith(
                    color: AppColors.primaryDark,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),
            Text(
              delivery,
              style: AppText.display.copyWith(
                fontSize: 28,
                letterSpacing: -0.8,
                height: 1.1,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              Localizations.localeOf(context).languageCode == 'ar'
                  ? 'الشحنة: من $pickup الى $delivery'
                  : 'Shipment: from $pickup to $delivery',
              style: AppText.body.copyWith(
                color: AppColors.muted,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 18),
            ClipRRect(
              borderRadius: BorderRadius.circular(99),
              child: LinearProgressIndicator(
                value: progress,
                minHeight: 8,
                backgroundColor: AppColors.surfaceAlt,
                color: AppColors.primary,
              ),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Text(
                  trip.reference,
                  style: AppText.caption.copyWith(fontWeight: FontWeight.w700),
                ),
                if (date != null) ...[
                  Text('  ·  ', style: AppText.caption),
                  Text(date, style: AppText.caption),
                ],
                const Spacer(),
                Text(
                  '${(progress * 100).round()}%',
                  style: AppText.caption.copyWith(
                    color: AppColors.ink,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              height: 54,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: AppColors.ink,
                  borderRadius: BorderRadius.circular(54 / 2),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      strings.t('home.open_trip'),
                      style: AppText.button.copyWith(color: AppColors.white),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      width: 28,
                      height: 28,
                      decoration: const BoxDecoration(
                        color: AppColors.primary,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.arrow_forward_rounded,
                        color: AppColors.white,
                        size: 16,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TimelineQueue extends StatelessWidget {
  const _TimelineQueue({
    required this.trips,
    required this.strings,
    required this.isArabic,
    required this.onOpenTrip,
    required this.emptyTitle,
    required this.emptySubtitle,
  });

  final List<Trip> trips;
  final AppStrings strings;
  final bool isArabic;
  final ValueChanged<Trip> onOpenTrip;
  final String emptyTitle;
  final String emptySubtitle;

  @override
  Widget build(BuildContext context) {
    if (trips.isEmpty) {
      return _EmptyPanel(title: emptyTitle, subtitle: emptySubtitle);
    }

    return Column(
      children: [
        for (var i = 0; i < trips.length; i++)
          _TimelineItem(
            trip: trips[i],
            strings: strings,
            isLast: i == trips.length - 1,
            onTap: () => onOpenTrip(trips[i]),
          ),
      ],
    );
  }
}

class _TimelineItem extends StatelessWidget {
  const _TimelineItem({
    required this.trip,
    required this.strings,
    required this.isLast,
    required this.onTap,
  });

  final Trip trip;
  final AppStrings strings;
  final bool isLast;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final pickup = _place(trip.pickupCity, trip.pickupLabel);
    final delivery = _place(trip.deliveryCity, trip.deliveryLabel);
    final date = formatTripDate(
      trip.tripDateRaw,
      Localizations.localeOf(context).languageCode,
    );

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            width: 28,
            child: Column(
              children: [
                Container(
                  width: 12,
                  height: 12,
                  decoration: BoxDecoration(
                    color: AppColors.white,
                    shape: BoxShape.circle,
                    border: Border.all(color: AppColors.ink, width: 2.5),
                  ),
                ),
                if (!isLast)
                  Expanded(
                    child: Container(
                      width: 2,
                      margin: const EdgeInsets.symmetric(vertical: 4),
                      color: AppColors.line,
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(bottom: isLast ? 0 : 12),
              child: PressableScale(
                onTap: onTap,
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.fromLTRB(14, 14, 12, 14),
                  decoration: BoxDecoration(
                    color: AppColors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppColors.line),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              trip.reference,
                              style: AppText.title.copyWith(fontSize: 14),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              Localizations.localeOf(context).languageCode ==
                                      'ar'
                                  ? 'الشحنة: من $pickup الى $delivery'
                                  : 'Shipment: from $pickup to $delivery',
                              style: AppText.caption.copyWith(
                                color: AppColors.inkSoft,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            if (date != null) ...[
                              const SizedBox(height: 4),
                              Text(date, style: AppText.caption),
                            ],
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        strings.t(trip.status.labelKey),
                        style: AppText.caption.copyWith(
                          color: AppColors.muted,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(width: 4),
                      const Icon(
                        Icons.chevron_right_rounded,
                        color: AppColors.muted,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _EmptyPanel extends StatelessWidget {
  const _EmptyPanel({required this.title, required this.subtitle});

  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.line),
      ),
      child: Column(
        children: [
          const Icon(Icons.inbox_outlined, color: AppColors.muted, size: 28),
          const SizedBox(height: 10),
          Text(title, style: AppText.title, textAlign: TextAlign.center),
          const SizedBox(height: 4),
          Text(
            subtitle,
            style: AppText.bodyMuted,
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

String _place(String? city, String label) {
  final trimmed = city?.trim() ?? '';
  if (trimmed.isNotEmpty) return trimmed;
  if (label.trim().isEmpty) return '—';
  return label.split(',').last.trim();
}
