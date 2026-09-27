import 'package:uuid/uuid.dart';

import 'lesson.dart';

class Course {
  String id;
  String name;

  /// Short course code, e.g. `CS 344`. `null` when not set.
  String? code;

  /// Instructor name, e.g. `Prof. Elena Marsh`. `null` when not set.
  String? instructor;

  DateTime createdAt;
  DateTime updatedAt;
  List<Lesson> lessons;

  Course(
    this.id,
    this.name,
    this.createdAt,
    this.updatedAt, {
    this.code,
    this.instructor,
    List<Lesson>? lessons,
  }) : lessons = lessons ?? [];

  static Course create(
    String name, {
    String? code,
    String? instructor,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    final creationDate = createdAt ?? DateTime.now();
    final updateDate = updatedAt ?? DateTime.now();
    return Course(
      const Uuid().v4(),
      name,
      creationDate,
      updateDate,
      code: code,
      instructor: instructor,
    );
  }

  void addLesson(Lesson lesson) => lessons.add(lesson);

  void removeLesson(String lessonId) =>
      lessons.removeWhere((lesson) => lesson.id == lessonId);

  /// `code · instructor`, or whichever of the two is set. `null` when
  /// neither is.
  String? get subtitle {
    final parts = [code, instructor].whereType<String>();
    return parts.isEmpty ? null : parts.join(' · ');
  }
}
