import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:slide_book/internals/course/views/course_detail_view.dart';
import 'package:slide_book/internals/course/views/course_grid_view.dart';
import 'package:slide_book/internals/course/views/lesson_view.dart';
import 'package:slide_book/internals/course/views/quiz_view.dart';
import 'package:slide_book/internals/settings/views/settings_view.dart';
import 'package:slide_book/internals/shared/layout/home_layout.dart';
import 'package:slide_book/internals/shared/state/navigation_store.dart';

/// App shell: sidebar + top bar + the currently active screen.
class HomeView extends ConsumerWidget {
  const HomeView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final screen = ref.watch(navigationStoreProvider);

    return HomeLayout(
      child: switch (screen) {
        AppScreen.home => const CourseGridView(),
        AppScreen.course => const CourseDetailView(),
        AppScreen.lesson => const LessonView(),
        AppScreen.quiz => const QuizView(),
        AppScreen.settings => const SettingsView(),
      },
    );
  }
}
