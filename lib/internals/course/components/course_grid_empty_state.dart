import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../shared/components/ds_buttons.dart';
import '../../shared/theme/app_tokens.dart';
import '../../shared/theme/theme_mode_store.dart';
import 'new_course_dialog.dart';

/// Empty state for the "Your courses" grid — `isHomeEmpty` in the design.
class CourseGridEmptyState extends ConsumerWidget {
  const CourseGridEmptyState({super.key});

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
      ),
    );
  }
}
