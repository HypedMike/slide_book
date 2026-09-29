import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../theme/app_tokens.dart';
import '../theme/theme_mode_store.dart';

/// Text input, optionally with a leading icon and a label above it —
/// `DesignSystem.TextField`.
class DSTextField extends ConsumerWidget {
  const DSTextField({
    super.key,
    this.label,
    this.hint,
    this.leadingIcon,
    this.controller,
    this.obscure = false,
    this.trailing,
  });

  final String? label;
  final String? hint;
  final IconData? leadingIcon;
  final TextEditingController? controller;
  final bool obscure;
  final Widget? trailing;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = ref.watch(appColorsProvider);
    final field = SizedBox(
      height: 36,
      child: TextField(
        controller: controller,
        obscureText: obscure,
        style: dsText(
          weight: FontWeight.w500,
          size: 14,
          color: colors.labelNormal,
        ),
        decoration: InputDecoration(
          isDense: true,
          hintText: hint,
          hintStyle: dsText(
            weight: FontWeight.w500,
            size: 14,
            color: colors.labelAssistive,
          ),
          prefixIcon: leadingIcon == null
              ? null
              : Icon(leadingIcon, size: 18, color: colors.labelAssistive),
          prefixIconConstraints: const BoxConstraints(minWidth: 36),
          suffixIcon: trailing,
          filled: true,
          fillColor: colors.bgNormal,
          contentPadding: const EdgeInsets.symmetric(horizontal: 20),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(AppRadius.r10),
            borderSide: BorderSide(color: colors.lineNormal),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(AppRadius.r10),
            borderSide: BorderSide(color: colors.lineNormal),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(AppRadius.r10),
            borderSide: BorderSide(color: colors.primaryNormal),
          ),
        ),
      ),
    );
    if (label == null) return field;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label!,
          style: dsText(
            weight: FontWeight.w600,
            size: 13,
            color: colors.labelNeutral,
          ),
        ),
        const SizedBox(height: 6),
        field,
      ],
    );
  }
}

/// Labelled dropdown — `DesignSystem.Select`.
class DSSelect extends ConsumerWidget {
  const DSSelect({
    super.key,
    required this.label,
    required this.value,
    required this.options,
    this.onChanged,
  });

  final String label;
  final String value;
  final List<String> options;
  final ValueChanged<String>? onChanged;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = ref.watch(appColorsProvider);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: dsText(
            weight: FontWeight.w600,
            size: 13,
            color: colors.labelNeutral,
          ),
        ),
        const SizedBox(height: 6),
        Container(
          height: 36,
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(
            color: colors.bgNormal,
            borderRadius: BorderRadius.circular(AppRadius.r10),
            border: Border.all(color: colors.lineNormal),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              value: value,
              isExpanded: true,
              icon: Icon(
                Icons.keyboard_arrow_down,
                size: 18,
                color: colors.labelAssistive,
              ),
              style: dsText(
                weight: FontWeight.w500,
                size: 14,
                color: colors.labelNormal,
              ),
              dropdownColor: colors.bgElevated,
              items: [
                for (final o in options)
                  DropdownMenuItem(value: o, child: Text(o)),
              ],
              onChanged: onChanged == null
                  ? null
                  : (v) {
                      if (v != null) onChanged!(v);
                    },
            ),
          ),
        ),
      ],
    );
  }
}
