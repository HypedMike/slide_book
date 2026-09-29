import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../course/models/lesson.dart';
import '../../../course/stores/course_store.dart';
import '../../../course/stores/lesson_store.dart';
import '../../state/navigation_store.dart';
import '../../theme/app_tokens.dart';
import '../../theme/theme_mode_store.dart';
import '../confirm_delete_dialog.dart';
import '../rename_dialog.dart';

class LessonItem extends ConsumerWidget {
  const LessonItem({
    super.key,
    required this.courseId,
    required this.lesson,
  });

  final String courseId;
  final Lesson lesson;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = ref.watch(appColorsProvider);
    final canOpen = lesson.hasReadyResource;
    final isCurrent =
        canOpen &&
        ref.watch(navigationStoreProvider) == AppScreen.lesson &&
        ref.watch(selectedLessonStoreProvider) == lesson.id;

    return Material(
      color: isCurrent ? colors.fillNormal : Colors.transparent,
      borderRadius: BorderRadius.circular(AppRadius.r6),
      child: InkWell(
        borderRadius: BorderRadius.circular(AppRadius.r6),
        onTap: canOpen
            ? () {
                ref.read(selectedCourseStoreProvider.notifier).select(courseId);
                ref
                    .read(selectedLessonStoreProvider.notifier)
                    .select(lesson.id);
                ref.read(navigationStoreProvider.notifier).goLesson();
              }
            : null,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 8),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  lesson.name,
                  overflow: TextOverflow.ellipsis,
                  style: dsText(
                    weight: FontWeight.w500,
                    size: 12.5,
                    color: isCurrent
                        ? colors.primaryNormal
                        : colors.labelAlternative,
                  ),
                ),
              ),
              _LessonOptionsButton(lesson: lesson),
            ],
          ),
        ),
      ),
    );
  }
}

class _LessonOptionsButton extends ConsumerWidget {
  const _LessonOptionsButton({required this.lesson});

  final Lesson lesson;

  Future<void> _rename(BuildContext context, WidgetRef ref) async {
    final name = await showRenameDialog(
      context,
      title: 'Rename lesson',
      initialName: lesson.name,
    );
    if (name == null) return;
    lesson.name = name;
    await ref.read(lessonStoreProvider.notifier).saveLesson(lesson);
  }

  Future<void> _delete(BuildContext context, WidgetRef ref) async {
    final confirmed = await showConfirmDeleteDialog(
      context,
      title: 'Delete lesson',
      message: 'This deletes "${lesson.name}". This can\'t be undone.',
    );
    if (!confirmed) return;
    await ref.read(lessonStoreProvider.notifier).removeLesson(lesson.id);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = ref.watch(appColorsProvider);
    return SizedBox(
      width: 20,
      height: 20,
      child: PopupMenuButton<String>(
        padding: EdgeInsets.zero,
        icon: Icon(Icons.more_vert, size: 14, color: colors.labelAssistive),
        color: colors.bgElevated,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.r10),
        ),
        onSelected: (value) {
          if (value == 'rename') _rename(context, ref);
          if (value == 'delete') _delete(context, ref);
        },
        itemBuilder: (context) => const [
          PopupMenuItem(value: 'rename', child: Text('Rename')),
          PopupMenuItem(value: 'delete', child: Text('Delete')),
        ],
      ),
    );
  }
}
