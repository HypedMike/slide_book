import 'package:flutter_riverpod/flutter_riverpod.dart';

/// The top-level screens the shell can display, mirroring the design's
/// `screen` state (`home`, `course`, `lesson`, `quiz`, `settings`).
enum AppScreen { home, course, lesson, quiz, settings }

/// Current screen, shared by the sidebar and the main content area.
class NavigationStore extends Notifier<AppScreen> {
  @override
  AppScreen build() => AppScreen.lesson;

  void goHome() => state = AppScreen.home;
  void goCourse() => state = AppScreen.course;
  void goLesson() => state = AppScreen.lesson;
  void goQuiz() => state = AppScreen.quiz;
  void goSettings() => state = AppScreen.settings;
}

final navigationStoreProvider = NotifierProvider<NavigationStore, AppScreen>(
  NavigationStore.new,
);
