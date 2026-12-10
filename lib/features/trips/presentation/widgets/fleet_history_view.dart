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

enum HistoryStatusFilter { all, completed, cancelled }

/// Ride-history style layout for السجل.
class FleetHistoryView extends StatefulWidget {
  const FleetHistoryView({
    super.key,
    required this.trips,
    required this.strings,
    required this.onOpenTrip,
    required this.onRefresh,
    this.usingSamples = false,
  });

  final List<Trip> trips;
  final AppStrings strings;
  final ValueChanged<Trip> onOpenTrip;
  final Future<void> Function() onRefresh;
  final bool usingSamples;

  static const SystemUiOverlayStyle overlay = SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.dark,
    statusBarBrightness: Brightness.light,
    systemNavigationBarColor: AppColors.white,
    systemNavigationBarIconBrightness: Brightness.dark,
  );

  @override
  State<FleetHistoryView> createState() => _FleetHistoryViewState();
}

class _FleetHistoryViewState extends State<FleetHistoryView> {
  HistoryStatusFilter _status = HistoryStatusFilter.all;

  List<Trip> get _filtered {
    return widget.trips.where((trip) {
      return switch (_status) {
        HistoryStatusFilter.all => true,
        HistoryStatusFilter.completed =>
          trip.status.displayStage == TripStatus.delivered,
        HistoryStatusFilter.cancelled =>
          trip.status.displayStage == TripStatus.cancelled,
      };
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';
    final desktop = Breakpoints.isDesktop(context);
    final trips = widget.trips;
    final filtered = _filtered;
    final hPad = desktop ? 28.0 : 16.0;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: FleetHistoryView.overlay,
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
                child: _RideHistoryHeader(isArabic: isArabic),
              ),
              if (widget.usingSamples)
                SliverToBoxAdapter(
                  child: Padding(
                    padding: EdgeInsets.fromLTRB(hPad, 0, hPad, 8),
                    child: _SampleNote(isArabic: isArabic),
                  ),
                ),
              SliverToBoxAdapter(
                child: _RideTabs(
                  selected: _status,
                  isArabic: isArabic,
                  onChanged: (v) => setState(() => _status = v),
                ),
              ),
              const SliverToBoxAdapter(
                child: Divider(height: 1, thickness: 1, color: AppColors.line),
              ),
              if (trips.isEmpty)
                SliverFillRemaining(
                  hasScrollBody: false,
                  child: _EmptyPanel(
                    title: widget.strings.t('history.empty'),
                    subtitle: isArabic
                        ? 'ستظهر رحلاتك هنا عند اكتمالها.'
                        : 'Your trips will appear here once completed.',
                  ),
                )
              else if (filtered.isEmpty)
                SliverFillRemaining(
                  hasScrollBody: false,
                  child: _EmptyPanel(
                    title: isArabic
                        ? 'لا رحلات في هذا التبويب'
                        : 'No trips in this tab',
                    subtitle: isArabic
                        ? 'جرّب تبويبًا آخر.'
                        : 'Try another tab.',
                    actionLabel: isArabic ? 'عرض الكل' : 'Show all',
                    onAction: () => setState(
                      () => _status = HistoryStatusFilter.all,
                    ),
                  ),
                )
              else
                SliverPadding(
                  padding: EdgeInsets.fromLTRB(hPad, 8, hPad, desktop ? 40 : 28),
                  sliver: SliverList.separated(
                    itemCount: filtered.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 4),
                    itemBuilder: (context, index) {
                      final trip = filtered[index];
                      return _RideHistoryCard(
                        trip: trip,
                        strings: widget.strings,
                        isArabic: isArabic,
                        onOpen: () => widget.onOpenTrip(trip),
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

class _RideHistoryHeader extends StatelessWidget {
  const _RideHistoryHeader({required this.isArabic});

  final bool isArabic;

  @override
  Widget build(BuildContext context) {
    final desktop = Breakpoints.isDesktop(context);
    return Padding(
      padding: EdgeInsets.fromLTRB(
        desktop ? 28 : 16,
        MediaQuery.paddingOf(context).top + 16,
        desktop ? 28 : 16,
        12,
      ),
      child: Text(
        isArabic ? 'سجل الرحلات' : 'Ride history',
        style: AppText.heading.copyWith(
          fontSize: desktop ? 28 : 24,
          letterSpacing: -0.5,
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
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.line),
      ),
      child: Text(
        isArabic
            ? 'معاينة بعينات — تُستبدل عند وصول سجل حقيقي'
            : 'Sample preview — replaced when live history arrives',
        style: AppText.caption.copyWith(
          color: AppColors.muted,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

class _RideTabs extends StatelessWidget {
  const _RideTabs({
    required this.selected,
    required this.isArabic,
    required this.onChanged,
  });

  final HistoryStatusFilter selected;
  final bool isArabic;
  final ValueChanged<HistoryStatusFilter> onChanged;

  @override
  Widget build(BuildContext context) {
    final desktop = Breakpoints.isDesktop(context);
    final items = [
      (HistoryStatusFilter.all, isArabic ? 'الكل' : 'All'),
      (HistoryStatusFilter.completed, isArabic ? 'مكتملة' : 'Completed'),
      (HistoryStatusFilter.cancelled, isArabic ? 'ملغاة' : 'Canceled'),
    ];

    return Padding(
      padding: EdgeInsets.fromLTRB(desktop ? 28 : 16, 4, desktop ? 28 : 16, 0),
      child: Row(
        children: [
          for (final item in items)
            Expanded(
              child: InkWell(
                onTap: () => onChanged(item.$1),
                child: Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      child: Text(
                        item.$2,
                        textAlign: TextAlign.center,
                        style: AppText.title.copyWith(
                          fontSize: 14,
                          color: selected == item.$1
                              ? AppColors.primary
                              : AppColors.muted,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 180),
                      height: 3,
                      width: double.infinity,
                      color: selected == item.$1
                          ? AppColors.primary
                          : Colors.transparent,
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _RideHistoryCard extends StatelessWidget {
  const _RideHistoryCard({
    required this.trip,
    required this.strings,
    required this.isArabic,
    required this.onOpen,
  });

  final Trip trip;
  final AppStrings strings;
  final bool isArabic;
  final VoidCallback onOpen;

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
    final status = _statusStyle(stage, isArabic);

    return PressableScale(
      onTap: onOpen,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 8),
        padding: const EdgeInsets.fromLTRB(12, 14, 10, 14),
        decoration: BoxDecoration(
          color: cancelled
              ? const Color(0xFFFFF1F1)
              : inProgress
                  ? const Color(0xFFFFF6EF)
                  : const Color(0xFFECFBF6),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: cancelled
                ? const Color(0xFFFECACA)
                : inProgress
                    ? AppColors.primaryMuted
                    : const Color(0xFF99F6E4),
          ),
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
                      if (date != null)
                        Expanded(
                          child: Text(
                            date,
                            style: AppText.caption.copyWith(
                              color: AppColors.inkSoft,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        )
                      else
                        const Spacer(),
                      _StatusPill(
                        label: status.label,
                        foreground: status.fg,
                        background: status.bg,
                      ),
                    ],
                  ),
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

({String label, Color fg, Color bg}) _statusStyle(
  TripStatus stage,
  bool isArabic,
) {
  if (stage == TripStatus.cancelled) {
    return (
      label: isArabic ? 'ملغاة' : 'Canceled',
      fg: const Color(0xFFB91C1C),
      bg: const Color(0xFFFEE2E2),
    );
  }
  if (stage == TripStatus.delivered) {
    return (
      label: isArabic ? 'مكتملة' : 'Completed',
      fg: const Color(0xFF047857),
      bg: const Color(0xFFD1FAE5),
    );
  }
  return (
    label: isArabic ? 'قيد التنفيذ' : 'In Progress',
    fg: AppColors.primaryDark,
    bg: const Color(0xFFFFE8D6),
  );
}

class _EmptyPanel extends StatelessWidget {
  const _EmptyPanel({
    required this.title,
    required this.subtitle,
    this.actionLabel,
    this.onAction,
  });

  final String title;
  final String subtitle;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.route_rounded, color: AppColors.muted, size: 36),
            const SizedBox(height: 12),
            Text(title, style: AppText.title, textAlign: TextAlign.center),
            const SizedBox(height: 6),
            Text(
              subtitle,
              style: AppText.bodyMuted,
              textAlign: TextAlign.center,
            ),
            if (actionLabel != null && onAction != null) ...[
              const SizedBox(height: 12),
              TextButton(onPressed: onAction, child: Text(actionLabel!)),
            ],
          ],
        ),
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
