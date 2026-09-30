import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../shared/components/ds_buttons.dart';
import '../../shared/components/ds_misc.dart';
import '../../shared/state/navigation_store.dart';
import '../../shared/theme/app_tokens.dart';
import '../../shared/theme/theme_mode_store.dart';
import '../components/new_lesson_dialog.dart';
import '../course_colors.dart';
import '../date_format.dart';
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

    return LayoutBuilder(
      builder: (context, constraints) {
        final compact = constraints.maxWidth < 560;
        final newLessonButton = DSButton(
          label: 'New lesson',
          leadingIcon: Icons.add,
          onPressed: () => showDialog<void>(
            context: context,
            builder: (_) => NewLessonDialog(course: course),
          ),
        );
        final title = Text(
          course.name,
          style: dsText(
            weight: FontWeight.w700,
            size: compact ? 22 : 28,
            height: 1.3,
            trackingEm: -0.024,
            color: colors.labelStrong,
          ),
        );

        return SingleChildScrollView(
          padding: compact
              ? const EdgeInsets.fromLTRB(16, 20, 16, 32)
              : const EdgeInsets.fromLTRB(32, 28, 32, 40),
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
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: accent,
                      ),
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
                if (compact) ...[
                  title,
                  const SizedBox(height: 12),
                  SizedBox(width: double.infinity, child: newLessonButton),
                ] else
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Expanded(child: title),
                      newLessonButton,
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
                              leadingIcon: ready
                                  ? Icons.check_circle
                                  : Icons.schedule,
                              leadingIconColor: ready
                                  ? colors.statusPositive
                                  : colors.labelAssistive,
                              chevron: true,
                              onTap: ready
                                  ? () {
                                      ref
                                          .read(
                                            selectedLessonStoreProvider
                                                .notifier,
                                          )
                                          .select(lesson.id);
                                      ref
                                          .read(
                                            navigationStoreProvider.notifier,
                                          )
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
      },
    );
  }
}
