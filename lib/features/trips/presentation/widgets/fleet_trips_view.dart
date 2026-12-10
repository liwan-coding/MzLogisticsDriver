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
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';
    final pickup = _place(trip.pickupCity, trip.pickupLabel);
    final delivery = _place(trip.deliveryCity, trip.deliveryLabel);
    final progress =
        ((trip.status.progressIndex + 1) / TripStatus.visibleFlow.length)
            .clamp(0.18, 1.0);
    final date = formatTripDate(
      trip.tripDateRaw,
      Localizations.localeOf(context).languageCode,
    );
    final status = _tripStatusStyle(trip.status.displayStage, strings);

    return PressableScale(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: const Color(0xFFFFF6EF),
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: AppColors.primaryMuted),
          boxShadow: [
            BoxShadow(
              color: AppColors.primary.withValues(alpha: 0.12),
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
                _StatusPill(
                  label: status.label,
                  foreground: status.fg,
                  background: status.bg,
                ),
              ],
            ),
            const SizedBox(height: 16),
            _StopLine(
              color: const Color(0xFF059669),
              ring: const Color(0xFFA7F3D0),
              label: isArabic ? 'تحميل' : 'Pickup',
              value: pickup,
            ),
            Padding(
              padding: const EdgeInsetsDirectional.only(start: 5),
              child: Container(
                width: 2,
                height: 10,
                color: const Color(0xFFFDBA74),
              ),
            ),
            _StopLine(
              color: AppColors.primary,
              ring: AppColors.primaryMuted,
              label: isArabic ? 'تسليم' : 'Drop-off',
              value: delivery,
              emphasize: true,
            ),
            const SizedBox(height: 16),
            ClipRRect(
              borderRadius: BorderRadius.circular(99),
              child: LinearProgressIndicator(
                value: progress,
                minHeight: 8,
                backgroundColor: AppColors.white,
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
            const SizedBox(height: 18),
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
        for (final trip in trips)
          _RideTripCard(
            trip: trip,
            strings: strings,
            isArabic: isArabic,
            onTap: () => onOpenTrip(trip),
          ),
      ],
    );
  }
}

class _RideTripCard extends StatelessWidget {
  const _RideTripCard({
    required this.trip,
    required this.strings,
    required this.isArabic,
    required this.onTap,
  });

  final Trip trip;
  final AppStrings strings;
  final bool isArabic;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final pickup = _place(trip.pickupCity, trip.pickupLabel);
    final delivery = _place(trip.deliveryCity, trip.deliveryLabel);
    final date = formatTripDate(
      trip.tripDateRaw,
      Localizations.localeOf(context).languageCode,
    );
    final stage = trip.status.displayStage;
    final cancelled = stage == TripStatus.cancelled;
    final completed = stage == TripStatus.delivered;
    final inProgress = !cancelled && !completed;
    final status = _tripStatusStyle(stage, strings);
    final tone = _cardTone(stage);

    return PressableScale(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.fromLTRB(12, 14, 10, 14),
        decoration: BoxDecoration(
          color: tone.bg,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: tone.border),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _RouteThumb(
              inProgress: inProgress,
              cancelled: cancelled,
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
                          date ?? trip.reference,
                          style: AppText.caption.copyWith(
                            color: AppColors.inkSoft,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      _StatusPill(
                        label: status.label,
                        foreground: status.fg,
                        background: status.bg,
                      ),
                    ],
                  ),
                  if (date != null) ...[
                    const SizedBox(height: 4),
                    Text(
                      trip.reference,
                      style: AppText.caption.copyWith(
                        color: AppColors.muted,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                  const SizedBox(height: 12),
                  _StopLine(
                    color: const Color(0xFF059669),
                    ring: const Color(0xFFA7F3D0),
                    label: isArabic ? 'تحميل' : 'Pickup',
                    value: pickup,
                  ),
                  Padding(
                    padding: const EdgeInsetsDirectional.only(start: 5),
                    child: Container(
                      width: 2,
                      height: 10,
                      color: const Color(0xFFFDBA74),
                    ),
                  ),
                  _StopLine(
                    color: AppColors.primary,
                    ring: AppColors.primaryMuted,
                    label: isArabic ? 'تسليم' : 'Drop-off',
                    value: delivery,
                    emphasize: true,
                  ),
                ],
              ),
            ),
            const SizedBox(width: 4),
            Padding(
              padding: const EdgeInsets.only(top: 10),
              child: Icon(
                Icons.chevron_right_rounded,
                color: status.fg,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _RouteThumb extends StatelessWidget {
  const _RouteThumb({
    required this.inProgress,
    required this.cancelled,
  });

  final bool inProgress;
  final bool cancelled;

  @override
  Widget build(BuildContext context) {
    final bg = cancelled
        ? const Color(0xFFFEE2E2)
        : inProgress
            ? const Color(0xFFFFE8D6)
            : const Color(0xFFD1FAE5);
    final fg = cancelled
        ? AppColors.danger
        : inProgress
            ? AppColors.primaryDark
            : const Color(0xFF047857);
    final border = cancelled
        ? const Color(0xFFFECACA)
        : inProgress
            ? AppColors.primaryMuted
            : const Color(0xFF6EE7B7);

    return Container(
      width: 56,
      height: 56,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            bg,
            Color.lerp(bg, Colors.white, 0.35)!,
          ],
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: border, width: 1.4),
      ),
      child: Icon(
        cancelled ? Icons.cancel_rounded : Icons.route_rounded,
        color: fg,
        size: 28,
      ),
    );
  }
}

class _StopLine extends StatelessWidget {
  const _StopLine({
    required this.color,
    required this.ring,
    required this.label,
    required this.value,
    this.emphasize = false,
  });

