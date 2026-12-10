import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../core/l10n/date_format.dart';
import '../../../core/l10n/locale_controller.dart';
import '../../../core/theme/app_colors.dart';
import '../../../shared/models/trip.dart';
import '../../../shared/widgets/async_states.dart';
import '../../auth/providers/auth_controller.dart';
import '../../notifications/providers/notifications_providers.dart';
import '../../tracking/providers/background_tracking_controller.dart';
import '../providers/trips_providers.dart';
import 'sample_trips.dart';
import 'widgets/fleet_trips_view.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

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
    final unread = ref.watch(notificationsListProvider).maybeWhen(
          data: (items) => items.where((item) => item.isUnread).length,
          orElse: () => 0,
        );
    final offline =
        trips.hasError &&
        errorMessageFor(trips.error!, strings.t('state.offline'), '') ==
            strings.t('state.offline');
    final firstName = (user?.name ?? '').trim().split(RegExp(r'\s+')).first;
    final initial = firstName.isNotEmpty
        ? firstName.substring(0, 1).toUpperCase()
        : 'D';
    final isArabic = locale.languageCode == 'ar';

    return Scaffold(
      backgroundColor: AppColors.surface,
      body: Column(
        children: [
          if (offline) OfflineBanner(message: strings.t('state.offline')),
          Expanded(
            child: trips.when(
              loading: () => LoadingState(message: strings.t('state.loading')),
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
                      ? displayItems.where((trip) => trip.status.isActive).length
                      : dashboard.valueOrNull?.tripsActive,
                );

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

                return FleetTripsView(
                  greeting: strings.t(_greetingKey(), {'name': firstName}),
                  dateLabel: latinDigits(
                    DateFormat.MMMEd(locale.languageCode).format(DateTime.now()),
                  ),
                  strings: strings,
                  current: home.current,
                  assigned: home.assigned,
                  activeCount: home.activeCount,
                  usingSamples: usingSamples,
                  onOpenTrip: openTrip,
                  userInitial: initial,
                  notificationCount: unread,
                  onNotifications: () => context.go('/notifications'),
                  onRefresh: () {
                    ref.invalidate(dashboardProvider);
                    return ref.refresh(tripsListProvider.future);
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

String _greetingKey() {
  final hour = DateTime.now().hour;
  if (hour < 12) return 'home.greeting_morning';
  if (hour < 17) return 'home.greeting_afternoon';
  return 'home.greeting_evening';
}
