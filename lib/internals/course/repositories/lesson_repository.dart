import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../database/app_database.dart';
import '../models/lesson.dart';

/// Persists lessons to [AppDatabase], normalized into their own table and
/// referencing their course via [Lesson.courseId].
///
/// Like [CourseRepository], a lesson (with its resources and their AI elaboration
/// nested inside) is stored as a single row: a few real columns for fields
/// callers may want to sort/filter by, plus the full lesson as a JSON blob
/// so the nested tree doesn't need a multi-table join to read back.
///
/// Reads are served from an in-memory cache populated by [load]. Call
/// [load] once during startup before relying on [lessons].
class LessonRepository {
  LessonRepository(this._db);

  static const table = 'lessons';

  final AppDatabase _db;
  List<Lesson> _cache = const [];

  /// Creates the `lessons` table. Pass as (part of) the `onCreate` callback
  /// when opening the [AppDatabase].
  static Future<void> createSchema(AppDatabase db, int version) async {
    await db.execute('''
      CREATE TABLE IF NOT EXISTS $table (
        id TEXT PRIMARY KEY,
        course_id TEXT NOT NULL,
        name TEXT NOT NULL,
        date TEXT NOT NULL,
        data TEXT NOT NULL
      )
    ''');
  }

  /// The lessons loaded by the last [load] call.
  List<Lesson> get lessons => _cache;

  /// Loads every lesson from disk into the in-memory cache and returns it.
  Future<List<Lesson>> load() async {
    final rows = await _db.query(table, orderBy: 'date ASC');
    _cache = rows
        .map(
          (row) =>
              Lesson.fromJson(jsonDecode(row['data'] as String) as Map<String, dynamic>),
        )
        .toList();
    return _cache;
  }

  Future<void> saveLesson(Lesson lesson) async {
    await _db.insert(table, {
      'id': lesson.id,
      'course_id': lesson.courseId,
      'name': lesson.name,
      'date': lesson.date.toIso8601String(),
      'data': jsonEncode(lesson.toJson()),
    });
    _cache = [
      for (final l in _cache)
        if (l.id != lesson.id) l,
      lesson,
    ];
  }

  Future<void> deleteLesson(String lessonId) async {
    await _db.delete(table, where: 'id = ?', whereArgs: [lessonId]);
    _cache = _cache.where((l) => l.id != lessonId).toList();
  }

  /// Deletes every lesson belonging to [courseId], e.g. when its course is
  /// removed. Deletes one row at a time (rather than a `course_id = ?`
  /// where clause) since the [AppDatabase] IndexedDB backend only supports
  /// `id = ?` lookups.
  Future<void> deleteLessonsForCourse(String courseId) async {
    final ids = [
      for (final l in _cache)
        if (l.courseId == courseId) l.id,
    ];
    for (final id in ids) {
      await _db.delete(table, where: 'id = ?', whereArgs: [id]);
    }
    _cache = _cache.where((l) => l.courseId != courseId).toList();
  }
}

final lessonRepositoryProvider = Provider<LessonRepository>(
  (ref) => throw UnimplementedError('lessonRepositoryProvider not overridden'),
);
