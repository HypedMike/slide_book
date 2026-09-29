import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../shared/components/ds_buttons.dart';
import '../../shared/components/ds_inputs.dart';
import '../../shared/theme/app_tokens.dart';
import '../../shared/theme/theme_mode_store.dart';
import '../models/course.dart';
import '../stores/course_store.dart';

/// Dialog for creating a new course, opened from the sidebar and the
/// "Your courses" grid.
class NewCourseDialog extends ConsumerStatefulWidget {
  const NewCourseDialog({super.key});

  @override
  ConsumerState<NewCourseDialog> createState() => _NewCourseDialogState();
}

class _NewCourseDialogState extends ConsumerState<NewCourseDialog> {
  final _name = TextEditingController();
  final _code = TextEditingController();
  final _instructor = TextEditingController();
  bool _saving = false;

  @override
  void dispose() {
    _name.dispose();
    _code.dispose();
    _instructor.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final name = _name.text.trim();
    if (name.isEmpty || _saving) return;
    setState(() => _saving = true);

    final course = Course.create(
      name,
      code: _code.text.trim().isEmpty ? null : _code.text.trim(),
      instructor: _instructor.text.trim().isEmpty
          ? null
          : _instructor.text.trim(),
    );
    await ref.read(courseStoreProvider.notifier).addCourse(course);
    if (mounted) Navigator.of(context).pop();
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
                'New course',
                style: dsText(
                  weight: FontWeight.w700,
                  size: 18,
                  color: colors.labelStrong,
                ),
              ),
              const SizedBox(height: 18),
              DSTextField(
                label: 'Name',
                hint: 'e.g. Advanced Programming',
                controller: _name,
              ),
              const SizedBox(height: 14),
              DSTextField(
                label: 'Code (optional)',
                hint: 'e.g. CS 344',
                controller: _code,
              ),
              const SizedBox(height: 14),
              DSTextField(
                label: 'Instructor (optional)',
                hint: 'e.g. Prof. Elena Marsh',
                controller: _instructor,
              ),
              const SizedBox(height: 22),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  DSTextButton(
                    label: 'Cancel',
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                  const SizedBox(width: 16),
                  DSButton(
                    label: 'Create',
                    onPressed: _saving ? null : _submit,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
