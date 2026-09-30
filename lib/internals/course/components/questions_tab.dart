import 'package:flutter/material.dart';

import '../../shared/components/ds_html_view.dart';
import '../../shared/theme/app_colors.dart';
import '../../shared/theme/app_tokens.dart';
import '../elaboration_html.dart';
import '../models/resource.dart';

/// The Questions tab in [ResourceWorkspacePanel]: the interactive exercises of the
/// selected resource's lesson, grouped by section, or an empty-state
/// message.
class QuestionsTab extends StatelessWidget {
  const QuestionsTab({super.key, required this.resource, required this.colors});

  final Resource resource;
  final AppColors colors;

  @override
  Widget build(BuildContext context) {
    final elaboration = resource.elaboration;
    if (elaboration == null || !ElaborationHtml.hasExercises(elaboration)) {
      return Text(
        resource.status == ResourceStatus.processing
            ? 'Exercises will appear here as sections are written.'
            : 'No exercises for this resource yet.',
        style: dsText(
          weight: FontWeight.w500,
          size: 14,
          color: colors.labelAssistive,
        ),
      );
    }
    return DSHtmlView(html: ElaborationHtml.exercises(elaboration, colors));
  }
}
