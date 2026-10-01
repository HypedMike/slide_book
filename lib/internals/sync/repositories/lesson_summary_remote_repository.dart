import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;

import '../../auth/repositories/auth_repository.dart';
import '../../course/models/course.dart';
import '../../course/models/lesson.dart';
import '../../course/models/resource.dart';
import '../../course/models/resource_elaboration.dart';
import '../models/remote_lesson.dart';

/// Stores lesson summaries (the AI elaboration of each resource) in
/// Firestore, under the signed-in user:
///
///     users/{uid}/lessons/{lessonId}                                lesson, course, resources' metadata
///     users/{uid}/lessons/{lessonId}/resources/{resourceId}/sections/{index}
///
/// Sections get their own documents because a whole summary (with its HTML
/// visualizations) can exceed Firestore's 1 MB document limit. A resource is
/// only listed on its lesson document once all its sections are written, so
/// being listed means being complete.
class LessonSummaryRemoteRepository {
  LessonSummaryRemoteRepository(this._firestore);

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> _lessons(String uid) =>
      _firestore.collection('users').doc(uid).collection('lessons');

  Future<List<RemoteLesson>> fetchLessons(String uid) async {
    final snapshot = await _lessons(uid).get();
    return [for (final doc in snapshot.docs) RemoteLesson.fromJson(doc.id, doc.data())];
  }

  Future<List<ElaborationSection>> fetchSections(
    String uid,
    String lessonId,
    String resourceId,
  ) async {
    final snapshot = await _lessons(uid)
        .doc(lessonId)
        .collection('resources')
        .doc(resourceId)
        .collection('sections')
        .orderBy('index')
        .get();
    return [for (final doc in snapshot.docs) ElaborationSection.fromJson(doc.data())];
  }

  /// Uploads [resource]'s elaboration and lists it on its lesson. Returns
  /// the metadata that was written.
  Future<RemoteResource> uploadResource(
    String uid,
    Lesson lesson,
    Course course,
    Resource resource,
  ) async {
    final elaboration = resource.elaboration!;
    final lessonRef = _lessons(uid).doc(lesson.id);
    final sectionsRef = lessonRef
        .collection('resources')
        .doc(resource.id)
        .collection('sections');
    for (final (index, section) in elaboration.sections.indexed) {
      await sectionsRef.doc(index.toString().padLeft(4, '0')).set({
        'index': index,
        ...section.toJson(),
      });
    }

    final remote = RemoteResource(
      id: resource.id,
      name: resource.name,
      type: resource.type,
      source: resource.isFile ? p.basename(resource.source) : resource.source,
      language: elaboration.language,
    );
    final remoteLesson = RemoteLesson(
      id: lesson.id,
      courseId: course.id,
      courseName: course.name,
      courseCode: course.code,
      courseInstructor: course.instructor,
      name: lesson.name,
      date: lesson.date,
    );
    await lessonRef.set({
      ...remoteLesson.toJson(),
      'resources': {resource.id: remote.toJson()},
    }, SetOptions(merge: true));
    return remote;
  }

  Future<void> deleteResource(
    String uid,
    String lessonId,
    String resourceId,
  ) async {
    final lessonRef = _lessons(uid).doc(lessonId);
    // Unlist first, so a half-finished delete never leaves a listed but
    // incomplete resource.
    await lessonRef.update({'resources.$resourceId': FieldValue.delete()});
    await _deleteSections(lessonRef.collection('resources').doc(resourceId));
  }

  Future<void> deleteLesson(String uid, String lessonId) async {
    final lessonRef = _lessons(uid).doc(lessonId);
    final snapshot = await lessonRef.get();
    final resources = (snapshot.data()?['resources'] as Map?)?.keys ?? const [];
    await lessonRef.delete();
    for (final id in resources) {
      await _deleteSections(lessonRef.collection('resources').doc(id as String));
    }
  }

  Future<void> _deleteSections(DocumentReference<Map<String, dynamic>> resourceRef) async {
    final sections = await resourceRef.collection('sections').get();
    for (final doc in sections.docs) {
      await doc.reference.delete();
    }
  }
}

final lessonSummaryRemoteRepositoryProvider =
    Provider<LessonSummaryRemoteRepository?>(
      (ref) => ref.watch(firebaseAvailableProvider)
          ? LessonSummaryRemoteRepository(FirebaseFirestore.instance)
          : null,
    );
