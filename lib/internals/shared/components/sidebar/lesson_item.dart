import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../course/models/lesson.dart';
import '../../../course/stores/course_store.dart';
import '../../state/navigation_store.dart';
import '../../theme/app_tokens.dart';
import '../../theme/theme_mode_store.dart';

class LessonItem extends ConsumerWidget {
  const LessonItem({
    super.key,
    required this.courseId,
    required this.lesson,
    required this.clickable,
  });

  final String courseId;
  final Lesson lesson;
  final bool clickable;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = ref.watch(appColorsProvider);
    final canOpen = clickable && lesson.hasReadyResource;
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
          child: Text(
            lesson.name,
            style: dsText(
              weight: FontWeight.w500,
              size: 12.5,
              color: isCurrent ? colors.primaryNormal : colors.labelAlternative,
            ),
          ),
        ),
      ),
    );
  }
}
