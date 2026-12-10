import 'package:flutter/material.dart';

/// Hard-fixed visual route: `[origin] [----->] [destination]`.
///
/// Example paint order on screen (left → right): `مسقط` then `----->` then `نزوى`.
///
/// Built from three separate widgets inside an LTR [Row]. Never concatenates
/// origin/arrow/destination into one bidi string.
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
    final iconSize = (textStyle.fontSize ?? 14) + 6;
    final ambientRtl = Directionality.of(context) == TextDirection.rtl;

    // Absolute alignment with the page edge; strip layout is independent.
    return Align(
      alignment: ambientRtl ? Alignment.centerRight : Alignment.centerLeft,
      child: Directionality(
        textDirection: TextDirection.ltr,
        child: Row(
          textDirection: TextDirection.ltr,
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.start,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // 1) Origin city — own Text widget
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 140),
              child: Text(
                origin,
                maxLines: maxLines,
                overflow: TextOverflow.ellipsis,
                softWrap: softWrap,
                style: textStyle,
              ),
            ),
            // 2) Arrow — Icon cannot be bidi-mirrored like `<-----`
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: Row(
                textDirection: TextDirection.ltr,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    '-----',
                    textDirection: TextDirection.ltr,
                    style: textStyle.copyWith(
                      color: color,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 0.5,
                      height: 1,
                    ),
                  ),
                  Icon(
                    Icons.arrow_right_alt_rounded,
                    size: iconSize,
                    color: color,
                    textDirection: TextDirection.ltr,
                  ),
                ],
              ),
            ),
            // 3) Destination city — own Text widget
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 140),
              child: Text(
                destination,
                maxLines: maxLines,
                overflow: TextOverflow.ellipsis,
                softWrap: softWrap,
                style: textStyle,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
