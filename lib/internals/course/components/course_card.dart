import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../shared/components/ds_buttons.dart';
import '../../shared/components/ds_misc.dart';
import '../../shared/state/navigation_store.dart';
import '../../shared/theme/app_tokens.dart';
import '../../shared/theme/theme_mode_store.dart';
import '../course_colors.dart';
import '../models/course.dart';
import '../stores/course_store.dart';
import '../stores/lesson_store.dart';

/// Card for a single course in the "Your courses" grid.
class CourseCard extends ConsumerWidget {
  const CourseCard({super.key, required this.course});

  final Course course;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = ref.watch(appColorsProvider);
    final (accent, accentBg) = courseAccent(course, colors);
    final lessons = ref.watch(lessonsForCourseProvider(course.id));
    final resourceCount = lessons.fold<int>(
      0,
      (sum, lesson) => sum + lesson.resources.length,
    );

    return Material(
      color: colors.bgNormal,
      borderRadius: BorderRadius.circular(AppRadius.r16),
      child: InkWell(
        borderRadius: BorderRadius.circular(AppRadius.r16),
        onTap: () {
          ref.read(selectedCourseStoreProvider.notifier).select(course.id);
          ref.read(navigationStoreProvider.notifier).goCourse();
        },
        child: Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            border: Border.all(color: colors.lineNeutral),
            borderRadius: BorderRadius.circular(AppRadius.r16),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 28,
                    height: 28,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: accentBg,
                      borderRadius: BorderRadius.circular(AppRadius.r8),
                    ),
                    child: const Icon(
                      Icons.menu_book_outlined,
                      size: 15,
                      color: Colors.white,
                    ),
                  ),
                  const Spacer(),
                  const DSIconButton(icon: Icons.more_horiz, size: 20),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                course.name,
                style: dsText(
                  weight: FontWeight.w600,
                  size: 16,
                  height: 1.35,
                  color: colors.labelStrong,
                ),
              ),
              if (course.subtitle != null) ...[
                const SizedBox(height: 2),
                Text(
                  course.subtitle!,
                  style: dsText(
                    weight: FontWeight.w500,
                    size: 13,
                    color: colors.labelAlternative,
                  ),
                ),
              ],
              const SizedBox(height: 12),
              Row(
                children: [
                  ContentBadge(label: '${lessons.length} lessons'),
                  const SizedBox(width: 6),
                  ContentBadge(label: '$resourceCount files'),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
