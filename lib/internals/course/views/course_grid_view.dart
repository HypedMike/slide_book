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

/// "Your courses" grid — `isHome` / `isHomeEmpty` in the design.
class CourseGridView extends ConsumerWidget {
  const CourseGridView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final courses = ref.watch(courseStoreProvider);
    if (courses.isEmpty) return const _EmptyState();

    final colors = ref.watch(appColorsProvider);
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(32, 28, 32, 40),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 1180),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Your courses',
                        style: dsText(
                          weight: FontWeight.w700,
                          size: 24,
                          height: 1.3,
                          trackingEm: -0.023,
                          color: colors.labelStrong,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${courses.length} courses',
                        style: dsText(
                          weight: FontWeight.w500,
                          size: 14,
                          color: colors.labelAlternative,
                        ),
                      ),
                    ],
                  ),
                ),
                const DSButton(label: 'New course', leadingIcon: Icons.add),
              ],
            ),
            const SizedBox(height: 20),
            LayoutBuilder(
              builder: (context, constraints) {
                const gap = 16.0;
                final columns = constraints.maxWidth > 760
                    ? 3
                    : (constraints.maxWidth > 460 ? 2 : 1);
                final cardWidth =
                    (constraints.maxWidth - gap * (columns - 1)) / columns;
                return Wrap(
                  spacing: gap,
                  runSpacing: gap,
                  children: [
                    for (final course in courses)
                      SizedBox(
                        width: cardWidth,
                        child: _CourseCard(course: course),
                      ),
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _CourseCard extends ConsumerWidget {
  const _CourseCard({required this.course});

  final Course course;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = ref.watch(appColorsProvider);
    final (accent, accentBg) = courseAccent(course, colors);
    final resourceCount = course.lessons.fold<int>(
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
                  ContentBadge(label: '${course.lessons.length} lessons'),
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

class _EmptyState extends ConsumerWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = ref.watch(appColorsProvider);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(40),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.school_outlined, size: 48, color: colors.labelAssistive),
            const SizedBox(height: 16),
            Text(
              'No courses yet',
              style: dsText(
                weight: FontWeight.w700,
                size: 20,
                height: 1.4,
                color: colors.labelStrong,
              ),
            ),
            const SizedBox(height: 8),
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 340),
              child: Text(
                'Add your first course to start organizing lessons and letting '
                'Anchor summarize your reading.',
                textAlign: TextAlign.center,
                style: dsText(
                  weight: FontWeight.w500,
                  size: 14,
                  height: 1.6,
                  color: colors.labelAlternative,
                ),
              ),
            ),
            const SizedBox(height: 20),
            const DSButton(label: 'New course', leadingIcon: Icons.add),
          ],
        ),
      ),
    );
  }
}
