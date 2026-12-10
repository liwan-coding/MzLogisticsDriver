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

enum HistoryStatusFilter { all, inProgress, completed, cancelled }

/// History list with order-style filters and ride-history cards.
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

  bool _isInProgress(Trip trip) {
    final stage = trip.status.displayStage;
    return stage != TripStatus.delivered && stage != TripStatus.cancelled;
  }

  List<Trip> get _filtered {
    return widget.trips.where((trip) {
      return switch (_status) {
        HistoryStatusFilter.all => true,
        HistoryStatusFilter.inProgress => _isInProgress(trip),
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

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: FleetHistoryView.overlay,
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
                child: _OrderHistoryHeader(isArabic: isArabic),
              ),
              if (widget.usingSamples)
                SliverPadding(
                  padding: EdgeInsets.fromLTRB(
                    desktop ? 28 : 16,
                    0,
                    desktop ? 28 : 16,
                    12,
                  ),
                  sliver: SliverToBoxAdapter(
                    child: _SampleNote(isArabic: isArabic),
                  ),
                ),
              SliverToBoxAdapter(
                child: _OrangeFilterChips(
                  selected: _status,
                  isArabic: isArabic,
                  onChanged: (v) => setState(() => _status = v),
                ),
              ),
              SliverPadding(
                padding: EdgeInsets.fromLTRB(
                  desktop ? 28 : 16,
                  16,
                  desktop ? 28 : 16,
                  desktop ? 40 : 28,
                ),
                sliver: SliverToBoxAdapter(
                  child: trips.isEmpty
                      ? _EmptyPanel(
                          icon: Icons.receipt_long_rounded,
                          title: widget.strings.t('history.empty'),
                          subtitle: isArabic
                              ? 'ستظهر رحلاتك هنا عند اكتمالها.'
                              : 'Your trips will appear here once completed.',
                        )
                      : filtered.isEmpty
                          ? _EmptyPanel(
                              icon: Icons.filter_alt_off_rounded,
                              title: isArabic
                                  ? 'لا طلبات في هذا التبويب'
                                  : 'No trips in this tab',
                              subtitle: isArabic
                                  ? 'جرّب تبويبًا آخر لعرض الرحلات.'
                                  : 'Try another filter to see trips.',
                              actionLabel: isArabic ? 'عرض الكل' : 'Show all',
                              onAction: () => setState(
                                () => _status = HistoryStatusFilter.all,
                              ),
                            )
                          : Column(
                              children: [
                                for (var i = 0; i < filtered.length; i++) ...[
                                  if (i > 0) const SizedBox(height: 12),
                                  _RideHistoryCard(
                                    trip: filtered[i],
                                    isArabic: isArabic,
                                    inProgress: _isInProgress(filtered[i]),
                                    onOpen: () =>
                                        widget.onOpenTrip(filtered[i]),
                                  ),
                                ],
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

class _OrderHistoryHeader extends StatelessWidget {
  const _OrderHistoryHeader({required this.isArabic});

  final bool isArabic;

  @override
  Widget build(BuildContext context) {
    final desktop = Breakpoints.isDesktop(context);
    return Padding(
      padding: EdgeInsets.fromLTRB(
        desktop ? 28 : 16,
        MediaQuery.paddingOf(context).top + 16,
        desktop ? 28 : 16,
        14,
      ),
      child: Text(
        isArabic ? 'سجل الطلبات' : 'Order History',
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
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(14),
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

class _OrangeFilterChips extends StatelessWidget {
  const _OrangeFilterChips({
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
      (HistoryStatusFilter.inProgress, isArabic ? 'قيد التنفيذ' : 'In Progress'),
      (HistoryStatusFilter.completed, isArabic ? 'مكتملة' : 'Completed'),
      (HistoryStatusFilter.cancelled, isArabic ? 'ملغاة' : 'Canceled'),
    ];

    return SizedBox(
      height: 44,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: EdgeInsets.symmetric(horizontal: desktop ? 28 : 16),
        itemCount: items.length,
        separatorBuilder: (_, _) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final item = items[index];
          final active = selected == item.$1;
          return PressableScale(
            onTap: () => onChanged(item.$1),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
              decoration: BoxDecoration(
                color: active ? AppColors.primary : AppColors.white,
                borderRadius: BorderRadius.circular(99),
                border: Border.all(
                  color: active ? AppColors.primary : AppColors.line,
                ),
              ),
              child: Text(
                item.$2,
                style: AppText.caption.copyWith(
                  color: active ? AppColors.white : AppColors.inkSoft,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _RideHistoryCard extends StatelessWidget {
  const _RideHistoryCard({
    required this.trip,
    required this.isArabic,
    required this.inProgress,
    required this.onOpen,
  });

  final Trip trip;
  final bool isArabic;
  final bool inProgress;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final pickup = _place(trip.pickupCity, trip.pickupLabel);
    final delivery = _place(trip.deliveryCity, trip.deliveryLabel);
    final dateTime = formatTripDate(
      trip.tripDateRaw,
      Localizations.localeOf(context).languageCode,
    );
    final title = isArabic ? 'رحلة إلى $delivery' : 'Trip to $delivery';
    final actionLabel = inProgress
        ? (isArabic ? 'متابعة التفاصيل' : 'Continue details')
        : (isArabic ? 'عرض التفاصيل' : 'View details');

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 14),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.line),
        boxShadow: [
          BoxShadow(
            color: AppColors.ink.withValues(alpha: 0.04),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          PressableScale(
            onTap: onOpen,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Text(
                        title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppText.title.copyWith(
                          fontSize: 16,
                          letterSpacing: -0.2,
                        ),
                      ),
                    ),
                    if (dateTime != null) ...[
                      const SizedBox(width: 12),
                      Text(
                        dateTime,
                        style: AppText.caption.copyWith(
                          color: AppColors.muted,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 12),
                const Divider(height: 1, thickness: 1, color: AppColors.line),
                const SizedBox(height: 12),
                TripRouteLabel(
                  origin: pickup,
                  destination: delivery,
                  style: AppText.body.copyWith(
                    color: AppColors.inkSoft,
                    fontWeight: FontWeight.w700,
                  ),
                  arrowColor: AppColors.inkSoft,
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          _ActionButton(
            label: actionLabel,
            onTap: onOpen,
          ),
        ],
      ),
    );
  }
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
              color: AppColors.primarySoft,
              borderRadius: BorderRadius.circular(18),
            ),
            child: Icon(icon, color: AppColors.primary),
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

String _place(String? city, String label) {
  final trimmed = city?.trim() ?? '';
  if (trimmed.isNotEmpty) return trimmed;
  if (label.trim().isEmpty) return '—';
  return label.split(',').last.trim();
}
