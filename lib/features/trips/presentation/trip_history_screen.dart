import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/l10n/locale_controller.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text.dart';
import '../../../shared/widgets/appear.dart';
import '../../../shared/widgets/async_states.dart';
import '../../../shared/widgets/page_header.dart';
import '../providers/trips_providers.dart';
import 'sample_history_trips.dart';
import 'widgets/trip_summary_card.dart';

class TripHistoryScreen extends ConsumerWidget {
  const TripHistoryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = ref.watch(stringsProvider);
    final trips = ref.watch(completedTripsProvider);
    final isArabic =
        Localizations.localeOf(context).languageCode == 'ar';

    return Scaffold(
      backgroundColor: AppColors.surface,
      body: Column(
        children: [
          PageHeader(
            title: strings.t('history.title'),
          ),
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
                onRetry: () => ref.invalidate(completedTripsProvider),
              ),
              data: (items) {
                final usingSamples = items.isEmpty;
                final displayItems =
                    usingSamples ? sampleHistoryTrips() : items;

                return RefreshIndicator(
                  color: AppColors.primary,
                  onRefresh: () => ref.refresh(completedTripsProvider.future),
                  child: ListView.separated(
                    padding: const EdgeInsets.all(AppSpacing.lg),
                    itemCount: displayItems.length + (usingSamples ? 1 : 0),
                    separatorBuilder: (_, _) => const SizedBox(height: 12),
                    itemBuilder: (context, index) {
                      if (usingSamples && index == 0) {
                        return _SampleBanner(
                          text: isArabic
                              ? 'معاينة بعينات — تُستبدل عند وصول سجل حقيقي'
                              : 'Sample preview — replaced when live history arrives',
                        );
                      }
                      final trip = displayItems[usingSamples ? index - 1 : index];
                      return Appear.stagger(
                        index: index,
                        child: TripSummaryCard(
                          trip: trip,
                          strings: strings,
                          onTap: () {
                            if (isSampleHistoryTrip(trip)) {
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
                          },
                        ),
                      );
                    },
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _SampleBanner extends StatelessWidget {
  const _SampleBanner({required this.text});

  final String text;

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
        text,
        style: AppText.caption.copyWith(
          color: AppColors.muted,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
