import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../auth/stores/auth_store.dart';
import '../../course/models/lesson.dart';
import '../../course/stores/lesson_store.dart';
import '../repositories/lesson_summary_remote_repository.dart';

/// Mirrors lesson summaries to Firestore while a user is signed in.
///
/// Local storage stays the source of truth: every method here is
/// fire-and-forget, does nothing when signed out, and logs (rather than
/// throws) on failure so a flaky network never breaks local saving.
/// Operations run one after another, so a delete can't overtake the save
/// before it.
class LessonSyncService {
  LessonSyncService(this._ref);

  final Ref _ref;
  Future<void> _queue = Future.value();

  String? get _uid => _ref.read(authUserProvider).value?.id;

  void push(Lesson lesson) => _enqueue((repo, uid) => repo.saveLesson(uid, lesson));

  void delete(String lessonId) =>
      _enqueue((repo, uid) => repo.deleteLesson(uid, lessonId));

  /// Uploads every local lesson, e.g. right after signing in.
  void pushAll() {
    for (final lesson in _ref.read(lessonStoreProvider)) {
      push(lesson);
    }
  }

  void _enqueue(
    Future<void> Function(LessonSummaryRemoteRepository repo, String uid) op,
  ) {
    final repo = _ref.read(lessonSummaryRemoteRepositoryProvider);
    final uid = _uid;
    if (repo == null || uid == null) return;
    _queue = _queue.then((_) async {
      try {
        await op(repo, uid);
      } catch (e) {
        debugPrint('Lesson sync failed: $e');
      }
    });
  }
}

final lessonSyncServiceProvider = Provider<LessonSyncService>(
  LessonSyncService.new,
);

/// Uploads all local lessons whenever a user signs in. Watch it once from
/// the app root to keep it alive.
final lessonSyncProvider = Provider<void>((ref) {
  ref.listen(authUserProvider, (previous, next) {
    final before = previous?.value?.id;
    final after = next.value?.id;
    if (after != null && after != before) {
      ref.read(lessonSyncServiceProvider).pushAll();
    }
  }, fireImmediately: true);
});
