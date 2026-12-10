import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../core/l10n/date_format.dart';
import '../../../core/l10n/locale_controller.dart';
import '../../../core/maps/google_maps_links.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text.dart';
import '../../../shared/models/trip.dart';
import '../../../shared/widgets/appear.dart';
import '../../../shared/widgets/async_states.dart';
import '../../../shared/widgets/section_label.dart';
import '../../auth/providers/auth_controller.dart';
import '../../tracking/providers/background_tracking_controller.dart';
import '../providers/trips_providers.dart';
import 'sample_trips.dart';
import 'widgets/home_trip_widgets.dart';
import 'widgets/trip_summary_card.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  static const SystemUiOverlayStyle _overlay = SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.dark,
    statusBarBrightness: Brightness.light,
    systemNavigationBarColor: AppColors.white,
    systemNavigationBarIconBrightness: Brightness.dark,
  );

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = ref.watch(stringsProvider);
    final locale = ref.watch(localeControllerProvider).locale;

    // Keep automatic background location sharing aligned with the active trip.
    // Uses real API data only — sample preview trips never drive tracking.
    ref.listen<AsyncValue<List<Trip>>>(tripsListProvider, (_, next) {
      final items = next.valueOrNull;
      if (items == null) return;
      ref
          .read(backgroundTrackingProvider)
          .syncActiveTrip(splitHomeTrips(items).current);
    });

    final trips = ref.watch(tripsListProvider);
    final dashboard = ref.watch(dashboardProvider);
    final user = ref.watch(authControllerProvider).valueOrNull;
    final offline =
        trips.hasError &&
        errorMessageFor(trips.error!, strings.t('state.offline'), '') ==
            strings.t('state.offline');
    final firstName = (user?.name ?? '').trim().split(RegExp(r'\s+')).first;
    final isArabic = locale.languageCode == 'ar';

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: _overlay,
      child: Scaffold(
        backgroundColor: AppColors.white,
        body: Column(
          children: [
            if (offline) OfflineBanner(message: strings.t('state.offline')),
            Expanded(
              child: trips.when(
                loading: () =>
                    LoadingState(message: strings.t('state.loading')),
                error: (error, _) => ErrorState(
                  message: errorMessageFor(
                    error,
                    strings.t('state.offline'),
                    strings.t('state.error'),
                  ),
                  retryLabel: strings.t('state.retry'),
                  onRetry: () {
                    ref.invalidate(tripsListProvider);
                    ref.invalidate(dashboardProvider);
                  },
                ),
                data: (items) {
                  final usingSamples = items.isEmpty;
                  final displayItems = usingSamples ? sampleHomeTrips() : items;
                  final home = splitHomeTrips(
                    displayItems,
                    dashboardActive: usingSamples
                        ? displayItems
                            .where((trip) => trip.status.isActive)
                            .length
                        : dashboard.valueOrNull?.tripsActive,
                  );
                  final current = home.current;
                  final waiting = home.assigned;
                  final title = strings.t(
                    _greetingKey(),
                    {'name': firstName},
                  );
                  final dateLabel = latinDigits(
                    DateFormat.MMMEd(locale.languageCode)
                        .format(DateTime.now()),
                  );
                  final pickupText = current == null
                      ? strings.t('home.no_current')
                      : _placeName(
                          current.pickupCity,
                          current.pickupLabel,
                        );
                  final deliveryText = current == null
                      ? strings.t('home.no_current_hint')
                      : _placeName(
                          current.deliveryCity,
                          current.deliveryLabel,
                        );
                  final timeText = current == null
                      ? dateLabel
                      : (formatTripDate(
                            current.tripDateRaw,
                            locale.languageCode,
                          ) ??
                          dateLabel);

                  void openTrip(Trip trip) {
                    if (isSampleTrip(trip)) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            isArabic
                                ? 'رحلة تجريبية للمعاينة فقط'
                                : 'Sample trip for preview only',
                          ),
                          behavior: SnackBarBehavior.floating,
                          backgroundColor: AppColors.ink,
                        ),
                      );
                      return;
                    }
                    context.push('/trips/${trip.id}');
                  }

                  return Stack(
                    fit: StackFit.expand,
                    children: [
                      const _MapBleedBackground(),
                      const _MapCenterPin(),
                      RefreshIndicator(
                        color: AppColors.primary,
                        backgroundColor: AppColors.white,
                        onRefresh: () {
                          ref.invalidate(dashboardProvider);
                          return ref.refresh(tripsListProvider.future);
                        },
                        child: ListView(
                          physics: const AlwaysScrollableScrollPhysics(),
                          padding: EdgeInsets.only(
                            top: MediaQuery.paddingOf(context).top + 8,
                            bottom: 28,
                          ),
                          children: [
                            Appear(
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 16,
                                  vertical: 8,
                                ),
                                child: Material(
                                  color: AppColors.white,
                                  elevation: 2,
                                  shadowColor: const Color(0x1A000000),
                                  borderRadius: BorderRadius.circular(20),
                                  child: Padding(
                                    padding: const EdgeInsets.fromLTRB(
                                      16,
                                      14,
                                      16,
                                      14,
                                    ),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Row(
                                          children: [
                                            Expanded(
                                              child: Text(
                                                title,
                                                style: AppText.heading.copyWith(
                                                  fontSize: 20,
                                                  fontWeight: FontWeight.w900,
                                                  color: AppColors.ink,
                                                ),
                                              ),
                                            ),
                                            Container(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                horizontal: 10,
                                                vertical: 6,
                                              ),
                                              decoration: BoxDecoration(
                                                color: AppColors.primarySoft,
                                                borderRadius:
                                                    BorderRadius.circular(99),
                                              ),
                                              child: Row(
                                                mainAxisSize: MainAxisSize.min,
                                                children: [
                                                  Container(
                                                    width: 8,
                                                    height: 8,
                                                    decoration:
                                                        const BoxDecoration(
                                                      color: AppColors.primary,
                                                      shape: BoxShape.circle,
                                                    ),
                                                  ),
                                                  const SizedBox(width: 6),
                                                  Text(
                                                    home.activeCount > 0
                                                        ? strings.t(
                                                            'home.active_count',
                                                            {
                                                              'count':
                                                                  '${home.activeCount}',
                                                            },
                                                          )
                                                        : (isArabic
                                                            ? 'متاح'
                                                            : 'Available'),
                                                    style: AppText.caption
                                                        .copyWith(
                                                      color: AppColors
                                                          .primaryDark,
                                                      fontWeight:
                                                          FontWeight.w800,
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ],
                                        ),
                                        if (usingSamples) ...[
                                          const SizedBox(height: 10),
                                          Text(
                                            isArabic
                                                ? 'معاينة بعينات — لا بيانات من الخادم'
                                                : 'Preview samples — no server trips',
                                            style: AppText.caption.copyWith(
                                              color: AppColors.muted,
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                        ],
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: 10),
                            Appear(
                              child: Padding(
                                padding:
                                    const EdgeInsets.symmetric(horizontal: 16),
                                child: _RouteFloatingCard(
                                  pickupLabel: strings.t('trip.pickup'),
                                  deliveryLabel: strings.t('trip.delivery'),
                                  pickupValue: pickupText,
                                  deliveryValue: deliveryText,
                                  mutedDelivery: current == null,
                                  onTap: current == null
                                      ? null
                                      : () => openTrip(current),
                                  onLocate: current != null &&
                                          !isSampleTrip(current) &&
                                          current.pickupLat != null &&
                                          current.pickupLng != null
                                      ? () => GoogleMapsLinks.open(
                                            lat: current.pickupLat!,
                                            lng: current.pickupLng!,
                                          )
                                      : null,
                                ),
                              ),
                            ),
                            const SizedBox(height: 10),
                            Appear(
                              child: Padding(
                                padding:
                                    const EdgeInsets.symmetric(horizontal: 16),
                                child: _TimeFloatingCard(
                                  label: strings.t('trip.date'),
                                  value: timeText,
                                  onTap: current == null
                                      ? null
                                      : () => openTrip(current),
                                ),
                              ),
                            ),
                            if (current != null) ...[
                              const SizedBox(height: 14),
                              Appear(
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 16,
                                  ),
                                  child: HomeHeroTrip(
                                    trip: current,
                                    strings: strings,
                                    onTap: () => openTrip(current),
                                  ),
                                ),
                              ),
                            ],
                            if (waiting.isNotEmpty) ...[
                              const SizedBox(height: 22),
                              Padding(
                                padding:
                                    const EdgeInsets.symmetric(horizontal: 16),
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 8,
                                  ),
                                  decoration: BoxDecoration(
                                    color: AppColors.white.withValues(
                                      alpha: 0.92,
                                    ),
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(color: AppColors.line),
                                  ),
                                  child: SectionLabel(
                                    label: strings.t('home.assigned'),
                                  ),
                                ),
                              ),
                              for (var i = 0; i < waiting.length; i++)
                                Padding(
                                  padding: EdgeInsets.fromLTRB(
                                    16,
                                    i == 0 ? 8 : 0,
                                    16,
                                    12,
                                  ),
                                  child: Appear.stagger(
                                    index: i + 1,
                                    child: TripSummaryCard(
                                      trip: waiting[i],
                                      strings: strings,
                                      onTap: () => openTrip(waiting[i]),
                                    ),
                                  ),
                                ),
                            ],
                            if (current == null && waiting.isEmpty) ...[
                              const SizedBox(height: 18),
                              Appear(
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 16,
                                  ),
                                  child: HomeEmptyTrip(
                                    title: strings.t('home.no_current'),
                                    subtitle:
                                        strings.t('home.no_current_hint'),
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MapBleedBackground extends StatelessWidget {
  const _MapBleedBackground();

  @override
  Widget build(BuildContext context) {
    return Positioned.fill(
      child: Image.asset(
        'assets/home/map-bleed-bg.jpg',
        fit: BoxFit.cover,
        alignment: Alignment.center,
      ),
    );
  }
}

class _MapCenterPin extends StatelessWidget {
  const _MapCenterPin();

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Center(
        child: Padding(
          padding: const EdgeInsets.only(top: 72),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: AppColors.white,
                  shape: BoxShape.circle,
                  border: Border.all(color: AppColors.line, width: 2),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x22000000),
                      blurRadius: 12,
                      offset: Offset(0, 4),
                    ),
                  ],
                ),
                child: const Icon(
                  Icons.location_on_rounded,
                  size: 28,
                  color: AppColors.primaryDark,
                ),
              ),
              Container(
                width: 10,
                height: 10,
                margin: const EdgeInsets.only(top: 2),
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.35),
                  shape: BoxShape.circle,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RouteFloatingCard extends StatelessWidget {
  const _RouteFloatingCard({
    required this.pickupLabel,
    required this.deliveryLabel,
    required this.pickupValue,
    required this.deliveryValue,
    required this.mutedDelivery,
    this.onTap,
    this.onLocate,
  });

  final String pickupLabel;
  final String deliveryLabel;
  final String pickupValue;
  final String deliveryValue;
  final bool mutedDelivery;
  final VoidCallback? onTap;
  final VoidCallback? onLocate;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.white,
      elevation: 3,
      shadowColor: const Color(0x22000000),
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 12, 10, 12),
          child: Column(
            children: [
              Row(
                children: [
                  const _RoundGlyph(icon: Icons.location_on_rounded),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          pickupLabel,
                          style: AppText.caption.copyWith(
                            color: AppColors.muted,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          pickupValue,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: AppText.title.copyWith(fontSize: 15),
                        ),
                      ],
                    ),
                  ),
                  if (onLocate != null)
                    IconButton(
                      onPressed: onLocate,
                      tooltip: pickupLabel,
                      icon: const Icon(
                        Icons.my_location_rounded,
                        color: AppColors.muted,
                        size: 20,
                      ),
                    ),
                ],
              ),
              const Padding(
                padding: EdgeInsetsDirectional.only(start: 44),
                child: DashedDivider(),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  const _RoundGlyph(icon: Icons.near_me_rounded),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          deliveryLabel,
                          style: AppText.caption.copyWith(
                            color: AppColors.muted,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          deliveryValue,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: AppText.title.copyWith(
                            fontSize: 15,
                            color: mutedDelivery
                                ? AppColors.muted
                                : AppColors.ink,
                            fontWeight: mutedDelivery
                                ? FontWeight.w600
                                : FontWeight.w800,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TimeFloatingCard extends StatelessWidget {
  const _TimeFloatingCard({
    required this.label,
    required this.value,
    this.onTap,
  });

  final String label;
  final String value;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.white,
      elevation: 3,
      shadowColor: const Color(0x22000000),
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
          child: Row(
            children: [
              const Icon(
                Icons.schedule_rounded,
                color: AppColors.ink,
                size: 22,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  '$label · $value',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppText.body.copyWith(
                    color: AppColors.muted,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const Icon(
                Icons.keyboard_arrow_down_rounded,
                color: AppColors.muted,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RoundGlyph extends StatelessWidget {
  const _RoundGlyph({required this.icon});

  final IconData icon;

  @override
  Widget build(BuildContext context) {
    // Soft mint disc — Grab-like, never a dark panel.
    return Container(
      width: 32,
      height: 32,
      decoration: const BoxDecoration(
        color: AppColors.primarySoft,
        shape: BoxShape.circle,
      ),
      child: Icon(icon, color: AppColors.primaryDark, size: 16),
    );
  }
}

class DashedDivider extends StatelessWidget {
  const DashedDivider({super.key});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final count = (constraints.maxWidth / 8).floor().clamp(1, 80);
        return Row(
          children: List.generate(
            count,
            (i) => Expanded(
              child: Container(
                height: 1,
                margin: const EdgeInsets.symmetric(horizontal: 1),
                color: i.isEven ? AppColors.line : Colors.transparent,
              ),
            ),
          ),
        );
      },
    );
  }
}

String _greetingKey() {
  final hour = DateTime.now().hour;
  if (hour < 12) return 'home.greeting_morning';
  if (hour < 17) return 'home.greeting_afternoon';
  return 'home.greeting_evening';
}

String _placeName(String? city, String label) {
  final trimmed = city?.trim() ?? '';
  if (trimmed.isNotEmpty) return trimmed;
  if (label.trim().isEmpty) return '—';
  return label.split(',').last.trim();
}
