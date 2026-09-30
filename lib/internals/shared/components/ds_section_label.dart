import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../theme/app_tokens.dart';
import '../theme/theme_mode_store.dart';

/// Small heading used to group a section of related fields —
/// `DesignSystem.SectionLabel`.
class DSSectionLabel extends ConsumerWidget {
  const DSSectionLabel(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = ref.watch(appColorsProvider);
    return Text(
      text,
      style: dsText(weight: FontWeight.w600, size: 15, height: 1.3, color: colors.labelStrong),
    );
  }
}
