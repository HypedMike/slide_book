import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../shared/components/ds_buttons.dart';
import '../../shared/components/ds_inputs.dart';
import '../../shared/theme/app_tokens.dart';
import '../../shared/theme/theme_mode_store.dart';
import '../models/course.dart';
import '../models/lesson.dart';
import '../stores/course_store.dart';
import '../stores/lesson_store.dart';

/// Dialog to create a new [Lesson] within [course].
class NewLessonDialog extends ConsumerStatefulWidget {
  const NewLessonDialog({super.key, required this.course});

  final Course course;

  @override
  ConsumerState<NewLessonDialog> createState() => _NewLessonDialogState();
}

class _NewLessonDialogState extends ConsumerState<NewLessonDialog> {
  final _name = TextEditingController();
  bool _saving = false;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final name = _name.text.trim();
    if (name.isEmpty || _saving) return;
    setState(() => _saving = true);

    final course = widget.course;
    await ref
        .read(lessonStoreProvider.notifier)
        .addLesson(Lesson.create(course.id, name));
    final updated = Course(
      course.id,
      course.name,
      course.createdAt,
      DateTime.now(),
      code: course.code,
      instructor: course.instructor,
    );
    await ref.read(courseStoreProvider.notifier).saveCourse(updated);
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
                'New lesson',
                style: dsText(
                  weight: FontWeight.w700,
                  size: 18,
                  color: colors.labelStrong,
                ),
              ),
              const SizedBox(height: 18),
              DSTextField(
                label: 'Name',
                hint: 'e.g. Lexing & Tokenization',
                controller: _name,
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
