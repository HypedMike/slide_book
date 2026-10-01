import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/lesson.dart';
import '../../sync/services/lesson_sync_service.dart';
import '../repositories/lesson_repository.dart';

/// The user's lessons, persisted to disk via [LessonRepository].
///
/// [lessonRepositoryProvider] loads every lesson from the database once
/// during app startup (see `main.dart`), so [build] can read the result
/// synchronously here, the same way [CourseStore] reads [CourseRepository].
class LessonStore extends Notifier<List<Lesson>> {
  LessonRepository get _repository => ref.read(lessonRepositoryProvider);

  @override
  List<Lesson> build() {
    return ref.watch(lessonRepositoryProvider).lessons;
  }

  Future<void> addLesson(Lesson lesson) async {
    await _repository.saveLesson(lesson);
    state = [...state, lesson];
    ref.read(lessonSyncServiceProvider).push(lesson);
  }

  /// Persists in-place changes made to a lesson already in [state] (e.g.
  /// new resources or their AI elaboration) and refreshes the state list.
  Future<void> saveLesson(Lesson lesson) async {
    await _repository.saveLesson(lesson);
    state = [
      for (final l in state)
        if (l.id != lesson.id) l,
      lesson,
    ];
    ref.read(lessonSyncServiceProvider).push(lesson);
  }

  Future<void> removeLesson(String lessonId) async {
    await _repository.deleteLesson(lessonId);
    state = state.where((l) => l.id != lessonId).toList();
    ref.read(lessonSyncServiceProvider).delete(lessonId);
  }

  /// Removes every lesson belonging to [courseId]. Called when its course
  /// is deleted.
  Future<void> removeLessonsForCourse(String courseId) async {
    final removed = [
      for (final l in state)
        if (l.courseId == courseId) l.id,
    ];
    await _repository.deleteLessonsForCourse(courseId);
    removed.forEach(ref.read(lessonSyncServiceProvider).delete);
    state = state.where((l) => l.courseId != courseId).toList();
  }
}

final lessonStoreProvider = NotifierProvider<LessonStore, List<Lesson>>(
  LessonStore.new,
);

/// Lessons belonging to [courseId], ordered by date.
final lessonsForCourseProvider = Provider.family<List<Lesson>, String>((
  ref,
  courseId,
) {
  final lessons = ref.watch(lessonStoreProvider);
  final filtered = lessons.where((l) => l.courseId == courseId).toList()
    ..sort((a, b) => a.date.compareTo(b.date));
  return filtered;
});
