import 'package:flutter/material.dart';

/// Semantic color tokens transcribed from the "Study Helper" design system
/// (`_ds/.../tokens/fig-tokens.css` + `semantic.css`).
class AppColors {
  const AppColors({
    required this.primaryNormal,
    required this.primaryStrong,
    required this.primaryHeavy,
    required this.labelStrong,
    required this.labelNormal,
    required this.labelNeutral,
    required this.labelAlternative,
    required this.labelAssistive,
    required this.labelDisable,
    required this.bgNormal,
    required this.bgAlternative,
    required this.bgElevated,
    required this.fillNormal,
    required this.fillStrong,
    required this.fillAlternative,
    required this.lineNormal,
    required this.lineNeutral,
    required this.lineAlternative,
    required this.lineStrong,
    required this.statusPositive,
    required this.statusCautionary,
    required this.statusNegative,
    required this.accentViolet,
    required this.accentVioletBg,
    required this.accentCyan,
    required this.accentCyanBg,
    required this.accentLightBlue,
    required this.accentLightBlueBg,
    required this.accentPink,
    required this.accentPinkBg,
    required this.accentLime,
    required this.accentLimeBg,
  });

  final Color primaryNormal;
  final Color primaryStrong;
  final Color primaryHeavy;

  final Color labelStrong;
  final Color labelNormal;
  final Color labelNeutral;
  final Color labelAlternative;
  final Color labelAssistive;
  final Color labelDisable;

  final Color bgNormal;
  final Color bgAlternative;
  final Color bgElevated;

  final Color fillNormal;
  final Color fillStrong;
  final Color fillAlternative;

  final Color lineNormal;
  final Color lineNeutral;
  final Color lineAlternative;
  final Color lineStrong;

  final Color statusPositive;
  final Color statusCautionary;
  final Color statusNegative;

  final Color accentViolet;
  final Color accentVioletBg;
  final Color accentCyan;
  final Color accentCyanBg;
  final Color accentLightBlue;
  final Color accentLightBlueBg;
  final Color accentPink;
  final Color accentPinkBg;
  final Color accentLime;
  final Color accentLimeBg;

  static const light = AppColors(
    primaryNormal: Color(0xFF0066FF),
    primaryStrong: Color(0xFF005EEB),
    primaryHeavy: Color(0xFF0054D1),
    labelStrong: Color(0xFF000000),
    labelNormal: Color(0xFF171717),
    labelNeutral: Color(0xE02E2F33),
    labelAlternative: Color(0x9C373C3C),
    labelAssistive: Color(0x47373C3C),
    labelDisable: Color(0x29373C3C),
    bgNormal: Color(0xFFFFFFFF),
    bgAlternative: Color(0xFFF7F7F8),
    bgElevated: Color(0xFFFFFFFF),
    fillNormal: Color(0x14707378),
    fillStrong: Color(0x29707378),
    fillAlternative: Color(0x0D707378),
    lineNormal: Color(0x38707378),
    lineNeutral: Color(0x29707378),
    lineAlternative: Color(0x14707378),
    lineStrong: Color(0x85707378),
    statusPositive: Color(0xFF00BF40),
    statusCautionary: Color(0xFFFF9200),
    statusNegative: Color(0xFFFF4242),
    accentViolet: Color(0xFF5B37ED),
    accentVioletBg: Color(0xFF6541F2),
    accentCyan: Color(0xFF0098B2),
    accentCyanBg: Color(0xFF00BDDE),
    accentLightBlue: Color(0xFF008DCF),
    accentLightBlueBg: Color(0xFF00AEFF),
    accentPink: Color(0xFFE846CD),
    accentPinkBg: Color(0xFFF553DA),
    accentLime: Color(0xFF429E00),
    accentLimeBg: Color(0xFF58CF04),
  );

  static const dark = AppColors(
    primaryNormal: Color(0xFF3385FF),
    primaryStrong: Color(0xFF1A75FF),
    primaryHeavy: Color(0xFF0066FF),
    labelStrong: Color(0xFFFFFFFF),
    labelNormal: Color(0xFFF7F7F7),
    labelNeutral: Color(0xE0C2C4C8),
    labelAlternative: Color(0x9CAEB0B6),
    labelAssistive: Color(0x47AEB0B6),
    labelDisable: Color(0x2998999B),
    bgNormal: Color(0xFF1B1C1E),
    bgAlternative: Color(0xFF0F0F10),
    bgElevated: Color(0xFF212225),
    fillNormal: Color(0x38707378),
    fillStrong: Color(0x47707378),
    fillAlternative: Color(0x1F707378),
    lineNormal: Color(0x52707378),
    lineNeutral: Color(0x47707378),
    lineAlternative: Color(0x38707378),
    lineStrong: Color(0x85C2C4C8),
    statusPositive: Color(0xFF1ED45A),
    statusCautionary: Color(0xFFFFA938),
    statusNegative: Color(0xFFFF6363),
    accentViolet: Color(0xFF9E86FC),
    accentVioletBg: Color(0xFF7D5EF7),
    accentCyan: Color(0xFF00BDDE),
    accentCyanBg: Color(0xFF28D0ED),
    accentLightBlue: Color(0xFF00AEFF),
    accentLightBlueBg: Color(0xFF3DC2FF),
    accentPink: Color(0xFFFA73E3),
    accentPinkBg: Color(0xFFFA73E3),
    accentLime: Color(0xFF58CF04),
    accentLimeBg: Color(0xFF6BE016),
  );
}
