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
import '../../../../shared/widgets/trip_route_label.dart';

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
                _OrderTripCard(
                  trip: current!,
                  strings: strings,
                  isArabic: isArabic,
                  onOpenDetails: () => onOpenTrip(current!),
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
              _OrderTripQueue(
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
          _OrderTripCard(
            trip: current!,
            strings: strings,
            isArabic: isArabic,
            onOpenDetails: () => onOpenTrip(current!),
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
        _OrderTripQueue(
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

class _OrderTripQueue extends StatelessWidget {
  const _OrderTripQueue({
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
        for (var i = 0; i < trips.length; i++) ...[
          if (i > 0) const SizedBox(height: 14),
          _OrderTripCard(
            trip: trips[i],
            strings: strings,
            isArabic: isArabic,
            onOpenDetails: () => onOpenTrip(trips[i]),
          ),
        ],
      ],
    );
  }
}

class _OrderTripCard extends StatelessWidget {
  const _OrderTripCard({
    required this.trip,
    required this.strings,
    required this.isArabic,
    required this.onOpenDetails,
  });

  final Trip trip;
  final AppStrings strings;
  final bool isArabic;
  final VoidCallback onOpenDetails;

  bool get _inProgress {
    final stage = trip.status.displayStage;
    return stage != TripStatus.delivered && stage != TripStatus.cancelled;
  }

  @override
  Widget build(BuildContext context) {
    final pickup = _place(trip.pickupCity, trip.pickupLabel);
    final delivery = _place(trip.deliveryCity, trip.deliveryLabel);
    final date = formatTripDate(
      trip.tripDateRaw,
      Localizations.localeOf(context).languageCode,
    );
    final badge = _badgeFor(trip, isArabic);
    final actionLabel = _inProgress
        ? (isArabic ? 'متابعة التفاصيل' : 'Continue details')
        : (isArabic ? 'عرض التفاصيل' : 'View details');
    final metaParts = <String>[
      if (trip.truck?.plateNumber != null) trip.truck!.plateNumber!,
      trip.reference,
    ];

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.line),
        boxShadow: [
          BoxShadow(
            color: AppColors.ink.withValues(alpha: 0.04),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _Thumb(
                inProgress: _inProgress,
                cancelled: trip.status.displayStage == TripStatus.cancelled,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Text(
                            delivery,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppText.title.copyWith(fontSize: 16),
                          ),
                        ),
                        const SizedBox(width: 8),
                        _StatusBadge(
                          label: badge.label,
                          foreground: badge.fg,
                          background: badge.bg,
                        ),
                      ],
                    ),
                    if (date != null) ...[
                      const SizedBox(height: 4),
                      Text(
                        date,
                        style: AppText.caption.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                    const SizedBox(height: 8),
                    TripRouteLabel(
                      origin: pickup,
                      destination: delivery,
                      style: AppText.caption.copyWith(
                        color: AppColors.inkSoft,
                        fontWeight: FontWeight.w700,
                        fontSize: 13,
                      ),
                      arrowColor: AppColors.inkSoft,
                    ),
                    if (metaParts.isNotEmpty) ...[
                      const SizedBox(height: 6),
                      Text(
                        metaParts.join('  ·  '),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppText.caption.copyWith(
                          color: AppColors.muted,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          _ActionButton(
            label: actionLabel,
            onTap: onOpenDetails,
          ),
        ],
      ),
    );
  }
}

class _Thumb extends StatelessWidget {
  const _Thumb({
    required this.inProgress,
    required this.cancelled,
  });

  final bool inProgress;
  final bool cancelled;

  @override
  Widget build(BuildContext context) {
    final bg = cancelled
        ? AppColors.dangerSoft
        : inProgress
            ? AppColors.primarySoft
            : AppColors.successSoft;
    final fg = cancelled
        ? AppColors.danger
        : inProgress
            ? AppColors.primary
            : AppColors.success;
    final icon = cancelled
        ? Icons.cancel_outlined
        : inProgress
            ? Icons.local_shipping_rounded
            : Icons.check_circle_outline_rounded;

    return Container(
      width: 72,
      height: 72,
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Icon(icon, color: fg, size: 30),
    );
  }
}

class _StatusBadge extends StatelessWidget {
  const _StatusBadge({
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
        borderRadius: BorderRadius.circular(99),
      ),
      child: Text(
        label,
        style: AppText.caption.copyWith(
          color: foreground,
          fontWeight: FontWeight.w800,
          fontSize: 11,
        ),
      ),
    );
  }
}

class _BadgeStyle {
  const _BadgeStyle(this.label, this.fg, this.bg);
  final String label;
  final Color fg;
  final Color bg;
}

_BadgeStyle _badgeFor(Trip trip, bool isArabic) {
  final stage = trip.status.displayStage;
  if (stage == TripStatus.cancelled) {
    return _BadgeStyle(
      isArabic ? 'ملغاة' : 'Canceled',
      AppColors.danger,
      AppColors.dangerSoft,
    );
  }
  if (stage == TripStatus.delivered) {
    return _BadgeStyle(
      isArabic ? 'مكتملة' : 'Completed',
      AppColors.success,
      AppColors.successSoft,
    );
  }
  return _BadgeStyle(
    isArabic ? 'قيد التنفيذ' : 'In Progress',
    AppColors.primaryDark,
    AppColors.primarySoft,
  );
}

class _ActionButton extends StatelessWidget {
  const _ActionButton({
    required this.label,
    required this.onTap,
  });

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return PressableScale(
      onTap: onTap,
      child: Container(
        height: 46,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: AppColors.primary,
          borderRadius: BorderRadius.circular(99),
          border: Border.all(color: AppColors.primary, width: 1.4),
        ),
        child: Text(
          label,
          style: AppText.button.copyWith(
            color: AppColors.white,
            fontSize: 14,
          ),
        ),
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
