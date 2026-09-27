import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../course/course_colors.dart';
import '../../course/models/course.dart';
import '../../course/models/lesson.dart';
import '../../course/stores/course_store.dart';
import '../state/navigation_store.dart';
import '../state/sidebar_store.dart';
import '../theme/app_tokens.dart';
import '../theme/theme_mode_store.dart';
import 'ds_buttons.dart';

class Sidebar extends ConsumerWidget {
  const Sidebar({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = ref.watch(appColorsProvider);
    final collapsed = ref.watch(sidebarCollapsedStoreProvider);
    final courses = ref.watch(courseStoreProvider);
    final expanded = !collapsed;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 150),
      width: collapsed ? 56 : 240,
      clipBehavior: Clip.hardEdge,
      decoration: BoxDecoration(
        color: colors.bgAlternative,
        border: Border(right: BorderSide(color: colors.lineNeutral)),
      ),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
            child: Row(
              children: [
                Icon(Icons.school, size: 22, color: colors.primaryNormal),
                if (expanded) ...[
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Anchor',
                      overflow: TextOverflow.ellipsis,
                      style: dsText(
                        weight: FontWeight.w700,
                        size: 17,
                        color: colors.labelStrong,
                      ),
                    ),
                  ),
                ],
                if (!expanded) const Spacer(),
                DSIconButton(
                  icon: collapsed ? Icons.chevron_right : Icons.chevron_left,
                  onPressed: () =>
                      ref.read(sidebarCollapsedStoreProvider.notifier).toggle(),
                ),
              ],
            ),
          ),
          if (expanded) ...[
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
              child: _AllCoursesCell(),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'COURSES',
                  style: dsText(
                    weight: FontWeight.w600,
                    size: 11,
                    trackingEm: 0.04,
                    color: colors.labelAssistive,
                  ),
                ),
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(8, 0, 8, 12),
                children: [for (final c in courses) _CourseItem(course: c)],
              ),
            ),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                border: Border(top: BorderSide(color: colors.lineNeutral)),
              ),
              child: Align(
                alignment: Alignment.centerLeft,
                child: DSTextButton(label: 'New course', leadingIcon: Icons.add),
              ),
            ),
          ] else
            const Expanded(child: SizedBox.shrink()),
        ],
      ),
    );
  }
}

class _AllCoursesCell extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = ref.watch(appColorsProvider);
    final isHome = ref.watch(navigationStoreProvider) == AppScreen.home;
    return Material(
      color: isHome ? colors.fillNormal : Colors.transparent,
      borderRadius: BorderRadius.circular(AppRadius.r10),
      child: InkWell(
        borderRadius: BorderRadius.circular(AppRadius.r10),
        onTap: () => ref.read(navigationStoreProvider.notifier).goHome(),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 10),
          child: Row(
            children: [
              Icon(Icons.home_outlined, size: 18, color: colors.labelAlternative),
              const SizedBox(width: 10),
              Text(
                'All courses',
                style: dsText(
                  weight: FontWeight.w600,
                  size: 14,
                  color: colors.labelStrong,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CourseItem extends ConsumerWidget {
  const _CourseItem({required this.course});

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
              onTap: () =>
                  ref.read(expandedCourseStoreProvider.notifier).toggle(course.id),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 8),
                child: Row(
                  children: [
                    Container(
                      width: 9,
                      height: 9,
                      decoration: BoxDecoration(shape: BoxShape.circle, color: accent),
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
                      expanded ? Icons.keyboard_arrow_down : Icons.chevron_right,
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
                children: [
                  for (final lesson in course.lessons)
                    _LessonItem(courseId: course.id, lesson: lesson, clickable: isActive),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _LessonItem extends ConsumerWidget {
  const _LessonItem({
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
    final isCurrent = canOpen &&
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
                ref.read(selectedLessonStoreProvider.notifier).select(lesson.id);
                ref.read(navigationStoreProvider.notifier).goLesson();
              }
            : null,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 8),
          child: Text(
            lesson.name,
            overflow: TextOverflow.ellipsis,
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
