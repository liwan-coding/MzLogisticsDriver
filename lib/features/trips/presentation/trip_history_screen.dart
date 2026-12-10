import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/l10n/locale_controller.dart';
import '../../../core/theme/app_colors.dart';
import '../../../shared/widgets/async_states.dart';
import '../providers/trips_providers.dart';
import 'widgets/fleet_history_view.dart';

class TripHistoryScreen extends ConsumerWidget {
  const TripHistoryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = ref.watch(stringsProvider);
    final trips = ref.watch(completedTripsProvider);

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
          return FleetHistoryView(
            trips: items,
            strings: strings,
            onRefresh: () => ref.refresh(completedTripsProvider.future),
            onOpenTrip: (trip) => context.push('/trips/${trip.id}'),
          );
        },
      ),
    );
  }
}
