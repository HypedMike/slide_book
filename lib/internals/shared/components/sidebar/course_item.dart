import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:slide_book/internals/shared/components/sidebar/lesson_item.dart';

import '../../../course/course_colors.dart';
import '../../../course/models/course.dart';
import '../../../course/models/lesson.dart';
import '../../../course/stores/course_store.dart';
import '../../../course/stores/lesson_store.dart';
import '../../state/sidebar_store.dart';
import '../../theme/app_tokens.dart';
import '../../theme/theme_mode_store.dart';
import '../confirm_delete_dialog.dart';
import '../rename_dialog.dart';

class CourseItem extends ConsumerWidget {
  const CourseItem({super.key, required this.course});

  final Course course;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = ref.watch(appColorsProvider);
    final expandedCourseId = ref.watch(expandedCourseStoreProvider);
    final selectedCourseId = ref.watch(selectedCourseStoreProvider);
    final expanded = expandedCourseId == course.id;
    final isActive = selectedCourseId == course.id;
    final (accent, _) = courseAccent(course, colors);

    return Padding(
      padding: const EdgeInsets.only(bottom: 2),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Material(
            color: Colors.transparent,
            child: InkWell(
              borderRadius: BorderRadius.circular(AppRadius.r8),
              onTap: () => ref
                  .read(expandedCourseStoreProvider.notifier)
                  .toggle(course.id),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 8),
                child: Row(
                  children: [
                    Container(
                      width: 9,
                      height: 9,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: accent,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        course.name,
                        overflow: TextOverflow.ellipsis,
                        style: dsText(
                          weight: isActive ? FontWeight.w600 : FontWeight.w500,
                          size: 13,
                          color: colors.labelNormal,
                        ),
                      ),
                    ),
                    _CourseOptionsButton(course: course),
                    Icon(
                      expanded
                          ? Icons.keyboard_arrow_down
                          : Icons.chevron_right,
                      size: 14,
                      color: colors.labelAssistive,
                    ),
                  ],
                ),
              ),
            ),
          ),
          if (expanded)
            Padding(
              padding: const EdgeInsets.only(left: 21),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (final lesson in ref.watch(lessonsForCourseProvider(course.id)))
                    LessonItem(courseId: course.id, lesson: lesson),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _CourseOptionsButton extends ConsumerWidget {
  const _CourseOptionsButton({required this.course});

  final Course course;

  Future<void> _rename(BuildContext context, WidgetRef ref) async {
    final name = await showRenameDialog(
      context,
      title: 'Rename course',
      initialName: course.name,
    );
    if (name == null) return;
    course.name = name;
    course.updatedAt = DateTime.now();
    await ref.read(courseStoreProvider.notifier).saveCourse(course);
  }

  Future<void> _addLesson(BuildContext context, WidgetRef ref) async {
    final name = await showRenameDialog(
      context,
      title: 'New lesson',
      initialName: '',
    );
    if (name == null) return;
    await ref
        .read(lessonStoreProvider.notifier)
        .addLesson(Lesson.create(course.id, name));
    course.updatedAt = DateTime.now();
    await ref.read(courseStoreProvider.notifier).saveCourse(course);
    ref.read(expandedCourseStoreProvider.notifier).expand(course.id);
  }

  Future<void> _delete(BuildContext context, WidgetRef ref) async {
    final confirmed = await showConfirmDeleteDialog(
      context,
      title: 'Delete course',
      message:
          'This deletes "${course.name}" and all of its lessons. '
          'This can\'t be undone.',
    );
    if (!confirmed) return;
    await ref.read(courseStoreProvider.notifier).removeCourse(course.id);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = ref.watch(appColorsProvider);
    return SizedBox(
      width: 22,
      height: 22,
      child: PopupMenuButton<String>(
        padding: EdgeInsets.zero,
        icon: Icon(Icons.more_vert, size: 15, color: colors.labelAssistive),
        color: colors.bgElevated,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.r10),
        ),
        onSelected: (value) {
          if (value == 'add_lesson') _addLesson(context, ref);
          if (value == 'rename') _rename(context, ref);
          if (value == 'delete') _delete(context, ref);
        },
        itemBuilder: (context) => const [
          PopupMenuItem(value: 'add_lesson', child: Text('New lesson')),
          PopupMenuItem(value: 'rename', child: Text('Rename')),
          PopupMenuItem(value: 'delete', child: Text('Delete')),
        ],
      ),
    );
  }
}
