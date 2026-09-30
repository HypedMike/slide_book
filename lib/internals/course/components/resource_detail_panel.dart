import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../shared/theme/app_tokens.dart';
import '../../shared/theme/theme_mode_store.dart';
import '../models/resource.dart';
import 'resource_preview.dart';

/// The right-hand panel showing the selected resource itself (PDF, image
/// or link). The AI's lesson on it is shown in `AiPanel`.
class ResourceDetailPanel extends ConsumerWidget {
  const ResourceDetailPanel({super.key, required this.resource});

  final Resource? resource;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = ref.watch(appColorsProvider);
    final resource = this.resource;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Preview',
          style: dsText(weight: FontWeight.w600, size: 13, color: colors.labelStrong),
        ),
        const SizedBox(height: 8),
        Expanded(
          child: resource == null
              ? Center(
                  child: Text(
                    'Select a resource to preview it here.',
                    textAlign: TextAlign.center,
                    style: dsText(weight: FontWeight.w500, size: 13, color: colors.labelAssistive),
                  ),
                )
              : ResourcePreview(resource: resource),
        ),
      ],
    );
  }
}
