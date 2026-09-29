import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../shared/components/ds_buttons.dart';
import '../../shared/theme/app_tokens.dart';
import '../../shared/theme/theme_mode_store.dart';
import '../components/course_card.dart';
import '../components/course_grid_empty_state.dart';
import '../components/new_course_dialog.dart';
import '../stores/course_store.dart';

/// "Your courses" grid — `isHome` / `isHomeEmpty` in the design.
class CourseGridView extends ConsumerWidget {
  const CourseGridView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final courses = ref.watch(courseStoreProvider);
    if (courses.isEmpty) return const CourseGridEmptyState();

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
                DSButton(
                  label: 'New course',
                  leadingIcon: Icons.add,
                  onPressed: () => showDialog<void>(
                    context: context,
                    builder: (_) => const NewCourseDialog(),
                  ),
                ),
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
                        child: CourseCard(course: course),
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
