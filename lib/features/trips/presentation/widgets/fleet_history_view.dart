import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../core/l10n/app_strings.dart';
import '../../../../core/l10n/date_format.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text.dart';
import '../../../../core/utils/breakpoints.dart';
import '../../../../shared/models/trip.dart';
import '../../../../shared/models/trip_status.dart';
import '../../../../shared/widgets/pressable_scale.dart';

enum HistoryStatusFilter { all, inProgress, completed, cancelled }

/// Order-history style layout for السجل.
class FleetHistoryView extends StatefulWidget {
  const FleetHistoryView({
    super.key,
    required this.trips,
    required this.strings,
    required this.onOpenTrip,
    required this.onRefresh,
    this.usingSamples = false,
  });

  final List<Trip> trips;
  final AppStrings strings;
  final ValueChanged<Trip> onOpenTrip;
  final Future<void> Function() onRefresh;
  final bool usingSamples;

  static const SystemUiOverlayStyle overlay = SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.dark,
    statusBarBrightness: Brightness.light,
    systemNavigationBarColor: AppColors.white,
    systemNavigationBarIconBrightness: Brightness.dark,
  );

  @override
  State<FleetHistoryView> createState() => _FleetHistoryViewState();
}

class _FleetHistoryViewState extends State<FleetHistoryView> {
  HistoryStatusFilter _status = HistoryStatusFilter.all;

  bool _isInProgress(Trip trip) {
    final stage = trip.status.displayStage;
    return stage != TripStatus.delivered && stage != TripStatus.cancelled;
  }

