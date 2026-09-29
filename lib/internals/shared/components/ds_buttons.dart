import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../theme/app_tokens.dart';
import '../theme/theme_mode_store.dart';

enum DSButtonSize { small, medium }

/// Filled primary action button — `DesignSystem.Button`.
class DSButton extends ConsumerWidget {
  const DSButton({
    super.key,
    required this.label,
    this.onPressed,
    this.leadingIcon,
    this.size = DSButtonSize.medium,
    this.outlined = false,
    this.color,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? leadingIcon;
  final DSButtonSize size;
  final bool outlined;

  /// Overrides the button's accent color (background when filled, border
  /// and label when outlined). Defaults to [AppColors.primaryNormal].
  final Color? color;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = ref.watch(appColorsProvider);
    final accent = color ?? colors.primaryNormal;
    final height = size == DSButtonSize.small ? 32.0 : 40.0;
    final textStyle = dsText(
      weight: FontWeight.w600,
      size: size == DSButtonSize.small ? 13 : 14,
      color: outlined ? (color ?? colors.labelNormal) : Colors.white,
    );

    return SizedBox(
      height: height,
      child: ElevatedButton.icon(
        onPressed: onPressed,
        icon: leadingIcon == null
            ? const SizedBox.shrink()
            : Icon(leadingIcon, size: 16, color: textStyle.color),
        label: Text(label, style: textStyle),
        style: ElevatedButton.styleFrom(
          backgroundColor: outlined ? Colors.transparent : accent,
          foregroundColor: outlined ? (color ?? colors.labelNormal) : Colors.white,
          disabledBackgroundColor: colors.fillNormal,
          elevation: 0,
          padding: EdgeInsets.symmetric(
            horizontal: size == DSButtonSize.small ? 12 : 16,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.r10),
            side: BorderSide(color: outlined ? (color ?? colors.lineNormal) : Colors.transparent),
          ),
        ),
      ),
    );
  }
}

/// Ghost text button — `DesignSystem.TextButton`.
class DSTextButton extends ConsumerWidget {
  const DSTextButton({
    super.key,
    required this.label,
    this.onPressed,
    this.leadingIcon,
    this.small = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? leadingIcon;
  final bool small;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = ref.watch(appColorsProvider);
    return TextButton.icon(
      onPressed: onPressed,
      icon: leadingIcon == null
          ? const SizedBox.shrink()
          : Icon(leadingIcon, size: small ? 13 : 15, color: colors.primaryNormal),
      label: Text(
        label,
        style: dsText(
          weight: FontWeight.w600,
          size: small ? 12 : 13,
          color: colors.primaryNormal,
        ),
      ),
      style: TextButton.styleFrom(
        padding: EdgeInsets.zero,
        minimumSize: Size.zero,
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
      ),
    );
  }
}

/// Icon-only ghost button — `DesignSystem.IconButton`.
class DSIconButton extends ConsumerWidget {
  const DSIconButton({
    super.key,
    required this.icon,
    this.onPressed,
    this.size = 24,
    this.iconSize,
  });

  final IconData icon;
  final VoidCallback? onPressed;
  final double size;
  final double? iconSize;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = ref.watch(appColorsProvider);
    return SizedBox(
      width: size,
      height: size,
      child: IconButton(
        padding: EdgeInsets.zero,
        onPressed: onPressed,
        icon: Icon(
          icon,
          size: iconSize ?? size * 0.75,
          color: colors.labelAlternative,
        ),
        style: IconButton.styleFrom(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.r8),
          ),
        ),
      ),
    );
  }
}
