import 'package:flutter/material.dart';

/// Literal visual route: origin then ------> then destination.
///
/// Always paints left→right regardless of app RTL, e.g.
/// `مسقط------> نزوى` for Muscat → Nizwa.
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

  static const String _arrow = '------>';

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
        children: [
          Flexible(
            child: Text(
              origin,
              maxLines: maxLines,
              overflow: TextOverflow.ellipsis,
              softWrap: softWrap,
              textAlign: TextAlign.start,
              style: textStyle,
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: Text(
              _arrow,
              style: arrowStyle,
            ),
          ),
          Flexible(
            child: Text(
              destination,
              maxLines: maxLines,
              overflow: TextOverflow.ellipsis,
              softWrap: softWrap,
              textAlign: TextAlign.start,
              style: textStyle,
            ),
          ),
        ],
      ),
    );
  }
}
