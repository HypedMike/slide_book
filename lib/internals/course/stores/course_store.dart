import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/course.dart';
import '../models/lesson.dart';
import '../repositories/course_repository.dart';
import 'lesson_store.dart';

/// The user's course catalogue, persisted to disk via [CourseRepository].
///
/// [courseRepositoryProvider] loads every course from the database once
/// during app startup (see `main.dart`), so [build] can read the result
/// synchronously here, the same way [LocalStorage] is read elsewhere. On
/// first run, with nothing in the database yet, this seeds representative
/// data — the same content the "Study Helper" design mock shipped with —
/// and persists it.
class CourseStore extends Notifier<List<Course>> {
  CourseRepository get _repository => ref.read(courseRepositoryProvider);

  @override
  List<Course> build() {
    return ref.watch(courseRepositoryProvider).courses;
  }

  Future<void> addCourse(Course course) async {
    await _repository.saveCourse(course);
    state = [...state, course];
  }

  Future<void> removeCourse(String courseId) async {
    await _repository.deleteCourse(courseId);
    state = state.where((c) => c.id != courseId).toList();
    await ref.read(lessonStoreProvider.notifier).removeLessonsForCourse(courseId);
  }

  /// Persists in-place changes made to a course already in [state] (e.g. a
  /// new lesson, resource, summary or quiz) and refreshes the state list.
  Future<void> saveCourse(Course course) async {
    await _repository.saveCourse(course);
    state = [
      for (final c in state)
        if (c.id != course.id) c,
      course,
    ];
  }
}

final courseStoreProvider = NotifierProvider<CourseStore, List<Course>>(
  CourseStore.new,
);

/// Id of the course currently open in the course/lesson/quiz views.
class SelectedCourseStore extends Notifier<String> {
  @override
  String build() => 'adv-prog';

  void select(String courseId) => state = courseId;
}

final selectedCourseStoreProvider =
    NotifierProvider<SelectedCourseStore, String>(SelectedCourseStore.new);

/// The [Course] currently selected, looked up from [courseStoreProvider].
final selectedCourseProvider = Provider<Course?>((ref) {
  final id = ref.watch(selectedCourseStoreProvider);
  final courses = ref.watch(courseStoreProvider);
  for (final course in courses) {
    if (course.id == id) return course;
  }
  return courses.isEmpty ? null : courses.first;
});

/// Id of the lesson currently open in the lesson/quiz views, within the
/// selected course.
class SelectedLessonStore extends Notifier<String?> {
  @override
  String? build() => 'lexing-tokenization';

  void select(String? lessonId) => state = lessonId;
}

final selectedLessonStoreProvider =
    NotifierProvider<SelectedLessonStore, String?>(SelectedLessonStore.new);

/// The [Lesson] currently selected, looked up in [lessonStoreProvider].
final selectedLessonProvider = Provider<Lesson?>((ref) {
  final lessonId = ref.watch(selectedLessonStoreProvider);
  if (lessonId == null) return null;
  for (final lesson in ref.watch(lessonStoreProvider)) {
    if (lesson.id == lessonId) return lesson;
  }
  return null;
});
