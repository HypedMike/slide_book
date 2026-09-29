import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../shared/components/ds_buttons.dart';
import '../../shared/components/ds_inputs.dart';
import '../../shared/components/ds_misc.dart';
import '../../shared/state/navigation_store.dart';
import '../../shared/theme/app_tokens.dart';
import '../../shared/theme/theme_mode_store.dart';
import '../course_colors.dart';
import '../date_format.dart';
import '../models/course.dart';
import '../models/lesson.dart';
import '../stores/course_store.dart';
import '../stores/lesson_store.dart';

/// A single course's lesson list — `isCourse` in the design.
class CourseDetailView extends ConsumerWidget {
  const CourseDetailView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = ref.watch(appColorsProvider);
    final course = ref.watch(selectedCourseProvider);
    if (course == null) return const SizedBox.shrink();

    final (accent, _) = courseAccent(course, colors);
    final lessons = ref.watch(lessonsForCourseProvider(course.id));

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(32, 28, 32, 40),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 900),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 10,
                  height: 10,
                  decoration: BoxDecoration(shape: BoxShape.circle, color: accent),
                ),
                if (course.subtitle != null) ...[
                  const SizedBox(width: 10),
                  Text(
                    course.subtitle!,
                    style: dsText(
                      weight: FontWeight.w600,
                      size: 13,
                      color: colors.labelAlternative,
                    ),
                  ),
                ],
              ],
            ),
            const SizedBox(height: 6),
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(
                  child: Text(
                    course.name,
                    style: dsText(
                      weight: FontWeight.w700,
                      size: 28,
                      height: 1.3,
                      trackingEm: -0.024,
                      color: colors.labelStrong,
                    ),
                  ),
                ),
                DSButton(
                  label: 'New lesson',
                  leadingIcon: Icons.add,
                  onPressed: () => showDialog<void>(
                    context: context,
                    builder: (_) => _NewLessonDialog(course: course),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 22),
            if (lessons.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 24),
                child: Text(
                  'No lessons added for this course yet.',
                  style: dsText(
                    weight: FontWeight.w500,
                    size: 14,
                    color: colors.labelAlternative,
                  ),
                ),
              )
            else
              Column(
                children: [
                  for (var i = 0; i < lessons.length; i++) ...[
                    Builder(
                      builder: (context) {
                        final lesson = lessons[i];
                        final ready = lesson.hasReadyResource;
                        return DSListCell(
                          title: '${i + 1}. ${lesson.name}',
                          caption: ready
                              ? '${formatShortDate(lesson.date)} · ${lesson.resources.length} resources · Summary ready'
                              : '${formatShortDate(lesson.date)} · No resources yet',
                          leadingIcon: ready ? Icons.check_circle : Icons.schedule,
                          leadingIconColor:
                              ready ? colors.statusPositive : colors.labelAssistive,
                          chevron: true,
                          onTap: ready
                              ? () {
                                  ref
                                      .read(selectedLessonStoreProvider.notifier)
                                      .select(lesson.id);
                                  ref
                                      .read(navigationStoreProvider.notifier)
                                      .goLesson();
                                }
                              : null,
                        );
                      },
                    ),
                    if (i != lessons.length - 1) const DSDivider(),
                  ],
                ],
              ),
          ],
        ),
      ),
    );
  }
}

class _NewLessonDialog extends ConsumerStatefulWidget {
  const _NewLessonDialog({required this.course});

  final Course course;

  @override
  ConsumerState<_NewLessonDialog> createState() => _NewLessonDialogState();
}

class _NewLessonDialogState extends ConsumerState<_NewLessonDialog> {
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
