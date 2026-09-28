import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:slide_book/internals/course/views/course_detail_view.dart';
import 'package:slide_book/internals/course/views/course_grid_view.dart';
import 'package:slide_book/internals/course/views/lesson_view.dart';
import 'package:slide_book/internals/course/views/quiz_view.dart';
import 'package:slide_book/internals/settings/views/settings_view.dart';
import 'package:slide_book/internals/shared/components/sidebar/sidebar.dart';
import 'package:slide_book/internals/shared/components/top_bar.dart';
import 'package:slide_book/internals/shared/state/navigation_store.dart';
import 'package:slide_book/internals/shared/theme/theme_mode_store.dart';

/// App shell: sidebar + top bar + the currently active screen.
class HomeView extends ConsumerWidget {
  const HomeView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = ref.watch(appColorsProvider);
    final screen = ref.watch(navigationStoreProvider);

    return Scaffold(
      backgroundColor: colors.bgNormal,
      body: Row(
        children: [
          const Sidebar(),
          Expanded(
            child: Column(
              children: [
                const TopBar(),
                Expanded(
                  child: switch (screen) {
                    AppScreen.home => const CourseGridView(),
                    AppScreen.course => const CourseDetailView(),
                    AppScreen.lesson => const LessonView(),
                    AppScreen.quiz => const QuizView(),
                    AppScreen.settings => const SettingsView(),
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
