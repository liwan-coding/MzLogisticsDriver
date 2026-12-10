import 'package:flutter/material.dart';

/// Literal left-to-right route: origin then ------> then destination.
///
/// Uses an LTR [Row] plus a non-mirroring arrow icon so Arabic city names
/// cannot flip the strip via bidi (e.g. stays `مسقط ------> نزوى`).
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
    final color = arrowColor ?? textStyle.color ?? const Color(0xFF0F172A);
    final iconSize = (textStyle.fontSize ?? 14) + 4;

    return Align(
      alignment: Alignment.centerLeft,
      child: Directionality(
        textDirection: TextDirection.ltr,
        child: Row(
          textDirection: TextDirection.ltr,
          mainAxisSize: MainAxisSize.min,
          children: [
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 140),
              child: Text(
                origin,
                maxLines: maxLines,
                overflow: TextOverflow.ellipsis,
                softWrap: softWrap,
                textDirection: TextDirection.rtl,
                textAlign: TextAlign.right,
                style: textStyle,
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 6),
              child: Row(
                textDirection: TextDirection.ltr,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    '-----',
                    textDirection: TextDirection.ltr,
                    style: textStyle.copyWith(
                      color: color,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -1,
                    ),
                  ),
                  Icon(
                    Icons.arrow_right_alt_rounded,
                    size: iconSize,
                    color: color,
                    // Never mirror in RTL ambient direction.
                    textDirection: TextDirection.ltr,
                  ),
                ],
              ),
            ),
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 140),
              child: Text(
                destination,
                maxLines: maxLines,
                overflow: TextOverflow.ellipsis,
                softWrap: softWrap,
                textDirection: TextDirection.rtl,
                textAlign: TextAlign.left,
                style: textStyle,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
