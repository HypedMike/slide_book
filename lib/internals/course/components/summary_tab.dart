import 'package:flutter/material.dart';

import '../../shared/components/ds_html_view.dart';
import '../../shared/theme/app_colors.dart';
import '../../shared/theme/app_tokens.dart';
import '../elaboration_html.dart';
import '../models/resource.dart';

/// The Summary tab in [ResourceWorkspacePanel]: the selected resource's lesson (sections,
/// explanations and visualizations), or an empty-state message.
class SummaryTab extends StatelessWidget {
  const SummaryTab({super.key, required this.resource, required this.colors});

  final Resource resource;
  final AppColors colors;

  @override
  Widget build(BuildContext context) {
    final elaboration = resource.elaboration;
    if (elaboration == null) {
      return Text(
        resource.status == ResourceStatus.processing
            ? 'Planning the lesson…'
            : 'No lesson for this resource yet.',
        style: dsText(
          weight: FontWeight.w500,
          size: 14,
          color: colors.labelAssistive,
        ),
      );
    }
    return DSHtmlView(html: ElaborationHtml.summary(elaboration, colors));
  }
}
