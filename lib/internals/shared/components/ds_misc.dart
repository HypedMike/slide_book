import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../theme/app_tokens.dart';
import '../theme/theme_mode_store.dart';

/// Small rounded label — `DesignSystem.ContentBadge`.
class ContentBadge extends ConsumerWidget {
  const ContentBadge({super.key, required this.label, this.accentColor});

  final String label;
  final Color? accentColor;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = ref.watch(appColorsProvider);
    final fg = accentColor ?? colors.labelNeutral;
    final bg = accentColor != null
        ? accentColor!.withValues(alpha: 0.12)
        : colors.fillNormal;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(AppRadius.full),
      ),
      child: Text(
        label,
        style: dsText(weight: FontWeight.w600, size: 12, color: fg),
      ),
    );
  }
}

/// A tappable row with a leading icon/widget, title, optional caption and
/// chevron — `DesignSystem.ListCell`.
class DSListCell extends ConsumerWidget {
  const DSListCell({
    super.key,
    required this.title,
    this.caption,
    this.leading,
    this.leadingIcon,
    this.leadingIconColor,
    this.trailing,
    this.chevron = false,
    this.selected = false,
    this.onTap,
    this.dense = false,
  });

  final String title;
  final String? caption;
  final Widget? leading;
  final IconData? leadingIcon;
  final Color? leadingIconColor;
  final Widget? trailing;
  final bool chevron;
  final bool selected;
  final VoidCallback? onTap;
  final bool dense;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = ref.watch(appColorsProvider);
    return Material(
      color: selected ? colors.fillNormal : Colors.transparent,
      borderRadius: BorderRadius.circular(AppRadius.r10),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadius.r10),
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: dense ? 8 : 12,
            vertical: dense ? 8 : 12,
          ),
          child: Row(
            children: [
              if (leadingIcon != null) ...[
                Icon(leadingIcon, size: 18, color: leadingIconColor ?? colors.labelAlternative),
                const SizedBox(width: 10),
              ] else if (leading != null) ...[
                leading!,
                const SizedBox(width: 10),
              ],
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      title,
                      overflow: TextOverflow.ellipsis,
                      style: dsText(
                        weight: FontWeight.w600,
                        size: dense ? 13 : 14,
                        color: onTap == null
                            ? colors.labelAssistive
                            : colors.labelStrong,
                      ),
                    ),
                    if (caption != null)
                      Padding(
                        padding: const EdgeInsets.only(top: 2),
                        child: Text(
                          caption!,
                          overflow: TextOverflow.ellipsis,
                          style: dsText(
                            weight: FontWeight.w500,
                            size: 12.5,
                            color: colors.labelAssistive,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              ?trailing,
              if (chevron) ...[
                const SizedBox(width: 6),
                Icon(
                  Icons.chevron_right,
                  size: 16,
                  color: colors.labelAssistive,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// A row of mutually-exclusive pill options — `DesignSystem.SegmentedControl`
/// and (used single-underline style) `DesignSystem.Tab`.
class DSSegmentedControl<T> extends ConsumerWidget {
  const DSSegmentedControl({
    super.key,
    required this.items,
    required this.value,
    required this.onChanged,
  });

  final List<(T value, String label)> items;
  final T value;
  final ValueChanged<T> onChanged;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = ref.watch(appColorsProvider);
    return Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: colors.fillAlternative,
        borderRadius: BorderRadius.circular(AppRadius.r10),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final item in items)
            _Segment(
              label: item.$2,
              selected: item.$1 == value,
              onTap: () => onChanged(item.$1),
            ),
        ],
      ),
    );
  }
}

class _Segment extends ConsumerWidget {
  const _Segment({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = ref.watch(appColorsProvider);
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppRadius.r8),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: selected ? colors.bgNormal : Colors.transparent,
          borderRadius: BorderRadius.circular(AppRadius.r8),
          boxShadow: selected ? AppShadows.field : null,
        ),
        child: Text(
          label,
          style: dsText(
            weight: FontWeight.w600,
            size: 12.5,
            color: selected ? colors.labelStrong : colors.labelAlternative,
          ),
        ),
      ),
    );
  }
}

/// Underlined tab bar — `DesignSystem.Tab`.
class DSTabBar<T> extends ConsumerWidget {
  const DSTabBar({
    super.key,
    required this.items,
    required this.value,
    required this.onChanged,
  });

  final List<(T value, String label)> items;
  final T value;
  final ValueChanged<T> onChanged;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = ref.watch(appColorsProvider);
    return Row(
      children: [
        for (final item in items)
          Padding(
            padding: const EdgeInsets.only(right: 20),
            child: InkWell(
              onTap: () => onChanged(item.$1),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 10),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      item.$2,
                      style: dsText(
                        weight: FontWeight.w600,
                        size: 14,
                        color: item.$1 == value
                            ? colors.labelStrong
                            : colors.labelAlternative,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Container(
                      height: 2,
                      width: 20,
                      color: item.$1 == value
                          ? colors.primaryNormal
                          : Colors.transparent,
                    ),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }
}

/// Shimmering placeholder bar — `DesignSystem.Skeleton`.
class DSSkeleton extends ConsumerStatefulWidget {
  const DSSkeleton({super.key, this.widthFraction = 1, this.height = 14});

  final double widthFraction;
  final double height;

  @override
  ConsumerState<DSSkeleton> createState() => _DSSkeletonState();
}

class _DSSkeletonState extends ConsumerState<DSSkeleton>
    with SingleTickerProviderStateMixin {
  late final _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1200),
  )..repeat(reverse: true);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = ref.watch(appColorsProvider);
    return FractionallySizedBox(
      widthFactor: widget.widthFraction,
      alignment: Alignment.centerLeft,
      child: FadeTransition(
        opacity: Tween(begin: 1.0, end: 0.45).animate(_controller),
        child: Container(
          height: widget.height,
          decoration: BoxDecoration(
            color: colors.fillNormal,
            borderRadius: BorderRadius.circular(AppRadius.r6),
          ),
        ),
      ),
    );
  }
}

/// Circular user avatar — `DesignSystem.Avatar`.
class DSAvatar extends ConsumerWidget {
  const DSAvatar({super.key, this.size = 32});

  final double size;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = ref.watch(appColorsProvider);
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(color: colors.fillNormal, shape: BoxShape.circle),
      child: Icon(Icons.person, size: size * 0.6, color: colors.labelAlternative),
    );
  }
}

/// Small spinner — `DesignSystem.Loading`.
class DSLoading extends ConsumerWidget {
  const DSLoading({super.key, this.size = 14});

  final double size;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = ref.watch(appColorsProvider);
    return SizedBox(
      width: size,
      height: size,
      child: CircularProgressIndicator(
        strokeWidth: 2,
        color: colors.labelAlternative,
      ),
    );
  }
}

/// Radio dot — `DesignSystem.Radio`.
class DSRadioDot extends ConsumerWidget {
  const DSRadioDot({super.key, required this.checked});

  final bool checked;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = ref.watch(appColorsProvider);
    return Container(
      width: 18,
      height: 18,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(
          color: checked ? colors.primaryNormal : colors.lineStrong,
          width: 1.5,
        ),
      ),
      child: checked
          ? Center(
              child: Container(
                width: 9,
                height: 9,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: colors.primaryNormal,
                ),
              ),
            )
          : null,
    );
  }
}

/// Hairline divider styled with the theme's neutral line color.
class DSDivider extends ConsumerWidget {
  const DSDivider({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = ref.watch(appColorsProvider);
    return Divider(height: 1, thickness: 1, color: colors.lineNeutral);
  }
}
