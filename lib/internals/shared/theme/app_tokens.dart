import 'package:flutter/material.dart';

/// Spacing scale (px) — `--space-*` in `tokens/semantic.css`.
class AppSpace {
  static const s2 = 2.0;
  static const s4 = 4.0;
  static const s6 = 6.0;
  static const s8 = 8.0;
  static const s10 = 10.0;
  static const s12 = 12.0;
  static const s14 = 14.0;
  static const s16 = 16.0;
  static const s20 = 20.0;
  static const s24 = 24.0;
  static const s28 = 28.0;
  static const s32 = 32.0;
}

/// Corner radius scale — `--radius-*` in `tokens/semantic.css`.
class AppRadius {
  static const r6 = 6.0;
  static const r8 = 8.0;
  static const r10 = 10.0;
  static const r12 = 12.0;
  static const r16 = 16.0;
  static const full = 1000.0;
}

/// Shadows transcribed from `tokens/semantic.css`.
class AppShadows {
  static const field = [
    BoxShadow(color: Color(0x08000000), offset: Offset(0, 1), blurRadius: 2),
  ];

  static const popover = [
    BoxShadow(color: Color(0x14000000), offset: Offset(0, 2), blurRadius: 8),
    BoxShadow(color: Color(0x14000000), blurRadius: 1),
  ];
}

/// Builds a [TextStyle] the same way the design's inline `font:` shorthand
/// does: weight, size, line-height (as a ratio) and letter-spacing (as a
/// fraction of the font size, matching the CSS `em` tracking values).
TextStyle dsText({
  required FontWeight weight,
  required double size,
  double height = 1.4,
  double trackingEm = 0,
  Color? color,
  TextDecoration? decoration,
}) {
  return TextStyle(
    fontWeight: weight,
    fontSize: size,
    height: height,
    letterSpacing: trackingEm * size,
    color: color,
    decoration: decoration,
  );
}
