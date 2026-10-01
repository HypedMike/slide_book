import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../auth/stores/auth_store.dart';
import '../../course/models/course.dart';
import '../../course/models/lesson.dart';
import '../../course/models/resource.dart';
import '../../course/models/resource_elaboration.dart';
import '../../course/stores/course_store.dart';
import '../../course/stores/lesson_store.dart';
import '../models/remote_lesson.dart';
import '../repositories/lesson_summary_remote_repository.dart';

/// What is saved in the signed-in user's Firestore, by lesson id. Empty
/// while signed out (or before the first fetch).
///
/// Nothing is uploaded automatically: the user uploads resources one by
/// one ([upload]). The other direction is automatic: after signing in (or
/// at startup when already signed in) [syncFromCloud] downloads whatever
/// isn't on this device yet. Local deletions are mirrored so a deleted
/// resource isn't downloaded back.
///
/// Firestore trouble never breaks local use: failures in the background
/// paths are logged, and [upload] rethrows so the UI can tell the user.
class RemoteLessonStore extends Notifier<Map<String, RemoteLesson>> {
  LessonSummaryRemoteRepository? get _repository =>
      ref.read(lessonSummaryRemoteRepositoryProvider);

  String? get _uid => ref.read(authUserProvider).value?.id;

  @override
  Map<String, RemoteLesson> build() => const {};

  bool isUploaded(String resourceId) =>
      state.values.any((l) => l.resources.containsKey(resourceId));

  /// Fetches what's in the cloud and downloads the lessons and resources
  /// missing locally.
  Future<void> syncFromCloud() async {
    final repository = _repository;
    final uid = _uid;
    if (repository == null || uid == null) {
      state = const {};
      return;
    }
    try {
      final lessons = await repository.fetchLessons(uid);
      if (_uid != uid) return; // signed out/in as someone else meanwhile
      state = {for (final l in lessons) l.id: l};
      for (final remote in lessons) {
        await _download(repository, uid, remote);
      }
    } catch (e) {
      debugPrint('Cloud sync failed: $e');
    }
  }

  Future<void> _download(
    LessonSummaryRemoteRepository repository,
    String uid,
    RemoteLesson remote,
  ) async {
    final lessonStore = ref.read(lessonStoreProvider.notifier);
    final existing = ref.read(lessonStoreProvider).where((l) => l.id == remote.id);
    final local = existing.isEmpty ? null : existing.first;
    final missing = [
      for (final r in remote.resources.values)
        if (local == null || !local.resources.any((x) => x.id == r.id)) r,
    ];
    if (missing.isEmpty) return;

    // The lesson may belong to a course this device doesn't have yet.
    final courses = ref.read(courseStoreProvider);
    if (!courses.any((c) => c.id == remote.courseId)) {
      final now = DateTime.now();
      await ref.read(courseStoreProvider.notifier).addCourse(
        Course(
          remote.courseId,
          remote.courseName,
          now,
          now,
          code: remote.courseCode,
          instructor: remote.courseInstructor,
        ),
      );
    }

    final lesson =
        local ?? Lesson(remote.id, remote.courseId, remote.name, remote.date);
    for (final r in missing) {
      final sections = await repository.fetchSections(uid, remote.id, r.id);
      lesson.addResource(
        Resource(
          r.id,
          r.name,
          r.type,
          r.source,
          status: ResourceStatus.ready,
          elaboration: ResourceElaboration(language: r.language, sections: sections),
        ),
      );
    }
    if (local == null) {
      await lessonStore.addLesson(lesson);
    } else {
      await lessonStore.saveLesson(lesson);
    }
  }

  /// Saves [resource]'s lesson summary to Firestore. Throws on failure.
  Future<void> upload(Lesson lesson, Resource resource) async {
    final repository = _repository;
    final uid = _uid;
    if (repository == null || uid == null || resource.elaboration == null) return;
    final course = ref
        .read(courseStoreProvider)
        .firstWhere((c) => c.id == lesson.courseId);
    final remote = await repository.uploadResource(uid, lesson, course, resource);
    final current = state[lesson.id] ??
        RemoteLesson(
          id: lesson.id,
          courseId: course.id,
          courseName: course.name,
          name: lesson.name,
          date: lesson.date,
        );
    state = {...state, lesson.id: current.withResource(remote)};
  }

  /// Removes [resourceId]'s cloud copy, if any. Call when it's deleted locally.
  Future<void> removeResource(String lessonId, String resourceId) async {
    final repository = _repository;
    final uid = _uid;
    final lesson = state[lessonId];
    if (repository == null || uid == null || lesson == null) return;
    if (!lesson.resources.containsKey(resourceId)) return;
    state = {...state, lessonId: lesson.withoutResource(resourceId)};
    try {
      await repository.deleteResource(uid, lessonId, resourceId);
    } catch (e) {
      debugPrint('Cloud delete failed: $e');
    }
  }

  /// Removes a lesson's cloud copy, if any. Call when it's deleted locally.
  Future<void> removeLesson(String lessonId) async {
    final repository = _repository;
    final uid = _uid;
    if (repository == null || uid == null || !state.containsKey(lessonId)) return;
    state = {...state}..remove(lessonId);
    try {
      await repository.deleteLesson(uid, lessonId);
    } catch (e) {
      debugPrint('Cloud delete failed: $e');
    }
  }
}

final remoteLessonStoreProvider =
    NotifierProvider<RemoteLessonStore, Map<String, RemoteLesson>>(
      RemoteLessonStore.new,
    );

/// Downloads missing lessons whenever a user signs in (and at startup when
/// already signed in). Watch it once from the app root to keep it alive.
final cloudSyncProvider = Provider<void>((ref) {
  ref.listen(authUserProvider, (previous, next) {
    if (previous?.value?.id == next.value?.id) return;
    ref.read(remoteLessonStoreProvider.notifier).syncFromCloud();
  }, fireImmediately: true);
});
