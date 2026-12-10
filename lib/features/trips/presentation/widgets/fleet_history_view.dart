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

enum HistoryStatusFilter { all, delivered, cancelled }

enum HistoryDateFilter { all, today, week, month }

/// History dashboard aligned with [FleetTripsView] design language.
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
  final _search = TextEditingController();
  HistoryStatusFilter _status = HistoryStatusFilter.all;
  HistoryDateFilter _date = HistoryDateFilter.all;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  bool get _hasQuery => _search.text.trim().isNotEmpty;

  bool get _hasFilters =>
      _status != HistoryStatusFilter.all ||
      _date != HistoryDateFilter.all ||
      _hasQuery;

  List<Trip> get _filtered {
    final q = _search.text.trim().toLowerCase();
    final now = DateTime.now();
    return widget.trips.where((trip) {
      if (_status == HistoryStatusFilter.delivered &&
          trip.status.displayStage != TripStatus.delivered) {
        return false;
      }
      if (_status == HistoryStatusFilter.cancelled &&
          trip.status.displayStage != TripStatus.cancelled) {
        return false;
      }
      if (_date != HistoryDateFilter.all) {
        final raw = trip.tripDateRaw;
        final parsed = raw == null ? null : DateTime.tryParse(raw)?.toLocal();
        if (parsed == null) return false;
        final startOfToday = DateTime(now.year, now.month, now.day);
        final start = switch (_date) {
          HistoryDateFilter.today => startOfToday,
          HistoryDateFilter.week => startOfToday.subtract(const Duration(days: 7)),
          HistoryDateFilter.month =>
            startOfToday.subtract(const Duration(days: 30)),
          HistoryDateFilter.all => startOfToday,
        };
        if (parsed.isBefore(start)) return false;
      }
      if (q.isEmpty) return true;
      final haystack = [
        trip.reference,
        trip.pickupCity,
        trip.deliveryCity,
        trip.pickupAddress,
        trip.deliveryAddress,
        trip.truck?.plateNumber,
      ].whereType<String>().join(' ').toLowerCase();
      return haystack.contains(q);
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';
    final desktop = Breakpoints.isDesktop(context);
    final trips = widget.trips;
    final delivered = trips
        .where((t) => t.status.displayStage == TripStatus.delivered)
        .length;
    final cancelled = trips
        .where((t) => t.status.displayStage == TripStatus.cancelled)
        .length;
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
                child: _HistoryHeader(isArabic: isArabic),
              ),
              SliverPadding(
                padding: EdgeInsets.fromLTRB(
                  desktop ? 28 : 16,
                  8,
                  desktop ? 28 : 16,
                  desktop ? 40 : 24,
                ),
                sliver: SliverToBoxAdapter(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (widget.usingSamples) ...[
                        _SampleNote(isArabic: isArabic),
                        const SizedBox(height: 16),
                      ],
                      _StatsRow(
                        total: trips.length,
                        delivered: delivered,
                        cancelled: cancelled,
                        isArabic: isArabic,
                      ),
                      const SizedBox(height: 18),
                      _SearchField(
                        controller: _search,
                        isArabic: isArabic,
                        onChanged: (_) => setState(() {}),
                        onClear: () {
                          _search.clear();
                          setState(() {});
                        },
                      ),
                      const SizedBox(height: 12),
                      _FilterStrip(
                        status: _status,
                        date: _date,
                        isArabic: isArabic,
                        onStatus: (v) => setState(() => _status = v),
                        onDate: (v) => setState(() => _date = v),
                      ),
                      const SizedBox(height: 22),
                      _SectionTitle(
                        title: isArabic ? 'سجل الرحلات' : 'Trip history',
                        trailing: '${filtered.length}',
                      ),
                      const SizedBox(height: 12),
                      if (trips.isEmpty)
                        _EmptyPanel(
                          icon: Icons.history_rounded,
                          title: widget.strings.t('history.empty'),
                          subtitle: isArabic
                              ? 'ستظهر الرحلات المكتملة والملغاة هنا.'
                              : 'Completed and cancelled trips will show up here.',
                        )
                      else if (filtered.isEmpty)
                        _EmptyPanel(
                          icon: Icons.search_off_rounded,
                          title: isArabic
                              ? 'لا نتائج مطابقة'
                              : 'No matching trips',
                          subtitle: isArabic
                              ? 'جرّب رقم الرحلة أو الحالة أو التاريخ أو المدينة.'
                              : 'Try trip #, status, date, or city filters.',
                          actionLabel: _hasFilters
                              ? (isArabic ? 'مسح الفلاتر' : 'Clear filters')
                              : null,
                          onAction: _hasFilters
                              ? () => setState(() {
                                    _search.clear();
                                    _status = HistoryStatusFilter.all;
                                    _date = HistoryDateFilter.all;
                                  })
                              : null,
                        )
                      else
                        _HistoryTimeline(
                          trips: filtered,
                          strings: widget.strings,
                          onOpenTrip: widget.onOpenTrip,
                        ),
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

class _HistoryHeader extends StatelessWidget {
  const _HistoryHeader({required this.isArabic});

  final bool isArabic;

  @override
  Widget build(BuildContext context) {
    final desktop = Breakpoints.isDesktop(context);
    return Padding(
      padding: EdgeInsets.fromLTRB(
        desktop ? 28 : 16,
        MediaQuery.paddingOf(context).top + 14,
        desktop ? 28 : 16,
        8,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            isArabic ? 'الأرشيف التشغيلي' : 'Operations archive',
            style: AppText.caption.copyWith(
              color: AppColors.muted,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            isArabic ? 'السجل' : 'History',
            style: AppText.heading.copyWith(
              fontSize: desktop ? 28 : 24,
              letterSpacing: -0.5,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            isArabic
                ? 'راجع الرحلات المكتملة والملغاة مع بحث وفلاتر سريعة.'
                : 'Review completed and cancelled trips with search and filters.',
            style: AppText.bodyMuted,
          ),
        ],
      ),
    );
  }
}

class _StatsRow extends StatelessWidget {
  const _StatsRow({
    required this.total,
    required this.delivered,
    required this.cancelled,
    required this.isArabic,
  });

  final int total;
  final int delivered;
  final int cancelled;
  final bool isArabic;

  @override
  Widget build(BuildContext context) {
    final items = [
      (total, isArabic ? 'الإجمالي' : 'Total', AppColors.ink),
      (delivered, isArabic ? 'مكتملة' : 'Completed', AppColors.success),
      (cancelled, isArabic ? 'ملغاة' : 'Cancelled', AppColors.danger),
    ];
    return Row(
      children: [
        for (var i = 0; i < items.length; i++) ...[
          if (i > 0) const SizedBox(width: 10),
          Expanded(
            child: Container(
              padding: const EdgeInsets.fromLTRB(14, 14, 14, 14),
              decoration: BoxDecoration(
                color: AppColors.white,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: AppColors.line),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${items[i].$1}',
                    style: AppText.display.copyWith(
                      color: items[i].$3,
                      fontSize: 28,
                      height: 1,
                      letterSpacing: -1,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    items[i].$2,
                    style: AppText.caption.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ],
    );
  }
}

class _SearchField extends StatelessWidget {
  const _SearchField({
    required this.controller,
    required this.isArabic,
    required this.onChanged,
    required this.onClear,
  });

  final TextEditingController controller;
  final bool isArabic;
  final ValueChanged<String> onChanged;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      onChanged: onChanged,
      style: AppText.body.copyWith(fontWeight: FontWeight.w600),
      decoration: InputDecoration(
        hintText: isArabic
            ? 'ابحث برقم الرحلة أو المدينة أو اللوحة…'
            : 'Search trip #, city, or plate…',
        hintStyle: AppText.bodyMuted,
        prefixIcon: const Icon(Icons.search_rounded, color: AppColors.muted),
        suffixIcon: controller.text.isEmpty
            ? null
            : IconButton(
                onPressed: onClear,
                icon: const Icon(Icons.close_rounded, color: AppColors.muted),
              ),
        filled: true,
        fillColor: AppColors.white,
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: AppColors.line),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: AppColors.line),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: AppColors.primary, width: 1.4),
        ),
      ),
    );
  }
}

class _FilterStrip extends StatelessWidget {
  const _FilterStrip({
    required this.status,
    required this.date,
    required this.isArabic,
    required this.onStatus,
    required this.onDate,
  });

  final HistoryStatusFilter status;
  final HistoryDateFilter date;
  final bool isArabic;
  final ValueChanged<HistoryStatusFilter> onStatus;
  final ValueChanged<HistoryDateFilter> onDate;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              _Chip(
                label: isArabic ? 'الكل' : 'All',
                selected: status == HistoryStatusFilter.all,
                onTap: () => onStatus(HistoryStatusFilter.all),
              ),
              const SizedBox(width: 8),
              _Chip(
                label: isArabic ? 'مكتملة' : 'Completed',
                selected: status == HistoryStatusFilter.delivered,
                onTap: () => onStatus(HistoryStatusFilter.delivered),
              ),
              const SizedBox(width: 8),
              _Chip(
                label: isArabic ? 'ملغاة' : 'Cancelled',
                selected: status == HistoryStatusFilter.cancelled,
                onTap: () => onStatus(HistoryStatusFilter.cancelled),
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              _Chip(
                label: isArabic ? 'أي تاريخ' : 'Any date',
                selected: date == HistoryDateFilter.all,
                onTap: () => onDate(HistoryDateFilter.all),
                soft: true,
              ),
              const SizedBox(width: 8),
              _Chip(
                label: isArabic ? 'اليوم' : 'Today',
                selected: date == HistoryDateFilter.today,
                onTap: () => onDate(HistoryDateFilter.today),
                soft: true,
              ),
              const SizedBox(width: 8),
              _Chip(
                label: isArabic ? '٧ أيام' : '7 days',
                selected: date == HistoryDateFilter.week,
                onTap: () => onDate(HistoryDateFilter.week),
                soft: true,
              ),
              const SizedBox(width: 8),
              _Chip(
                label: isArabic ? '٣٠ يوم' : '30 days',
                selected: date == HistoryDateFilter.month,
                onTap: () => onDate(HistoryDateFilter.month),
                soft: true,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip({
    required this.label,
    required this.selected,
    required this.onTap,
    this.soft = false,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;
  final bool soft;

  @override
  Widget build(BuildContext context) {
    return PressableScale(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: selected
              ? (soft ? AppColors.primarySoft : AppColors.ink)
              : AppColors.white,
          borderRadius: BorderRadius.circular(99),
          border: Border.all(
            color: selected
                ? (soft ? AppColors.primaryMuted : AppColors.ink)
                : AppColors.line,
          ),
        ),
        child: Text(
          label,
          style: AppText.caption.copyWith(
            color: selected
                ? (soft ? AppColors.primaryDark : AppColors.white)
                : AppColors.inkSoft,
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle({required this.title, this.trailing});

  final String title;
  final String? trailing;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Text(
          title,
          style: AppText.title.copyWith(fontSize: 15, letterSpacing: -0.2),
        ),
        if (trailing != null) ...[
          const Spacer(),
          Text(
            trailing!,
            style: AppText.caption.copyWith(
              color: AppColors.ink,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ],
    );
  }
}

class _HistoryTimeline extends StatelessWidget {
  const _HistoryTimeline({
    required this.trips,
    required this.strings,
    required this.onOpenTrip,
  });

  final List<Trip> trips;
  final AppStrings strings;
  final ValueChanged<Trip> onOpenTrip;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        for (var i = 0; i < trips.length; i++)
          _HistoryTimelineItem(
            trip: trips[i],
            strings: strings,
            isLast: i == trips.length - 1,
            onTap: () => onOpenTrip(trips[i]),
          ),
      ],
    );
  }
}

class _HistoryTimelineItem extends StatelessWidget {
  const _HistoryTimelineItem({
    required this.trip,
    required this.strings,
    required this.isLast,
    required this.onTap,
  });

  final Trip trip;
  final AppStrings strings;
  final bool isLast;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final pickup = _place(trip.pickupCity, trip.pickupLabel);
    final delivery = _place(trip.deliveryCity, trip.deliveryLabel);
    final date = formatTripDate(
      trip.tripDateRaw,
      Localizations.localeOf(context).languageCode,
    );
    final cancelled = trip.status.displayStage == TripStatus.cancelled;
    final accent = cancelled ? AppColors.danger : AppColors.success;

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            width: 28,
            child: Column(
              children: [
                Container(
                  width: 12,
                  height: 12,
                  decoration: BoxDecoration(
                    color: accent,
                    shape: BoxShape.circle,
                    border: Border.all(color: AppColors.white, width: 2),
                    boxShadow: [
                      BoxShadow(
                        color: accent.withValues(alpha: 0.35),
                        blurRadius: 6,
                      ),
                    ],
                  ),
                ),
                if (!isLast)
                  Expanded(
                    child: Container(
                      width: 2,
                      margin: const EdgeInsets.symmetric(vertical: 4),
                      color: AppColors.line,
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(bottom: isLast ? 0 : 12),
              child: PressableScale(
                onTap: onTap,
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.fromLTRB(16, 16, 14, 16),
                  decoration: BoxDecoration(
                    color: AppColors.white,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: AppColors.line),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.ink.withValues(alpha: 0.04),
                        blurRadius: 16,
                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),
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
                              style: AppText.title.copyWith(fontSize: 15),
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 5,
                            ),
                            decoration: BoxDecoration(
                              color: cancelled
                                  ? AppColors.dangerSoft
                                  : AppColors.successSoft,
                              borderRadius: BorderRadius.circular(99),
                            ),
                            child: Text(
                              strings.t(trip.status.labelKey),
                              style: AppText.caption.copyWith(
                                color: accent,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Text(
                        delivery,
                        style: AppText.heading.copyWith(
                          fontSize: 20,
                          letterSpacing: -0.4,
                          height: 1.15,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        '$pickup  →  $delivery',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppText.caption.copyWith(
                          color: AppColors.inkSoft,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          if (date != null)
                            Expanded(
                              child: Text(date, style: AppText.caption),
                            )
                          else
                            const Spacer(),
                          if (trip.truck?.plateNumber != null) ...[
                            Icon(
                              Icons.local_shipping_outlined,
                              size: 14,
                              color: AppColors.muted,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              trip.truck!.plateNumber!,
                              style: AppText.caption.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(width: 8),
                          ],
                          const Icon(
                            Icons.chevron_right_rounded,
                            color: AppColors.muted,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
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
              color: AppColors.surfaceAlt,
              borderRadius: BorderRadius.circular(18),
            ),
            child: Icon(icon, color: AppColors.muted),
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
            TextButton(
              onPressed: onAction,
              child: Text(actionLabel!),
            ),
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
