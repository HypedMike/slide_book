import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../shared/components/ds_misc.dart';
import '../../shared/theme/app_tokens.dart';
import '../../shared/theme/theme_mode_store.dart';
import '../models/resource.dart';
import 'resource_preview.dart';

enum DetailTab { resource, ai }

/// The right-hand panel opened by tapping a resource: one tab shows the
/// resource itself (PDF/image/link), the other will show the AI's
/// elaboration on it once that pipeline exists.
class ResourceDetailPanel extends ConsumerWidget {
  const ResourceDetailPanel({
    super.key,
    required this.resource,
    required this.tab,
    required this.onTab,
  });

  final Resource? resource;
  final DetailTab tab;
  final ValueChanged<DetailTab> onTab;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = ref.watch(appColorsProvider);
    final resource = this.resource;

    if (resource == null) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Preview',
            style: dsText(weight: FontWeight.w600, size: 13, color: colors.labelStrong),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: Center(
              child: Text(
                'Select a resource to preview it here.',
                textAlign: TextAlign.center,
                style: dsText(weight: FontWeight.w500, size: 13, color: colors.labelAssistive),
              ),
            ),
          ),
        ],
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        DSTabBar<DetailTab>(
          items: const [(DetailTab.resource, 'Resource'), (DetailTab.ai, 'AI')],
          value: tab,
          onChanged: onTab,
        ),
        const SizedBox(height: 12),
        Expanded(
          child: tab == DetailTab.resource
              ? ResourcePreview(resource: resource)
              : Center(
                  child: Text(
                    'AI elaboration for this resource isn’t available yet.',
                    textAlign: TextAlign.center,
                    style: dsText(weight: FontWeight.w500, size: 13, color: colors.labelAssistive),
                  ),
                ),
        ),
      ],
    );
  }
}
