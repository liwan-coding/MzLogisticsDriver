import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/l10n/locale_controller.dart';
import '../../../core/theme/app_colors.dart';
import '../../../shared/models/trip.dart';
import '../../../shared/widgets/async_states.dart';
import '../providers/trips_providers.dart';
import 'sample_history_trips.dart';
import 'widgets/fleet_history_view.dart';

class TripHistoryScreen extends ConsumerWidget {
  const TripHistoryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = ref.watch(stringsProvider);
    final trips = ref.watch(completedTripsProvider);
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';

    void previewOnly() {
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
    }

    void openTrip(Trip trip) {
      if (isSampleHistoryTrip(trip)) {
        previewOnly();
        return;
      }
      context.push('/trips/${trip.id}');
    }

    return Scaffold(
      backgroundColor: AppColors.surface,
      body: trips.when(
        loading: () => LoadingState(message: strings.t('state.loading')),
        error: (error, _) => ErrorState(
          message: errorMessageFor(
            error,
            strings.t('state.offline'),
            strings.t('state.error'),
          ),
          retryLabel: strings.t('state.retry'),
          onRetry: () => ref.invalidate(completedTripsProvider),
        ),
        data: (items) {
          final usingSamples = items.isEmpty;
          final display = usingSamples ? sampleHistoryTrips() : items;
          return FleetHistoryView(
            trips: display,
            strings: strings,
            usingSamples: usingSamples,
            onRefresh: () => ref.refresh(completedTripsProvider.future),
            onOpenTrip: openTrip,
            onTrackTrip: openTrip,
            onReorderTrip: (trip) {
              if (isSampleHistoryTrip(trip)) {
                previewOnly();
                return;
              }
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    isArabic
                        ? 'سيتم دعم إعادة الطلب قريبًا'
                        : 'Reorder coming soon',
                  ),
                  behavior: SnackBarBehavior.floating,
                  backgroundColor: AppColors.ink,
                ),
              );
            },
          );
        },
      ),
    );
  }
}
