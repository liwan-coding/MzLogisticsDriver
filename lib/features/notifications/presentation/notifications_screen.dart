import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/l10n/locale_controller.dart';
import '../../../core/theme/app_colors.dart';
import '../../../shared/models/app_notification.dart';
import '../../../shared/widgets/async_states.dart';
import '../data/notifications_repository.dart';
import '../providers/notifications_providers.dart';
import 'sample_notifications.dart';
import 'widgets/fleet_notifications_view.dart';

class NotificationsScreen extends ConsumerWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = ref.watch(stringsProvider);
    final items = ref.watch(notificationsListProvider);
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';

    return Scaffold(
      backgroundColor: AppColors.surface,
      body: items.when(
        loading: () => LoadingState(message: strings.t('state.loading')),
        error: (error, _) => ErrorState(
          message: errorMessageFor(
            error,
            strings.t('state.offline'),
            strings.t('state.error'),
          ),
          retryLabel: strings.t('state.retry'),
          onRetry: () => ref.invalidate(notificationsListProvider),
        ),
        data: (notifications) {
          final usingSamples = notifications.isEmpty;
          final display =
              usingSamples ? sampleNotifications() : notifications;
          return FleetNotificationsView(
            items: display,
            strings: strings,
            usingSamples: usingSamples,
            onRefresh: () => ref.refresh(notificationsListProvider.future),
            onMarkAllRead: () async {
              await ref.read(notificationsRepositoryProvider).markAllRead();
              ref.invalidate(notificationsListProvider);
            },
            onOpen: (item) => _open(
              context,
              ref,
              item,
              isArabic: isArabic,
            ),
          );
        },
      ),
    );
  }
}

Future<void> _open(
  BuildContext context,
  WidgetRef ref,
  AppNotification item, {
  required bool isArabic,
}) async {
  if (isSampleNotification(item)) {
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            isArabic
                ? 'تنبيه تجريبي للمعاينة فقط'
                : 'Sample notification for preview only',
          ),
          behavior: SnackBarBehavior.floating,
          backgroundColor: AppColors.ink,
        ),
      );
    }
    return;
  }

  final id = item.targetId;
  final path = item.targetType == 'trip' && id != null ? '/trips/$id' : null;
  if (item.isUnread) {
    await ref.read(notificationsRepositoryProvider).markRead(item.id);
    ref.invalidate(notificationsListProvider);
  }
  if (path != null && context.mounted) {
    context.push(path);
  }
}
