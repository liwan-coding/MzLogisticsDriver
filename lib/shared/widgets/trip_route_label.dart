import 'package:flutter/material.dart';

/// Origin → destination route row that stays correct in RTL.
///
/// Uses a [Row] so Flutter lays out origin, then arrow, then destination
/// in reading order. In RTL that paints as destination ← origin
/// (e.g. نزوى ← مسقط for Muscat → Nizwa).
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

  @override
  Widget build(BuildContext context) {
    final textStyle = style ?? DefaultTextStyle.of(context).style;
    final iconColor = arrowColor ?? textStyle.color;
    final iconSize = (textStyle.fontSize ?? 14) + 2;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Flexible(
          child: Text(
            origin,
            maxLines: maxLines,
            overflow: TextOverflow.ellipsis,
            softWrap: softWrap,
            style: textStyle,
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 6),
          child: Icon(
            Icons.arrow_forward_rounded,
            size: iconSize,
            color: iconColor,
          ),
        ),
        Flexible(
          child: Text(
            destination,
            maxLines: maxLines,
            overflow: TextOverflow.ellipsis,
            softWrap: softWrap,
            style: textStyle,
          ),
        ),
      ],
    );
  }
}
