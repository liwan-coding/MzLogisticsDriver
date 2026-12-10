import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/l10n/locale_controller.dart';
import '../../../core/theme/app_colors.dart';
import '../../../shared/models/app_notification.dart';
import '../../../shared/widgets/async_states.dart';
import '../data/notifications_repository.dart';
import '../providers/notifications_providers.dart';
import 'widgets/fleet_notifications_view.dart';

class NotificationsScreen extends ConsumerWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = ref.watch(stringsProvider);
    final items = ref.watch(notificationsListProvider);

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
          return FleetNotificationsView(
            items: notifications,
            strings: strings,
            onRefresh: () => ref.refresh(notificationsListProvider.future),
            onMarkAllRead: () async {
              await ref.read(notificationsRepositoryProvider).markAllRead();
              ref.invalidate(notificationsListProvider);
            },
            onOpen: (item) => _open(context, ref, item),
          );
        },
      ),
    );
  }
}

Future<void> _open(
  BuildContext context,
  WidgetRef ref,
  AppNotification item,
) async {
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
