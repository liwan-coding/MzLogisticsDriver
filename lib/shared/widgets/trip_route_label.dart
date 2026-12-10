import 'package:flutter/material.dart';

/// Route strip: origin then ` -----> ` then destination
/// (e.g. `مسقط -----> نزوى` for Muscat → Nizwa).
///
/// Outer alignment follows the ambient RTL/LTR page. The strip itself is
/// wrapped in an LTR [Directionality] so ambient Arabic RTL cannot reverse
/// the children or mirror `----->` into `<-----`.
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

  /// LTR embedding around the arrow so bidi never mirrors it.
  static const String _arrow = '\u202A----->\u202C';

  @override
  Widget build(BuildContext context) {
    final textStyle = style ?? DefaultTextStyle.of(context).style;
    final color = arrowColor ?? textStyle.color ?? const Color(0xFF0F172A);

    return Align(
      // Stay with the RTL page (start = right in Arabic).
      alignment: AlignmentDirectional.centerStart,
      child: Directionality(
        // Isolate paint order from ambient RTL.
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
              padding: const EdgeInsets.symmetric(horizontal: 10),
              child: Text(
                _arrow,
                textDirection: TextDirection.ltr,
                style: textStyle.copyWith(
                  color: color,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1.2,
                ),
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
