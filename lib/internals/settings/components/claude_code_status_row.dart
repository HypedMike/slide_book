import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../shared/components/ds_misc.dart';
import '../../shared/theme/app_tokens.dart';
import '../../shared/theme/theme_mode_store.dart';

/// Whether the local `claude` CLI has been detected for the Claude Code
/// provider — parameterizes [ClaudeCodeStatusRow] only.
enum ClaudeCodeStatus { checking, available, notFound }

/// Install-check result for the Claude Code provider, shown under the
/// provider picker in place of an API key field.
class ClaudeCodeStatusRow extends ConsumerWidget {
  const ClaudeCodeStatusRow({super.key, required this.status});

  final ClaudeCodeStatus status;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = ref.watch(appColorsProvider);
    final (label, accent) = switch (status) {
      ClaudeCodeStatus.checking => ('Checking for the claude CLI…', null),
      ClaudeCodeStatus.available => ('claude CLI found', colors.statusPositive),
      ClaudeCodeStatus.notFound => ('claude CLI not found', colors.statusNegative),
    };

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ContentBadge(label: label, accentColor: accent),
        if (status == ClaudeCodeStatus.notFound) ...[
          const SizedBox(height: 8),
          Text(
            'Install Claude Code and sign in, then make sure `claude` is on '
            'your PATH. See https://code.claude.com/docs/en/headless.',
            style: dsText(weight: FontWeight.w500, size: 12, color: colors.labelAssistive),
          ),
        ],
      ],
    );
  }
}
