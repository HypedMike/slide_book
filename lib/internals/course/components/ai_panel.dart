import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../shared/components/ds_misc.dart';
import '../../shared/theme/app_tokens.dart';
import '../../shared/theme/theme_mode_store.dart';
import '../models/lesson.dart';
import '../models/resource.dart';
import '../stores/elaboration_store.dart';
import 'elaboration_continue_banner.dart';
import 'elaboration_progress_bar.dart';
import 'questions_tab.dart';
import 'summary_tab.dart';

enum AiTab { summary, questions }

/// Tabbed AI summary/questions panel for the selected resource of a
/// lesson, with the progress (and Stop/Continue controls) of its
/// elaboration.
class AiPanel extends ConsumerWidget {
  const AiPanel({
    super.key,
    required this.lesson,
    required this.resource,
    required this.tab,
    required this.onTab,
  });

  final Lesson lesson;

  /// The selected resource, `null` when none is.
  final Resource? resource;
  final AiTab tab;
  final ValueChanged<AiTab> onTab;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = ref.watch(appColorsProvider);
    final resource = this.resource;
    final progress = resource == null
        ? null
        : ref.watch(elaborationStoreProvider.select((runs) => runs[resource.id]));
    final store = ref.read(elaborationStoreProvider.notifier);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        DSTabBar<AiTab>(
          items: const [(AiTab.summary, 'Summary'), (AiTab.questions, 'Questions')],
          value: tab,
          onChanged: onTab,
        ),
        if (progress != null) ...[
          const SizedBox(height: 12),
          ElaborationProgressBar(
            progress: progress,
            onStop: () => store.stop(resource!.id),
          ),
        ] else if (resource != null && resource.canContinue) ...[
          const SizedBox(height: 12),
          ElaborationContinueBanner(
            resource: resource,
            onContinue: () => store.start(lesson, resource),
          ),
        ],
        const SizedBox(height: 14),
        Expanded(
          child: resource == null
              ? Text(
                  lesson.resources.isEmpty
                      ? 'Upload a resource to generate a lesson from it.'
                      : 'Select a resource to see its lesson.',
                  style: dsText(weight: FontWeight.w500, size: 14, color: colors.labelAssistive),
                )
              : tab == AiTab.summary
              ? SummaryTab(resource: resource, colors: colors)
              : QuestionsTab(resource: resource, colors: colors),
        ),
      ],
    );
  }
}
