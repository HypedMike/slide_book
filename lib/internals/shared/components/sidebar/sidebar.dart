import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:slide_book/internals/shared/components/sidebar/course_item.dart';

import '../../../course/stores/course_store.dart';
import '../../../course/components/new_course_dialog.dart';
import '../../state/sidebar_store.dart';
import '../../theme/theme_mode_store.dart';
import '../ds_buttons.dart';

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
            child: Align(
              alignment: expanded ? Alignment.centerRight : Alignment.center,
              child: DSIconButton(
                icon: expanded ? Icons.chevron_left : Icons.chevron_right,
                onPressed: () =>
                    ref.read(sidebarCollapsedStoreProvider.notifier).toggle(),
              ),
            ),
          ),
          if (expanded) ...[
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(8, 0, 8, 12),
                children: [for (final c in courses) CourseItem(course: c)],
              ),
            ),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                border: Border(top: BorderSide(color: colors.lineNeutral)),
              ),
              child: Align(
                alignment: Alignment.centerLeft,
                child: DSTextButton(
                  label: 'New course',
                  leadingIcon: Icons.add,
                  onPressed: () => showDialog<void>(
                    context: context,
                    builder: (_) => const NewCourseDialog(),
                  ),
                ),
              ),
            ),
          ] else
            const Expanded(child: SizedBox.shrink()),
        ],
      ),
    );
  }
}
