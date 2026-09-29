import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../database/app_database.dart';
import '../models/course.dart';

/// Persists the course catalogue to [AppDatabase].
///
/// Each course (with its lessons, resources, summary and quiz nested inside)
/// is stored as a single row: a few real columns for the fields callers may
/// want to sort/filter by, plus the full course as a JSON blob so the nested
/// tree doesn't need a five-table join to read back.
///
/// Reads are served from an in-memory cache populated by [load], so the rest
/// of the app (e.g. [CourseStore]) can read synchronously the same way it
/// reads [LocalStorage]. Call [load] once during startup before relying on
/// [courses].
class CourseRepository {
  CourseRepository(this._db);

  static const table = 'courses';

  final AppDatabase _db;
  List<Course> _cache = const [];

  /// Creates the `courses` table. Pass as the `onCreate` callback when
  /// opening the [AppDatabase].
  static Future<void> createSchema(AppDatabase db, int version) async {
    await db.execute('''
      CREATE TABLE IF NOT EXISTS $table (
        id TEXT PRIMARY KEY,
        name TEXT NOT NULL,
        code TEXT,
        instructor TEXT,
        created_at TEXT NOT NULL,
        updated_at TEXT NOT NULL,
        data TEXT NOT NULL
      )
    ''');
  }

  /// The courses loaded by the last [load] call.
  List<Course> get courses => _cache;

  /// Loads every course from disk into the in-memory cache and returns it.
  Future<List<Course>> load() async {
    final rows = await _db.query(table, orderBy: 'created_at ASC');
    _cache = rows
        .map(
          (row) =>
              Course.fromJson(jsonDecode(row['data'] as String) as Map<String, dynamic>),
        )
        .toList();
    return _cache;
  }

  Future<void> saveCourse(Course course) async {
    await _db.insert(table, {
      'id': course.id,
      'name': course.name,
      'code': course.code,
      'instructor': course.instructor,
      'created_at': course.createdAt.toIso8601String(),
      'updated_at': course.updatedAt.toIso8601String(),
      'data': jsonEncode(course.toJson()),
    });
    _cache = [
      for (final c in _cache)
        if (c.id != course.id) c,
      course,
    ];
  }

  Future<void> deleteCourse(String courseId) async {
    await _db.delete(table, where: 'id = ?', whereArgs: [courseId]);
    _cache = _cache.where((c) => c.id != courseId).toList();
  }
}

final courseRepositoryProvider = Provider<CourseRepository>(
  (ref) => throw UnimplementedError('courseRepositoryProvider not overridden'),
);
