import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../core/l10n/app_strings.dart';
import '../../../../core/l10n/date_format.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text.dart';
import '../../../../shared/models/trip.dart';
import '../../../../shared/models/trip_status.dart';
import '../../../../shared/widgets/pressable_scale.dart';

/// Full-page trips redesign for الرحلات only (dispatch-board look).
class FleetTripsView extends StatelessWidget {
  const FleetTripsView({
    super.key,
    required this.greeting,
    required this.dateLabel,
    required this.strings,
    required this.current,
    required this.assigned,
    required this.activeCount,
    required this.usingSamples,
    required this.onOpenTrip,
    required this.onRefresh,
  });

  final String greeting;
  final String dateLabel;
  final AppStrings strings;
  final Trip? current;
  final List<Trip> assigned;
  final int activeCount;
  final bool usingSamples;
  final ValueChanged<Trip> onOpenTrip;
  final Future<void> Function() onRefresh;

  static const Color _canvas = Color(0xFFEEF1F4);
  static const Color _ink = Color(0xFF1C2430);
  static const Color _muted = Color(0xFF6B7785);
  static const Color _line = Color(0xFFDCE2E8);

  static const SystemUiOverlayStyle overlay = SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.dark,
    statusBarBrightness: Brightness.light,
    systemNavigationBarColor: AppColors.white,
    systemNavigationBarIconBrightness: Brightness.dark,
  );

  @override
  Widget build(BuildContext context) {
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';
    final inTransitCount = [
      ?current,
      ...assigned,
    ].where((t) => t.status.displayStage == TripStatus.inTransit).length;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: overlay,
      child: ColoredBox(
        color: _canvas,
        child: Column(
          children: [
            _PageHeader(
              greeting: greeting,
              dateLabel: dateLabel,
              tripsLabel: isArabic ? 'الرحلات' : 'Trips',
              boardHint: isArabic ? 'جدول التشغيل اليوم' : 'Today’s dispatch board',
              activeCount: activeCount,
              inTransitCount: inTransitCount,
              queueCount: assigned.length,
              activeLabel: isArabic ? 'نشطة' : 'Active',
              transitLabel: isArabic ? 'في الطريق' : 'En route',
              queueLabel: isArabic ? 'طابور' : 'Queue',
            ),
            Expanded(
              child: RefreshIndicator(
                color: AppColors.primary,
                backgroundColor: AppColors.white,
                onRefresh: onRefresh,
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
                  physics: const AlwaysScrollableScrollPhysics(),
                  children: [
                    if (usingSamples) ...[
                      _SampleBanner(isArabic: isArabic),
                      const SizedBox(height: 14),
                    ],
                    if (current != null) ...[
                      _BlockLabel(
                        title: isArabic ? 'الرحلة الجارية' : 'In progress',
                        trailing: strings.t('home.live'),
                        trailingAccent: true,
                      ),
                      const SizedBox(height: 10),
                      _DispatchActiveCard(
                        trip: current!,
                        strings: strings,
                        onTap: () => onOpenTrip(current!),
                      ),
                      const SizedBox(height: 22),
                    ],
                    _BlockLabel(
                      title: strings.t('home.assigned'),
                      trailing: assigned.isEmpty
                          ? (isArabic ? 'فارغ' : 'Empty')
                          : '${assigned.length}',
                    ),
                    const SizedBox(height: 10),
                    if (assigned.isEmpty && current == null)
                      _EmptyBoard(
                        title: strings.t('home.no_current'),
                        subtitle: strings.t('home.no_current_hint'),
                      )
                    else if (assigned.isEmpty)
                      _EmptyBoard(
                        title: isArabic
                            ? 'لا رحلات إضافية في الطابور'
                            : 'No more trips in the queue',
                        subtitle: isArabic
                            ? 'ستظهر التعيينات الجديدة هنا.'
                            : 'New assignments will show up here.',
                      )
                    else
                      Container(
                        decoration: BoxDecoration(
                          color: AppColors.white,
                          borderRadius: BorderRadius.circular(20),
                          boxShadow: const [
                            BoxShadow(
                              color: Color(0x10000000),
                              blurRadius: 16,
                              offset: Offset(0, 6),
                            ),
                          ],
                        ),
                        clipBehavior: Clip.antiAlias,
                        child: Column(
                          children: [
                            for (var i = 0; i < assigned.length; i++) ...[
                              _QueueRow(
                                trip: assigned[i],
                                strings: strings,
                                onTap: () => onOpenTrip(assigned[i]),
                              ),
                              if (i != assigned.length - 1)
                                const Divider(height: 1, color: _line),
                            ],
                          ],
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PageHeader extends StatelessWidget {
  const _PageHeader({
    required this.greeting,
    required this.dateLabel,
    required this.tripsLabel,
    required this.boardHint,
    required this.activeCount,
    required this.inTransitCount,
    required this.queueCount,
    required this.activeLabel,
    required this.transitLabel,
    required this.queueLabel,
  });

  final String greeting;
  final String dateLabel;
  final String tripsLabel;
  final String boardHint;
  final int activeCount;
  final int inTransitCount;
  final int queueCount;
  final String activeLabel;
  final String transitLabel;
  final String queueLabel;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.fromLTRB(
        20,
        MediaQuery.paddingOf(context).top + 10,
        20,
        16,
      ),
      decoration: const BoxDecoration(
        color: AppColors.white,
        border: Border(bottom: BorderSide(color: FleetTripsView._line)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      tripsLabel,
                      style: AppText.display.copyWith(
                        color: FleetTripsView._ink,
                        fontSize: 28,
                        letterSpacing: -0.6,
                        height: 1.1,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      boardHint,
                      style: AppText.caption.copyWith(
                        color: FleetTripsView._muted,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    dateLabel,
                    style: AppText.caption.copyWith(
                      color: FleetTripsView._muted,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    greeting,
                    style: AppText.label.copyWith(
                      color: FleetTripsView._ink,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: _MetricChip(
                  value: '$activeCount',
                  label: activeLabel,
                  tone: AppColors.primary,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _MetricChip(
                  value: '$inTransitCount',
                  label: transitLabel,
                  tone: const Color(0xFF3A7CA5),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _MetricChip(
                  value: '$queueCount',
                  label: queueLabel,
                  tone: const Color(0xFF4A7C59),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _MetricChip extends StatelessWidget {
  const _MetricChip({
    required this.value,
    required this.label,
    required this.tone,
  });

  final String value;
  final String label;
  final Color tone;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: FleetTripsView._line),
        boxShadow: [
          BoxShadow(
            color: tone.withValues(alpha: 0.08),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            value,
            style: AppText.heading.copyWith(
              color: tone,
              fontSize: 22,
              height: 1,
              letterSpacing: -0.4,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppText.caption.copyWith(
              color: FleetTripsView._muted,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class _SampleBanner extends StatelessWidget {
  const _SampleBanner({required this.isArabic});

  final bool isArabic;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.primaryMuted),
      ),
      child: Row(
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: AppColors.primarySoft,
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(
              Icons.visibility_outlined,
              size: 18,
              color: AppColors.primaryDark,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              isArabic
                  ? 'معاينة ببيانات تجريبية — تُستبدل تلقائياً عند وصول الرحلات الحقيقية'
                  : 'Sample preview — replaced automatically when live trips arrive',
              style: AppText.caption.copyWith(
                color: FleetTripsView._ink,
                fontWeight: FontWeight.w600,
                height: 1.35,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _BlockLabel extends StatelessWidget {
  const _BlockLabel({
    required this.title,
    required this.trailing,
    this.trailingAccent = false,
  });

  final String title;
  final String trailing;
  final bool trailingAccent;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Text(
          title,
          style: AppText.title.copyWith(
            color: FleetTripsView._ink,
            fontSize: 15,
          ),
        ),
        const Spacer(),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
          decoration: BoxDecoration(
            color: trailingAccent
                ? AppColors.primarySoft
                : const Color(0xFFE7EBEF),
            borderRadius: BorderRadius.circular(99),
          ),
          child: Text(
            trailing,
            style: AppText.caption.copyWith(
              color: trailingAccent
                  ? AppColors.primaryDark
                  : FleetTripsView._muted,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
      ],
    );
  }
}

class _DispatchActiveCard extends StatelessWidget {
  const _DispatchActiveCard({
    required this.trip,
    required this.strings,
    required this.onTap,
  });

  final Trip trip;
  final AppStrings strings;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final date = formatTripDate(
      trip.tripDateRaw,
      Localizations.localeOf(context).languageCode,
    );
    final pickup = _place(trip.pickupCity, trip.pickupLabel);
    final delivery = _place(trip.deliveryCity, trip.deliveryLabel);
    final progress =
        ((trip.status.progressIndex + 1) / TripStatus.visibleFlow.length)
            .clamp(0.18, 1.0);

    return PressableScale(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(24),
          boxShadow: const [
            BoxShadow(
              color: Color(0x16000000),
              blurRadius: 24,
              offset: Offset(0, 10),
            ),
          ],
        ),
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 18, 18, 0),
              child: Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: const BoxDecoration(
                      color: AppColors.primarySoft,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.local_shipping_rounded,
                      color: AppColors.primary,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          trip.reference,
                          style: AppText.title.copyWith(
                            color: FleetTripsView._ink,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          [
                            if (date != null) date,
                            if (trip.truck?.plateNumber != null)
                              trip.truck!.plateNumber!,
                          ].join(' · '),
                          style: AppText.caption.copyWith(
                            color: FleetTripsView._muted,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                  _SoftStatus(
                    label: strings.t(trip.status.labelKey),
                    tone: AppColors.primary,
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 16, 18, 14),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.fromLTRB(14, 14, 14, 14),
                decoration: BoxDecoration(
                  color: const Color(0xFFF7F8FA),
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Column(
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: _CityEnd(
                            eyebrow: strings.t('trip.pickup'),
                            city: pickup,
                            alignEnd: false,
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 8),
                          child: Column(
                            children: [
                              const Icon(
                                Icons.arrow_forward_rounded,
                                size: 18,
                                color: AppColors.primary,
                              ),
                              const SizedBox(height: 6),
                              Text(
                                '${(progress * 100).round()}%',
                                style: AppText.caption.copyWith(
                                  color: AppColors.primaryDark,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Expanded(
                          child: _CityEnd(
                            eyebrow: strings.t('trip.delivery'),
                            city: delivery,
                            alignEnd: true,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(99),
                      child: LinearProgressIndicator(
                        value: progress,
                        minHeight: 8,
                        backgroundColor: const Color(0xFFE3E7EC),
                        color: AppColors.primary,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 0, 18, 18),
              child: SizedBox(
                width: double.infinity,
                height: 52,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: AppColors.primary,
                    // Stadium ends = half of button height.
                    borderRadius: BorderRadius.circular(52 / 2),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.primary.withValues(alpha: 0.28),
                        blurRadius: 14,
                        offset: const Offset(0, 6),
                      ),
                    ],
                  ),
                  child: Center(
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          strings.t('home.open_trip'),
                          style: AppText.button.copyWith(color: AppColors.white),
                        ),
                        const SizedBox(width: 8),
                        const Icon(
                          Icons.arrow_forward_rounded,
                          color: AppColors.white,
                          size: 18,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CityEnd extends StatelessWidget {
  const _CityEnd({
    required this.eyebrow,
    required this.city,
    required this.alignEnd,
  });

  final String eyebrow;
  final String city;
  final bool alignEnd;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment:
          alignEnd ? CrossAxisAlignment.end : CrossAxisAlignment.start,
      children: [
        Text(
          eyebrow.toUpperCase(),
          style: AppText.caption.copyWith(
            fontSize: 10,
            letterSpacing: 0.7,
            color: FleetTripsView._muted,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          city,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          textAlign: alignEnd ? TextAlign.end : TextAlign.start,
          style: AppText.heading.copyWith(
            fontSize: 18,
            color: FleetTripsView._ink,
            height: 1.15,
          ),
        ),
      ],
    );
  }
}

class _QueueRow extends StatelessWidget {
  const _QueueRow({
    required this.trip,
    required this.strings,
    required this.onTap,
  });

  final Trip trip;
  final AppStrings strings;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final date = formatTripDate(
      trip.tripDateRaw,
      Localizations.localeOf(context).languageCode,
    );
    final pickup = _place(trip.pickupCity, trip.pickupLabel);
    final delivery = _place(trip.deliveryCity, trip.deliveryLabel);
    final tone = switch (trip.status.displayStage) {
      TripStatus.inTransit => AppColors.primary,
      TripStatus.loaded => const Color(0xFF3A7CA5),
      TripStatus.delivered => AppColors.success,
      _ => const Color(0xFF7A8694),
    };

    return PressableScale(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 14, 12, 14),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: tone.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(Icons.route_rounded, color: tone, size: 20),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          trip.reference,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppText.title.copyWith(
                            fontSize: 14,
                            color: FleetTripsView._ink,
                          ),
                        ),
                      ),
                      _SoftStatus(
                        label: strings.t(trip.status.labelKey),
                        tone: tone,
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text.rich(
                    TextSpan(
                      style: AppText.body.copyWith(
                        fontWeight: FontWeight.w700,
                        color: FleetTripsView._ink,
                        height: 1.25,
                      ),
                      children: [
                        TextSpan(text: pickup),
                        TextSpan(
                          text: '  →  ',
                          style: AppText.body.copyWith(
                            color: AppColors.primary,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        TextSpan(text: delivery),
                      ],
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 6),
                  Text(
                    [
                      if (date != null) date,
                      if (trip.truck?.plateNumber != null)
                        trip.truck!.plateNumber!,
                    ].join(' · '),
                    style: AppText.caption.copyWith(
                      color: FleetTripsView._muted,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 4),
            const Padding(
              padding: EdgeInsets.only(top: 10),
              child: Icon(
                Icons.chevron_right_rounded,
                color: Color(0xFF9AA3AF),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SoftStatus extends StatelessWidget {
  const _SoftStatus({required this.label, required this.tone});

  final String label;
  final Color tone;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: tone.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        label,
        style: AppText.caption.copyWith(
          color: tone,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }
}

class _EmptyBoard extends StatelessWidget {
  const _EmptyBoard({required this.title, required this.subtitle});

  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(18, 28, 18, 28),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: FleetTripsView._line),
      ),
      child: Column(
        children: [
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              color: const Color(0xFFF0F3F6),
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Icon(Icons.inbox_outlined, color: Color(0xFF7A8694)),
          ),
          const SizedBox(height: 12),
          Text(
            title,
            textAlign: TextAlign.center,
            style: AppText.title.copyWith(color: FleetTripsView._ink),
          ),
          const SizedBox(height: 6),
          Text(
            subtitle,
            textAlign: TextAlign.center,
            style: AppText.bodyMuted.copyWith(color: FleetTripsView._muted),
          ),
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
