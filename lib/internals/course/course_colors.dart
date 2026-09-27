import 'package:flutter/material.dart';

import '../shared/theme/app_colors.dart';
import 'models/course.dart';

/// Deterministic (foreground, background) accent pair for a course, picked
/// from the theme's accent palette by hashing its id. Purely a display
/// concern, so it lives outside the [Course] model.
(Color, Color) courseAccent(Course course, AppColors colors) {
  final palette = [
    (colors.accentViolet, colors.accentVioletBg),
    (colors.accentCyan, colors.accentCyanBg),
    (colors.accentLightBlue, colors.accentLightBlueBg),
    (colors.accentPink, colors.accentPinkBg),
    (colors.accentLime, colors.accentLimeBg),
  ];
  return palette[course.id.hashCode.abs() % palette.length];
}
