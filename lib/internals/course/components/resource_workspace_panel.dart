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
import 'resource_preview.dart';
import 'summary_tab.dart';

enum ResourceTab { summary, questions, preview }

/// Tabbed panel for the selected resource of a lesson: the AI summary and
/// questions, plus the resource's own preview, with the progress (and
/// Stop/Continue controls) of its elaboration.
class ResourceWorkspacePanel extends ConsumerWidget {
  const ResourceWorkspacePanel({
    super.key,
    required this.lesson,
    required this.resource,
    required this.tab,
    required this.onTab,
  });

  final Lesson lesson;

  /// The selected resource, `null` when none is.
  final Resource? resource;
  final ResourceTab tab;
  final ValueChanged<ResourceTab> onTab;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = ref.watch(appColorsProvider);
    final resource = this.resource;
    final progress = resource == null
        ? null
        : ref.watch(
            elaborationStoreProvider.select((runs) => runs[resource.id]),
          );
    final store = ref.read(elaborationStoreProvider.notifier);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        DSTabBar<ResourceTab>(
          items: const [
            (ResourceTab.summary, 'Summary'),
            (ResourceTab.questions, 'Questions'),
            (ResourceTab.preview, 'Preview'),
          ],
          value: tab,
          onChanged: onTab,
        ),
        if (tab == ResourceTab.preview) ...[
          // The preview is the resource itself, not its elaboration.
        ] else if (progress != null) ...[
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
                      : tab == ResourceTab.preview
                      ? 'Select a resource to preview it here.'
                      : 'Select a resource to see its lesson.',
                  style: dsText(
                    weight: FontWeight.w500,
                    size: 14,
                    color: colors.labelAssistive,
                  ),
                )
              : switch (tab) {
                  ResourceTab.summary => SummaryTab(
                    resource: resource,
                    colors: colors,
                  ),
                  ResourceTab.questions => QuestionsTab(
                    resource: resource,
                    colors: colors,
                  ),
                  ResourceTab.preview => ResourcePreview(resource: resource),
                },
        ),
      ],
    );
  }
}
