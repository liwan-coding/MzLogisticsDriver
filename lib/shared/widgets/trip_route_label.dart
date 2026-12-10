import 'package:flutter/material.dart';

/// Literal visual route: origin then ------> then destination.
///
/// Forced LTR widget order + Unicode LTR overrides so Arabic city names
/// cannot bidi-mirror the arrow into `<------`.
/// Example: `مسقط------> نزوى` for Muscat → Nizwa.
class TripRouteLabel extends StatelessWidget {
  const TripRouteLabel({
    super.key,
    required this.origin,
    required this.destination,
    this.style,
    this.arrowColor,
    this.maxLines = 1,
    this.softWrap = false,
  });

  final String origin;
  final String destination;
  final TextStyle? style;
  final Color? arrowColor;
  final int maxLines;
  final bool softWrap;

  /// LRO ... PDF keeps the glyph sequence left-to-right.
  static const String _arrow = '\u202D------>\u202C';

  @override
  Widget build(BuildContext context) {
    final textStyle = style ?? DefaultTextStyle.of(context).style;
    final arrowStyle = textStyle.copyWith(
      color: arrowColor ?? textStyle.color,
      fontWeight: FontWeight.w700,
      letterSpacing: -0.5,
    );

    return Directionality(
      textDirection: TextDirection.ltr,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        textDirection: TextDirection.ltr,
        children: [
          Flexible(
            child: Text(
              origin,
              maxLines: maxLines,
              overflow: TextOverflow.ellipsis,
              softWrap: softWrap,
              textAlign: TextAlign.left,
              textDirection: TextDirection.rtl,
              style: textStyle,
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: Text(
              _arrow,
              textDirection: TextDirection.ltr,
              style: arrowStyle,
            ),
          ),
          Flexible(
            child: Text(
              destination,
              maxLines: maxLines,
              overflow: TextOverflow.ellipsis,
              softWrap: softWrap,
              textAlign: TextAlign.left,
              textDirection: TextDirection.rtl,
              style: textStyle,
            ),
          ),
        ],
      ),
    );
  }
}
