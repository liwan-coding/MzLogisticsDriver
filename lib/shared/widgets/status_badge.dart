import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text.dart';
import '../models/trip_status.dart';

class StatusBadge extends StatelessWidget {
  const StatusBadge({
    super.key,
    required this.status,
    required this.label,
    this.light = false,
  });

  final TripStatus status;
  final String label;
  final bool light;

  @override
  Widget build(BuildContext context) {
    final color = switch (status.displayStage) {
      TripStatus.delivered => AppColors.success,
      TripStatus.cancelled => AppColors.danger,
      TripStatus.inTransit => AppColors.primary,
      TripStatus.assigned => AppColors.info,
      _ => light ? AppColors.white : AppColors.primaryDark,
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: light
            ? Colors.white.withValues(alpha: 0.18)
            : color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(99),
        border: light ? null : Border.all(color: color.withValues(alpha: 0.2)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 6,
            height: 6,
            margin: const EdgeInsetsDirectional.only(end: 6),
            decoration: BoxDecoration(
              color: light ? AppColors.white : color,
              shape: BoxShape.circle,
            ),
          ),
          Text(
            label,
            style: AppText.caption.copyWith(
              color: light ? AppColors.white : color,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}
