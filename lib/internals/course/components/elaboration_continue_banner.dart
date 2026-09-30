import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../shared/components/ds_buttons.dart';
import '../../shared/theme/app_tokens.dart';
import '../../shared/theme/theme_mode_store.dart';
import '../models/resource.dart';

/// Shown when a resource's elaboration was stopped or failed: why, and a
/// Continue button that generates only what is missing.
class ElaborationContinueBanner extends ConsumerWidget {
  const ElaborationContinueBanner({
    super.key,
    required this.resource,
    required this.onContinue,
  });

  final Resource resource;
  final VoidCallback onContinue;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = ref.watch(appColorsProvider);
    final failed = resource.status == ResourceStatus.error;
    final elaboration = resource.elaboration;
    final done = elaboration == null
        ? 'The lesson plan hasn’t been made yet.'
        : '${elaboration.generatedCount} of ${elaboration.sections.length} sections written.';
    final message = failed
        ? '${resource.error ?? 'Something went wrong.'} $done'
        : 'Stopped. $done';

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: colors.fillAlternative,
        borderRadius: BorderRadius.circular(AppRadius.r8),
      ),
      child: Row(
        children: [
          Icon(
            failed ? Icons.error_outline : Icons.pause_circle_outline,
            size: 16,
            color: failed ? colors.statusNegative : colors.labelAlternative,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              message,
              style: dsText(weight: FontWeight.w500, size: 12.5, color: colors.labelNormal),
            ),
          ),
          const SizedBox(width: 8),
          DSButton(
            label: 'Continue',
            leadingIcon: Icons.play_arrow,
            size: DSButtonSize.small,
            onPressed: onContinue,
          ),
        ],
      ),
    );
  }
}
