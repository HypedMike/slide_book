import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:slide_book/internals/shared/components/sidebar/lesson_item.dart';

import '../../../course/course_colors.dart';
import '../../../course/models/course.dart';
import '../../../course/stores/course_store.dart';
import '../../state/sidebar_store.dart';
import '../../theme/app_tokens.dart';
import '../../theme/theme_mode_store.dart';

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
                  for (final lesson in course.lessons)
                    LessonItem(
                      courseId: course.id,
                      lesson: lesson,
                      clickable: isActive,
                    ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
