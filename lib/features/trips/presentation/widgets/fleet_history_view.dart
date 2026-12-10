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
                    separatorBuilder: (_, _) => const Divider(
                      height: 1,
                      thickness: 1,
                      color: AppColors.line,
                    ),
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
    final badge = _badgeFor(trip, isArabic);
    final inProgress = trip.status.displayStage != TripStatus.delivered &&
        trip.status.displayStage != TripStatus.cancelled;

    return PressableScale(
      onTap: onOpen,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 14),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _RouteThumb(
              inProgress: inProgress,
              cancelled: trip.status.displayStage == TripStatus.cancelled,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (date != null)
                    Text(
                      date,
                      style: AppText.caption.copyWith(
                        color: AppColors.muted,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  const SizedBox(height: 8),
                  _StopLine(
                    color: AppColors.success,
                    label: isArabic ? 'تحميل' : 'Pickup',
                    value: pickup,
                  ),
                  const SizedBox(height: 8),
                  _StopLine(
                    color: AppColors.primary,
                    label: isArabic ? 'تسليم' : 'Drop-off',
                    value: delivery,
                    emphasize: true,
                  ),
                  const SizedBox(height: 10),
                  TripRouteLabel(
                    origin: pickup,
                    destination: delivery,
                    style: AppText.caption.copyWith(
                      color: AppColors.inkSoft,
                      fontWeight: FontWeight.w700,
                    ),
                    arrowColor: AppColors.primary,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    badge,
                    style: AppText.caption.copyWith(
                      color: trip.status.displayStage == TripStatus.cancelled
                          ? AppColors.danger
                          : trip.status.displayStage == TripStatus.delivered
                              ? AppColors.success
                              : AppColors.primaryDark,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 4),
            const Padding(
              padding: EdgeInsets.only(top: 8),
              child: Icon(
                Icons.chevron_right_rounded,
                color: AppColors.muted,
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
        ? AppColors.dangerSoft
        : inProgress
            ? AppColors.primarySoft
            : const Color(0xFFE8F5F1);
    final fg = cancelled
        ? AppColors.danger
        : inProgress
            ? AppColors.primary
            : AppColors.success;

    return Container(
      width: 56,
      height: 56,
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.line),
      ),
      child: Icon(
        cancelled
            ? Icons.cancel_outlined
            : Icons.route_rounded,
        color: fg,
        size: 26,
      ),
    );
  }
}

class _StopLine extends StatelessWidget {
  const _StopLine({
    required this.color,
    required this.label,
    required this.value,
    this.emphasize = false,
  });

  final Color color;
  final String label;
  final String value;
  final bool emphasize;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 5),
          child: Container(
            width: 10,
            height: 10,
            decoration: BoxDecoration(
              color: color,
              shape: BoxShape.circle,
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
                  fontWeight: FontWeight.w800,
                  fontSize: 11,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                value,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: emphasize
                    ? AppText.title.copyWith(fontSize: 16)
                    : AppText.body.copyWith(fontWeight: FontWeight.w600),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

String _badgeFor(Trip trip, bool isArabic) {
  final stage = trip.status.displayStage;
  if (stage == TripStatus.cancelled) {
    return isArabic ? 'ملغاة' : 'Canceled';
  }
  if (stage == TripStatus.delivered) {
    return isArabic ? 'مكتملة' : 'Completed';
  }
  return isArabic ? 'قيد التنفيذ' : 'In Progress';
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