  List<Trip> get _filtered {
    return widget.trips.where((trip) {
      return switch (_status) {
        HistoryStatusFilter.all => true,
        HistoryStatusFilter.inProgress => _isInProgress(trip),
        HistoryStatusFilter.completed =>
          trip.status.displayStage == TripStatus.delivered,
        HistoryStatusFilter.cancelled =>
          trip.status.displayStage == TripStatus.cancelled,
      };
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';
    final desktop = Breakpoints.isDesktop(context);
    final trips = widget.trips;
    final filtered = _filtered;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: FleetHistoryView.overlay,
      child: ColoredBox(
        color: AppColors.surface,
        child: RefreshIndicator(
          color: AppColors.primary,
          backgroundColor: AppColors.white,
          onRefresh: widget.onRefresh,
          child: CustomScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            slivers: [
              SliverToBoxAdapter(
                child: _OrderHistoryHeader(isArabic: isArabic),
              ),
              if (widget.usingSamples)
                SliverPadding(
                  padding: EdgeInsets.fromLTRB(
                    desktop ? 28 : 16,
                    0,
                    desktop ? 28 : 16,
                    12,
                  ),
                  sliver: SliverToBoxAdapter(
                    child: _SampleNote(isArabic: isArabic),
                  ),
                ),
              SliverToBoxAdapter(
                child: _OrangeFilterChips(
                  selected: _status,
                  isArabic: isArabic,
                  onChanged: (v) => setState(() => _status = v),
                ),
              ),
              SliverPadding(
                padding: EdgeInsets.fromLTRB(
                  desktop ? 28 : 16,
                  16,
                  desktop ? 28 : 16,
                  desktop ? 40 : 28,
                ),
                sliver: SliverToBoxAdapter(
                  child: trips.isEmpty
                      ? _EmptyPanel(
                          icon: Icons.receipt_long_rounded,
                          title: widget.strings.t('history.empty'),
                          subtitle: isArabic
                              ? 'ستظهر رحلاتك هنا عند اكتمالها.'
                              : 'Your trips will appear here once completed.',
                        )
                      : filtered.isEmpty
                          ? _EmptyPanel(
                              icon: Icons.filter_alt_off_rounded,
                              title: isArabic
                                  ? 'لا طلبات في هذا التبويب'
                                  : 'No trips in this tab',
                              subtitle: isArabic
                                  ? 'جرّب تبويبًا آخر لعرض الرحلات.'
                                  : 'Try another filter to see trips.',
                              actionLabel: isArabic ? 'عرض الكل' : 'Show all',
                              onAction: () => setState(
                                () => _status = HistoryStatusFilter.all,
                              ),
                            )
                          : Column(
                              children: [
                                for (var i = 0; i < filtered.length; i++) ...[
                                  if (i > 0) const SizedBox(height: 14),
                                  _OrderHistoryCard(
                                    trip: filtered[i],
                                    strings: widget.strings,
                                    isArabic: isArabic,
                                    inProgress: _isInProgress(filtered[i]),
                                    onOpenDetails: () =>
                                        widget.onOpenTrip(filtered[i]),
                                  ),
                                ],
                              ],
                            ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _OrderHistoryHeader extends StatelessWidget {
  const _OrderHistoryHeader({required this.isArabic});

  final bool isArabic;

  @override
  Widget build(BuildContext context) {
    final desktop = Breakpoints.isDesktop(context);
    return Padding(
      padding: EdgeInsets.fromLTRB(
        desktop ? 28 : 16,
        MediaQuery.paddingOf(context).top + 16,
        desktop ? 28 : 16,
        14,
      ),
      child: Text(
        isArabic ? 'سجل الطلبات' : 'Order History',
        style: AppText.heading.copyWith(
          fontSize: desktop ? 28 : 24,
          letterSpacing: -0.5,
        ),
      ),
    );
  }
}

class _SampleNote extends StatelessWidget {
  const _SampleNote({required this.isArabic});

  final bool isArabic;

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
        isArabic
            ? 'معاينة بعينات — تُستبدل عند وصول سجل حقيقي'
            : 'Sample preview — replaced when live history arrives',
        style: AppText.caption.copyWith(
          color: AppColors.muted,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

class _OrangeFilterChips extends StatelessWidget {
  const _OrangeFilterChips({
    required this.selected,
    required this.isArabic,
    required this.onChanged,
  });

  final HistoryStatusFilter selected;
  final bool isArabic;
  final ValueChanged<HistoryStatusFilter> onChanged;

  @override
  Widget build(BuildContext context) {
    final desktop = Breakpoints.isDesktop(context);
    final items = [
      (HistoryStatusFilter.all, isArabic ? 'الكل' : 'All'),
      (HistoryStatusFilter.inProgress, isArabic ? 'قيد التنفيذ' : 'In Progress'),
      (HistoryStatusFilter.completed, isArabic ? 'مكتملة' : 'Completed'),
      (HistoryStatusFilter.cancelled, isArabic ? 'ملغاة' : 'Canceled'),
    ];

    return SizedBox(
      height: 44,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: EdgeInsets.symmetric(horizontal: desktop ? 28 : 16),
        itemCount: items.length,
        separatorBuilder: (_, _) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final item = items[index];
          final active = selected == item.$1;
          return PressableScale(
            onTap: () => onChanged(item.$1),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
              decoration: BoxDecoration(
                color: active ? AppColors.primary : AppColors.white,
                borderRadius: BorderRadius.circular(99),
                border: Border.all(
                  color: active ? AppColors.primary : AppColors.line,
                ),
              ),
              child: Text(
                item.$2,
                style: AppText.caption.copyWith(
                  color: active ? AppColors.white : AppColors.inkSoft,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _OrderHistoryCard extends StatelessWidget {
  const _OrderHistoryCard({
    required this.trip,
    required this.strings,
    required this.isArabic,
    required this.inProgress,
    required this.onOpenDetails,
  });

  final Trip trip;
  final AppStrings strings;
  final bool isArabic;
  final bool inProgress;
  final VoidCallback onOpenDetails;

  @override
  Widget build(BuildContext context) {
    final pickup = _place(trip.pickupCity, trip.pickupLabel);
    final delivery = _place(trip.deliveryCity, trip.deliveryLabel);
    final date = formatTripDate(
      trip.tripDateRaw,
      Localizations.localeOf(context).languageCode,
    );
    final badge = _badgeFor(trip, strings, isArabic);
    final actionLabel = inProgress
        ? (isArabic ? 'متابعة التفاصيل' : 'Continue details')
        : (isArabic ? 'عرض التفاصيل' : 'View details');
    final plate = trip.truck?.plateNumber?.trim();
    final plateParts = _splitPlateDigitsLetters(
      (plate != null && plate.isNotEmpty) ? plate : null,
    );
    final ref = trip.reference.trim().isNotEmpty ? trip.reference.trim() : '—';
    final shipmentLine = isArabic
        ? 'الشحنة: من $pickup الى $delivery'
        : 'Shipment: from $pickup to $delivery';
    final plateLabel = isArabic ? 'رقم السيارة:' : 'Vehicle number:';
    final refLine = isArabic ? 'رقم الشحنة: $ref' : 'Shipment number: $ref';
    final detailStyle = AppText.body.copyWith(
      color: AppColors.inkSoft,
      fontWeight: FontWeight.w700,
      height: 1.5,
      fontSize: 14.5,
    );

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.line),
        boxShadow: [
          BoxShadow(
            color: AppColors.ink.withValues(alpha: 0.04),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _Thumb(
                inProgress: inProgress,
                cancelled:
                    trip.status.displayStage == TripStatus.cancelled,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Text(
                            delivery,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppText.title.copyWith(fontSize: 16),
                          ),
                        ),
                        const SizedBox(width: 8),
                        _StatusBadge(
                          label: badge.label,
                          foreground: badge.fg,
                          background: badge.bg,
                        ),
                      ],
                    ),
                    if (date != null) ...[
                      const SizedBox(height: 4),
                      Text(
                        date,
                        style: AppText.caption.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                    const SizedBox(height: 8),
                    Text(shipmentLine, style: detailStyle),
                    const SizedBox(height: 4),
                    // Hard LTR paint: digits widget then letter widget (99001 د).
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.baseline,
                      textBaseline: TextBaseline.alphabetic,
                      children: [
                        Text(plateLabel, style: detailStyle),
                        // Explicit gap so `رقم السيارة: 99001 D` stays readable in RTL.
                        const SizedBox(width: 8),
                        Directionality(
                          textDirection: TextDirection.ltr,
                          child: Row(
                            textDirection: TextDirection.ltr,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                plateParts.digits,
                                textDirection: TextDirection.ltr,
                                style: detailStyle,
                              ),
                              if (plateParts.letters.isNotEmpty) ...[
                                const SizedBox(width: 6),
                                Text(
                                  plateParts.letters,
                                  textDirection: TextDirection.ltr,
                                  style: detailStyle,
                                ),
                              ],
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(refLine, style: detailStyle),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          _ActionButton(
            label: actionLabel,
            filled: true,
            onTap: onOpenDetails,
          ),
        ],
      ),
    );
  }
}

class _Thumb extends StatelessWidget {
  const _Thumb({
    required this.inProgress,
    required this.cancelled,
  });

  final bool inProgress;
  final bool cancelled;

  @override
  Widget build(BuildContext context) {
    final bg = cancelled
        ? AppColors.dangerSoft
        : inProgress
            ? AppColors.primarySoft
            : AppColors.successSoft;
    final fg = cancelled
        ? AppColors.danger
        : inProgress
            ? AppColors.primary
            : AppColors.success;
    final icon = cancelled
        ? Icons.cancel_outlined
        : inProgress
            ? Icons.local_shipping_rounded
            : Icons.check_circle_outline_rounded;

    return Container(
      width: 72,
      height: 72,
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Icon(icon, color: fg, size: 30),
    );
  }
}

class _StatusBadge extends StatelessWidget {
  const _StatusBadge({
    required this.label,
    required this.foreground,
    required this.background,
  });

  final String label;
  final Color foreground;
  final Color background;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(99),
      ),
      child: Text(
        label,
        style: AppText.caption.copyWith(
          color: foreground,
          fontWeight: FontWeight.w800,
          fontSize: 11,
        ),
      ),
    );
  }
}

class _BadgeStyle {
  const _BadgeStyle(this.label, this.fg, this.bg);
  final String label;
  final Color fg;
  final Color bg;
}

_BadgeStyle _badgeFor(Trip trip, AppStrings strings, bool isArabic) {
  final stage = trip.status.displayStage;
  if (stage == TripStatus.cancelled) {
    return _BadgeStyle(
      isArabic ? 'ملغاة' : 'Canceled',
      AppColors.danger,
      AppColors.dangerSoft,
    );
  }
  if (stage == TripStatus.delivered) {
    return _BadgeStyle(
      isArabic ? 'مكتملة' : 'Completed',
      AppColors.success,
      AppColors.successSoft,
    );
  }
  return _BadgeStyle(
    isArabic ? 'قيد التنفيذ' : 'In Progress',
    AppColors.primaryDark,
    AppColors.primarySoft,
  );
}

class _ActionButton extends StatelessWidget {
  const _ActionButton({
    required this.label,
    required this.filled,
    required this.onTap,
  });

  final String label;
  final bool filled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return PressableScale(
      onTap: onTap,
      child: Container(
        height: 46,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: filled ? AppColors.primary : AppColors.white,
          borderRadius: BorderRadius.circular(99),
          border: Border.all(
            color: filled ? AppColors.primary : AppColors.line,
            width: 1.4,
          ),
        ),
        child: Text(
          label,
          style: AppText.button.copyWith(
            color: filled ? AppColors.white : AppColors.ink,
            fontSize: 14,
          ),
        ),
      ),
    );
  }
}

class _EmptyPanel extends StatelessWidget {
  const _EmptyPanel({
    required this.icon,
    required this.title,
    required this.subtitle,
    this.actionLabel,
    this.onAction,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(28),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: AppColors.line),
      ),
      child: Column(
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              color: AppColors.primarySoft,
              borderRadius: BorderRadius.circular(18),
            ),
            child: Icon(icon, color: AppColors.primary),
          ),
          const SizedBox(height: 14),
          Text(title, style: AppText.title, textAlign: TextAlign.center),
          const SizedBox(height: 6),
          Text(
            subtitle,
            style: AppText.bodyMuted,
            textAlign: TextAlign.center,
          ),
          if (actionLabel != null && onAction != null) ...[
            const SizedBox(height: 16),
            TextButton(onPressed: onAction, child: Text(actionLabel!)),
          ],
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

/// Map common Arabic plate letters to Latin so RTL cannot reorder the plate.
const Map<String, String> _arabicPlateLetterToLatin = {
  'ا': 'A',
  'أ': 'A',
  'إ': 'A',
  'آ': 'A',
  'ب': 'B',
  'ج': 'J',
  'د': 'D',
  'ر': 'R',
  'س': 'S',
  'ص': 'S',
  'ط': 'T',
  'ع': 'E',
  'ف': 'F',
  'ق': 'Q',
  'ك': 'K',
  'ل': 'L',
  'م': 'M',
  'ن': 'N',
  'ه': 'H',
  'و': 'W',
  'ي': 'Y',
  'ى': 'Y',
};

String _toLatinPlateLetters(String value) {
  final buffer = StringBuffer();
  for (final rune in value.runes) {
    final ch = String.fromCharCode(rune);
    buffer.write(_arabicPlateLetterToLatin[ch] ?? ch);
  }
  return buffer.toString().toUpperCase();
}

({String digits, String letters}) _splitPlateDigitsLetters(String? raw) {
  if (raw == null || raw.trim().isEmpty) {
    return (digits: '—', letters: '');
  }
  final normalized = _toLatinPlateLetters(raw.trim());
  final parts = normalized
      .split(RegExp(r'\s+'))
      .where((p) => p.isNotEmpty)
      .toList();
  final digits = <String>[];
  final letters = <String>[];
  for (final part in parts) {
    if (RegExp(r'^[\d٠-٩۰-۹]+$').hasMatch(part)) {
      digits.add(part);
    } else if (RegExp(r'^[A-Z]+$').hasMatch(part)) {
      letters.add(part);
    } else {
      // Glued token like D99001 / 99001D
      final digitMatch = RegExp(r'[\d٠-٩۰-۹]+').firstMatch(part);
      if (digitMatch != null) {
        digits.add(digitMatch.group(0)!);
        final letterOnly =
            part.replaceAll(RegExp(r'[\d٠-٩۰-۹]+'), '').trim();
        if (letterOnly.isNotEmpty) letters.add(letterOnly);
      } else {
        letters.add(part);
      }
    }
  }
  if (digits.isEmpty) {
    return (digits: normalized, letters: '');
  }
  return (
    digits: digits.join(' '),
    letters: letters.join(' '),
  );
}
