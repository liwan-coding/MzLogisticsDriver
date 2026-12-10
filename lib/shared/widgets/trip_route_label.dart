import 'package:flutter/material.dart';

/// Route strip that stays readable as: origin then ` -----> ` then destination
/// (e.g. `مسقط -----> نزوى` for Muscat → Nizwa).
///
/// The surrounding page stays RTL: this widget aligns to the directional start
/// (right in Arabic). Only the route strip itself uses an LTR [Row] so the
/// arrow never mirrors or reorders via bidi.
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

    // Align with ambient RTL/LTR; do not force the page/slot into LTR.
    return Align(
      alignment: AlignmentDirectional.centerStart,
      child: Row(
        // Keep paint order: origin · -----> · destination (never flip).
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
              '----->',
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
    );
  }
}
