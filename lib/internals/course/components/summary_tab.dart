import 'package:flutter/material.dart';

import '../../shared/theme/app_colors.dart';
import '../../shared/theme/app_tokens.dart';
import '../models/lesson.dart';
import 'summary_block_widget.dart';

/// The AI summary tab in [AiPanel]: a list of [SummaryBlockWidget]s, or an
/// empty-state message before any resource has been summarized.
class SummaryTab extends StatelessWidget {
  const SummaryTab({super.key, required this.lesson, required this.colors});

  final Lesson lesson;
  final AppColors colors;

  @override
  Widget build(BuildContext context) {
    if (lesson.summary.isEmpty) {
      return Text(
        'No summary yet — upload a resource to generate one.',
        style: dsText(weight: FontWeight.w500, size: 14, color: colors.labelAssistive),
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final block in lesson.summary) SummaryBlockWidget(block: block, colors: colors),
      ],
    );
  }
}
