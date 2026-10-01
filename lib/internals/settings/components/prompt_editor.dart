import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../ai/models/prompt_kind.dart';
import '../../shared/components/ds_buttons.dart';
import '../../shared/components/ds_misc.dart';
import '../../shared/theme/app_tokens.dart';
import '../../shared/theme/theme_mode_store.dart';

/// Multi-line editor for one AI prompt: shows whether it differs from
/// [defaultText], which `{{placeholders}}` it understands, and lets the user
/// reset it.
class PromptEditor extends ConsumerWidget {
  const PromptEditor({
    super.key,
    required this.kind,
    required this.controller,
    required this.defaultText,
  });

  final PromptKind kind;
  final TextEditingController controller;
  final String defaultText;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = ref.watch(appColorsProvider);
    final border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(AppRadius.r10),
      borderSide: BorderSide(color: colors.lineNormal),
    );

    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final isDefault = controller.text.trim() == defaultText.trim();
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    kind.label,
                    style: dsText(weight: FontWeight.w600, size: 13, color: colors.labelNeutral),
                  ),
                ),
                ContentBadge(
                  label: isDefault ? 'Default' : 'Customized',
                  accentColor: isDefault ? null : colors.primaryNormal,
                ),
                const SizedBox(width: 8),
                DSButton(
                  label: 'Reset',
                  size: DSButtonSize.small,
                  outlined: true,
                  onPressed: isDefault ? null : () => controller.text = defaultText,
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              kind.description,
              style: dsText(weight: FontWeight.w500, size: 12, color: colors.labelAssistive),
            ),
            const SizedBox(height: 6),
            TextField(
              controller: controller,
              minLines: 5,
              maxLines: 14,
              style: dsText(weight: FontWeight.w500, size: 13, color: colors.labelNormal)
                  .copyWith(fontFamily: 'monospace'),
              decoration: InputDecoration(
                isDense: true,
                filled: true,
                fillColor: colors.bgNormal,
                contentPadding: const EdgeInsets.all(14),
                border: border,
                enabledBorder: border,
                focusedBorder: border.copyWith(
                  borderSide: BorderSide(color: colors.primaryNormal),
                ),
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'Placeholders: ${kind.placeholders.map((p) => '{{$p}}').join(', ')}',
              style: dsText(weight: FontWeight.w500, size: 12, color: colors.labelAssistive),
            ),
          ],
        );
      },
    );
  }
}
