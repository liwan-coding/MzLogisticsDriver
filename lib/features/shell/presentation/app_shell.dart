import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/l10n/locale_controller.dart';
import '../../../core/theme/app_colors.dart';
import '../../../features/notifications/providers/notifications_providers.dart';
import '../../../shared/widgets/large_screen_frame.dart';

class AppShell extends ConsumerWidget {
  const AppShell({super.key, required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = ref.watch(stringsProvider);
    final unread = ref.watch(notificationsListProvider).maybeWhen(
          data: (items) => items.where((item) => item.isUnread).length,
          orElse: () => 0,
        );
    final index = navigationShell.currentIndex;

    return LargeScreenFrame(
      child: Scaffold(
        backgroundColor: AppColors.white,
        body: navigationShell,
        bottomNavigationBar: Material(
          color: AppColors.white,
          elevation: 0,
          child: DecoratedBox(
            decoration: const BoxDecoration(
              color: AppColors.white,
              border: Border(top: BorderSide(color: AppColors.line)),
            ),
            child: SafeArea(
              top: false,
              child: SizedBox(
                height: 58,
                child: Row(
                  children: [
                    _UnderlineNavItem(
                      selected: index == 0,
                      icon: Icons.local_shipping_outlined,
                      selectedIcon: Icons.local_shipping_rounded,
                      label: strings.t('nav.trips'),
                      onTap: () => _go(0),
                    ),
                    _UnderlineNavItem(
                      selected: index == 1,
                      icon: Icons.history_rounded,
                      selectedIcon: Icons.history_rounded,
                      label: strings.t('nav.history'),
                      onTap: () => _go(1),
                    ),
                    _UnderlineNavItem(
                      selected: index == 2,
                      icon: Icons.notifications_none_rounded,
                      selectedIcon: Icons.notifications_rounded,
                      label: strings.t('nav.notifications'),
                      badge: unread > 0,
                      onTap: () => _go(2),
                    ),
                    _UnderlineNavItem(
                      selected: index == 3,
                      icon: Icons.person_outline_rounded,
                      selectedIcon: Icons.person_rounded,
                      label: strings.t('nav.profile'),
                      onTap: () => _go(3),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _go(int index) {
    HapticFeedback.selectionClick();
    navigationShell.goBranch(index);
  }
}

class _UnderlineNavItem extends StatelessWidget {
  const _UnderlineNavItem({
    required this.selected,
    required this.icon,
    required this.selectedIcon,
    required this.label,
    required this.onTap,
    this.badge = false,
  });

  final bool selected;
  final IconData icon;
  final IconData selectedIcon;
  final String label;
  final VoidCallback onTap;
  final bool badge;

  @override
  Widget build(BuildContext context) {
    final color = selected ? AppColors.ink : AppColors.muted;
    return Expanded(
      child: InkWell(
        onTap: onTap,
        child: Column(
          children: [
            const SizedBox(height: 8),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Stack(
                    clipBehavior: Clip.none,
                    children: [
                      Icon(
                        selected ? selectedIcon : icon,
                        size: 22,
                        color: color,
                      ),
                      if (badge)
                        Positioned(
                          right: -2,
                          top: -1,
                          child: Container(
                            width: 7,
                            height: 7,
                            decoration: const BoxDecoration(
                              color: AppColors.danger,
                              shape: BoxShape.circle,
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 3),
                  Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 11,
                      height: 1.1,
                      fontWeight: selected ? FontWeight.w800 : FontWeight.w500,
                      color: color,
                    ),
                  ),
                ],
              ),
            ),
            AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              height: 3,
              margin: const EdgeInsets.symmetric(horizontal: 22),
              decoration: BoxDecoration(
                color: selected ? AppColors.ink : Colors.transparent,
                borderRadius: BorderRadius.circular(99),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
