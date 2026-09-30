import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:slide_book/internals/course/models/course.dart';
import 'package:slide_book/internals/course/models/elaboration_block.dart';
import 'package:slide_book/internals/course/models/lesson.dart';
import 'package:slide_book/internals/course/models/resource.dart';
import 'package:slide_book/internals/course/models/resource_elaboration.dart';
import 'package:slide_book/internals/course/repositories/course_repository.dart';
import 'package:slide_book/internals/course/repositories/lesson_repository.dart';
import 'package:slide_book/internals/database/sqlite_database.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  // getApplicationSupportDirectory needs a real platform channel, which
  // isn't available under `flutter test`; stub it to a fresh temp dir per
  // test so each one gets its own database file (SqliteDatabase always
  // opens the same file name, and onCreate only runs once per file).
  setUp(() {
    final tempDir = Directory.systemTemp.createTempSync('slide_book_test');
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('plugins.flutter.io/path_provider'),
          (call) async => tempDir.path,
        );
  });

  test('courses round-trip through the sqlite database', () async {
    final db = await SqliteDatabase.open(
      version: 1,
      onCreate: CourseRepository.createSchema,
    );
    final repo = CourseRepository(db);

    final course = Course(
      'c1',
      'Advanced Programming',
      DateTime(2026, 1, 1),
      DateTime(2026, 1, 2),
      code: 'CS 344',
      instructor: 'Prof. Marsh',
    );

    await repo.saveCourse(course);

    final freshRepo = CourseRepository(db);
    final loaded = await freshRepo.load();

    expect(loaded, hasLength(1));
    final loadedCourse = loaded.single;
    expect(loadedCourse.id, 'c1');
    expect(loadedCourse.name, 'Advanced Programming');
    expect(loadedCourse.code, 'CS 344');

    await freshRepo.deleteCourse('c1');
    final afterDelete = await freshRepo.load();
    expect(afterDelete, isEmpty);

    await db.close();
  });

  test('lessons round-trip through the sqlite database', () async {
    final db = await SqliteDatabase.open(
      version: 1,
      onCreate: LessonRepository.createSchema,
    );
    final repo = LessonRepository(db);

    final lesson = Lesson(
      'l1',
      'c1',
      'Lexing',
      DateTime(2026, 1, 3),
      [
        Resource(
          'r1',
          'notes.pdf',
          ResourceType.pdf,
          '/tmp/notes.pdf',
          elaboration: ResourceElaboration(
            language: 'English',
            sections: [
              ElaborationSection(
                title: 'Tokens',
                brief: 'What a token is.',
                blocks: const [
                  MarkdownBlock('A **token** is a lexical unit.'),
                  VisualizationBlock(title: 'Lexer', html: '<div>viz</div>'),
                  ExerciseBlock(title: 'Split it', html: '<div>ex</div>'),
                ],
              ),
              ElaborationSection(title: 'Regexes', brief: 'Later.'),
            ],
          ),
        ),
      ],
    );

    await repo.saveLesson(lesson);

    final freshRepo = LessonRepository(db);
    final loaded = await freshRepo.load();

    expect(loaded, hasLength(1));
    final loadedLesson = loaded.single;
    expect(loadedLesson.id, 'l1');
    expect(loadedLesson.courseId, 'c1');
    final loadedResource = loadedLesson.resources.single;
    expect(loadedResource.name, 'notes.pdf');
    final elaboration = loadedResource.elaboration!;
    expect(elaboration.language, 'English');
    expect(elaboration.sections.first.blocks, hasLength(3));
    expect(elaboration.sections.first.blocks![2], isA<ExerciseBlock>());
    expect(elaboration.sections.last.isGenerated, isFalse);

    await freshRepo.deleteLesson('l1');
    final afterDelete = await freshRepo.load();
    expect(afterDelete, isEmpty);

    await db.close();
  });
}