  final Color color;
  final Color ring;
  final String label;
  final String value;
  final bool emphasize;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 4),
          child: Container(
            width: 14,
            height: 14,
            decoration: BoxDecoration(
              color: ring,
              shape: BoxShape.circle,
              border: Border.all(color: color, width: 3),
            ),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: AppText.caption.copyWith(
                  color: color,
                  fontWeight: FontWeight.w900,
                  fontSize: 11,
                  letterSpacing: 0.2,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                value,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: emphasize
                    ? AppText.title.copyWith(
                        fontSize: 16,
                        color: AppColors.ink,
                      )
                    : AppText.body.copyWith(
                        fontWeight: FontWeight.w700,
                        color: AppColors.inkSoft,
                      ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _StatusPill extends StatelessWidget {
  const _StatusPill({
    required this.label,
    required this.foreground,
    required this.background,
  });

  final String label;
  final Color foreground;
  final Color background;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: foreground.withValues(alpha: 0.28)),
      ),
      child: Text(
        label,
        style: AppText.caption.copyWith(
          color: foreground,
          fontWeight: FontWeight.w900,
          fontSize: 11,
        ),
      ),
    );
  }
}

({Color bg, Color border}) _cardTone(TripStatus stage) {
  return switch (stage) {
    TripStatus.cancelled => (
        bg: const Color(0xFFFFF1F1),
        border: const Color(0xFFFECACA),
      ),
    TripStatus.delivered => (
        bg: const Color(0xFFECFBF6),
        border: const Color(0xFF99F6E4),
      ),
    TripStatus.inTransit => (
        bg: const Color(0xFFFFF0E6),
        border: const Color(0xFFFDBA74),
      ),
    TripStatus.loaded => (
        bg: const Color(0xFFFFF6EF),
        border: AppColors.primaryMuted,
      ),
    _ => (
        bg: const Color(0xFFFFF8F3),
        border: AppColors.primaryMuted,
      ),
  };
}

({String label, Color fg, Color bg}) _tripStatusStyle(
  TripStatus stage,
  AppStrings strings,
) {
  return switch (stage) {
    TripStatus.cancelled => (
        label: strings.t(stage.labelKey),
        fg: const Color(0xFFB91C1C),
        bg: const Color(0xFFFEE2E2),
      ),
    TripStatus.delivered => (
        label: strings.t(stage.labelKey),
        fg: const Color(0xFF047857),
        bg: const Color(0xFFD1FAE5),
      ),
    TripStatus.inTransit => (
        label: strings.t(stage.labelKey),
        fg: const Color(0xFFC2410C),
        bg: const Color(0xFFFFEDD5),
      ),
    TripStatus.loaded => (
        label: strings.t(stage.labelKey),
        fg: AppColors.primaryDark,
        bg: const Color(0xFFFFE8D6),
      ),
    _ => (
        label: strings.t(stage.labelKey),
        fg: AppColors.primaryDark,
        bg: const Color(0xFFFFE8D6),
      ),
  };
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
