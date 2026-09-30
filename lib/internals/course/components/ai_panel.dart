import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../shared/components/ds_misc.dart';
import '../../shared/theme/app_tokens.dart';
import '../../shared/theme/theme_mode_store.dart';
import '../models/lesson.dart';
import '../models/resource.dart';
import 'questions_tab.dart';
import 'summary_tab.dart';

enum AiTab { summary, questions }

/// Tabbed AI summary/questions panel for a lesson.
class AiPanel extends ConsumerWidget {
  const AiPanel({
    super.key,
    required this.lesson,
    required this.tab,
    required this.onTab,
    required this.revealed,
    required this.onReveal,
  });

  final Lesson lesson;
  final AiTab tab;
  final ValueChanged<AiTab> onTab;
  final Set<String> revealed;
  final ValueChanged<String> onReveal;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = ref.watch(appColorsProvider);
    final processing = lesson.resources.any((r) => r.status == ResourceStatus.processing);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        DSTabBar<AiTab>(
          items: const [(AiTab.summary, 'Summary'), (AiTab.questions, 'Questions')],
          value: tab,
          onChanged: onTab,
        ),
        if (processing)
          Container(
            margin: const EdgeInsets.only(top: 12),
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            decoration: BoxDecoration(
              color: colors.fillAlternative,
              borderRadius: BorderRadius.circular(AppRadius.r8),
            ),
            child: Row(
              children: [
                const DSLoading(size: 14),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Regenerating as remaining resources finish processing.',
                    style: dsText(weight: FontWeight.w500, size: 12.5, color: colors.labelAlternative),
                  ),
                ),
              ],
            ),
          ),
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(vertical: 14),
            child: tab == AiTab.summary
                ? SummaryTab(lesson: lesson, colors: colors)
                : QuestionsTab(
                    lesson: lesson,
                    colors: colors,
                    revealed: revealed,
                    onReveal: onReveal,
                  ),
          ),
        ),
      ],
    );
  }
}
