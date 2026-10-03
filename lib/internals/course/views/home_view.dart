import 'package:flutter/material.dart';

import 'package:slide_book/internals/course/views/lesson_view.dart';
import 'package:slide_book/internals/shared/layout/main_layout.dart';

/// App shell: sidebar + top bar + the lesson screen.
class HomeView extends StatelessWidget {
  const HomeView({super.key});

  @override
  Widget build(BuildContext context) {
    return const MainLayout(child: LessonView());
  }
}
