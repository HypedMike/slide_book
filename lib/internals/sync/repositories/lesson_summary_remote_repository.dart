import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../course/models/lesson.dart';
import '../../course/models/resource_elaboration.dart';
import '../../auth/repositories/auth_repository.dart';

/// Stores lesson summaries (the AI elaboration of each resource) in
/// Firestore, under the signed-in user:
///
///     users/{uid}/lessons/{lessonId}                          name, course, date
///     users/{uid}/lessons/{lessonId}/resources/{resourceId}   name, status, language
///     .../resources/{resourceId}/sections/{index}             title, brief, blocks
///
/// Sections get their own documents because a whole summary (with its HTML
/// visualizations) can exceed Firestore's 1 MB document limit. Documents
/// whose content didn't change since they were last written are skipped, as
/// a lesson is saved after every generated section.
class LessonSummaryRemoteRepository {
  LessonSummaryRemoteRepository(this._firestore);

  final FirebaseFirestore _firestore;

  final _lastWritten = <String, String>{};
  final _knownResources = <String, Set<String>>{};

  CollectionReference<Map<String, dynamic>> _lessons(String uid) =>
      _firestore.collection('users').doc(uid).collection('lessons');

  Future<void> saveLesson(String uid, Lesson lesson) async {
    final lessonRef = _lessons(uid).doc(lesson.id);
    await _write(lessonRef, {
      'courseId': lesson.courseId,
      'name': lesson.name,
      'date': lesson.date.toIso8601String(),
    });

    final resourcesRef = lessonRef.collection('resources');
    final current = <String>{};
    for (final resource in lesson.resources) {
      final elaboration = resource.elaboration;
      if (elaboration == null) continue;
      current.add(resource.id);
      final resourceRef = resourcesRef.doc(resource.id);
      await _write(resourceRef, {
        'name': resource.name,
        'type': resource.type.name,
        'status': resource.status.name,
        'language': elaboration.language,
        'sectionCount': elaboration.sections.length,
      });
      await _saveSections(resourceRef, elaboration);
    }

    // Drop summaries of resources that were removed from the lesson.
    final known =
        _knownResources[lesson.id] ??
        (await resourcesRef.get()).docs.map((d) => d.id).toSet();
    for (final id in known.difference(current)) {
      await _deleteResource(resourcesRef.doc(id));
    }
    _knownResources[lesson.id] = current;
  }

  Future<void> _saveSections(
    DocumentReference<Map<String, dynamic>> resourceRef,
    ResourceElaboration elaboration,
  ) async {
    final sectionsRef = resourceRef.collection('sections');
    for (final (index, section) in elaboration.sections.indexed) {
      // Sections that haven't been written yet only hold their brief.
      await _write(sectionsRef.doc(index.toString().padLeft(4, '0')), {
        'index': index,
        ...section.toJson(),
      });
    }
  }

  Future<void> deleteLesson(String uid, String lessonId) async {
    final lessonRef = _lessons(uid).doc(lessonId);
    final resources = await lessonRef.collection('resources').get();
    for (final doc in resources.docs) {
      await _deleteResource(doc.reference);
    }
    await lessonRef.delete();
    _forget(lessonRef.path);
    _knownResources.remove(lessonId);
  }

  Future<void> _deleteResource(
    DocumentReference<Map<String, dynamic>> resourceRef,
  ) async {
    final sections = await resourceRef.collection('sections').get();
    for (final doc in sections.docs) {
      await doc.reference.delete();
    }
    await resourceRef.delete();
    _forget(resourceRef.path);
  }

  void _forget(String path) => _lastWritten.removeWhere((k, _) => k.startsWith(path));

  Future<void> _write(
    DocumentReference<Map<String, dynamic>> ref,
    Map<String, dynamic> data,
  ) async {
    final encoded = jsonEncode(data);
    if (_lastWritten[ref.path] == encoded) return;
    await ref.set({...data, 'updatedAt': FieldValue.serverTimestamp()});
    _lastWritten[ref.path] = encoded;
  }
}

final lessonSummaryRemoteRepositoryProvider =
    Provider<LessonSummaryRemoteRepository?>(
      (ref) => ref.watch(firebaseAvailableProvider)
          ? LessonSummaryRemoteRepository(FirebaseFirestore.instance)
          : null,
    );
