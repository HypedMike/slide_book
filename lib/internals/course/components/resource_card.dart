import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../shared/components/ds_buttons.dart';
import '../../shared/components/ds_misc.dart';
import '../../shared/theme/app_tokens.dart';
import '../../shared/theme/theme_mode_store.dart';
import '../models/resource.dart';

/// A single resource row in the lesson's resources list.
class ResourceCard extends ConsumerWidget {
  const ResourceCard({
    super.key,
    required this.resource,
    this.selected = false,
    this.onTap,
    this.onContinue,
  });

  final Resource resource;
  final bool selected;
  final VoidCallback? onTap;

  /// Resumes a stopped or failed elaboration.
  final VoidCallback? onContinue;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = ref.watch(appColorsProvider);
    final (label, color) = switch (resource.status) {
      ResourceStatus.ready => ('Ready', colors.statusPositive),
      ResourceStatus.processing => ('Generating lesson…', colors.labelAlternative),
      ResourceStatus.stopped => ('Stopped', colors.labelAlternative),
      ResourceStatus.error => ('Failed', colors.statusNegative),
    };

    return Material(
      color: selected ? colors.fillNormal : Colors.transparent,
      borderRadius: BorderRadius.circular(AppRadius.r10),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadius.r10),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          decoration: BoxDecoration(
            border: Border.all(color: selected ? colors.primaryNormal : colors.lineNeutral),
            borderRadius: BorderRadius.circular(AppRadius.r10),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.only(top: 1),
                child: Icon(
                  resource.type == ResourceType.link ? Icons.link : Icons.description_outlined,
                  size: 18,
                  color: colors.labelAlternative,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      resource.name,
                      overflow: TextOverflow.ellipsis,
                      style: dsText(weight: FontWeight.w600, size: 13, color: colors.labelStrong),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        if (resource.status == ResourceStatus.processing) ...[
                          const DSLoading(size: 13),
                          const SizedBox(width: 6),
                        ],
                        Text(label, style: dsText(weight: FontWeight.w600, size: 12, color: color)),
                        if (resource.canContinue) ...[
                          const SizedBox(width: 6),
                          DSTextButton(label: 'Continue', small: true, onPressed: onContinue),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
