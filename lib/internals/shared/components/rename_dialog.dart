import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../theme/app_tokens.dart';
import '../theme/theme_mode_store.dart';
import 'ds_buttons.dart';
import 'ds_inputs.dart';

/// Prompts for a new name, prefilled with [initialName]. Returns the
/// trimmed name, or `null` if cancelled or left empty.
Future<String?> showRenameDialog(
  BuildContext context, {
  required String title,
  required String initialName,
}) {
  return showDialog<String>(
    context: context,
    builder: (_) => _RenameDialog(title: title, initialName: initialName),
  );
}

class _RenameDialog extends ConsumerStatefulWidget {
  const _RenameDialog({required this.title, required this.initialName});

  final String title;
  final String initialName;

  @override
  ConsumerState<_RenameDialog> createState() => _RenameDialogState();
}

class _RenameDialogState extends ConsumerState<_RenameDialog> {
  late final _name = TextEditingController(text: widget.initialName);

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  void _submit() {
    final name = _name.text.trim();
    if (name.isEmpty) return;
    Navigator.of(context).pop(name);
  }

  @override
  Widget build(BuildContext context) {
    final colors = ref.watch(appColorsProvider);
    return Dialog(
      backgroundColor: colors.bgElevated,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.r16),
      ),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 380),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                widget.title,
                style: dsText(
                  weight: FontWeight.w700,
                  size: 18,
                  color: colors.labelStrong,
                ),
              ),
              const SizedBox(height: 18),
              DSTextField(label: 'Name', controller: _name),
              const SizedBox(height: 22),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  DSTextButton(
                    label: 'Cancel',
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                  const SizedBox(width: 16),
                  DSButton(label: 'Save', onPressed: _submit),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
