import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:slide_book/internals/course/models/course.dart';
import 'package:slide_book/internals/course/models/lesson.dart';
import 'package:slide_book/internals/course/models/quiz_question.dart';
import 'package:slide_book/internals/course/models/resource.dart';
import 'package:slide_book/internals/course/models/summary_block.dart';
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
      [Resource('r1', 'notes.pdf', ResourceType.pdf, '/tmp/notes.pdf')],
      [const SummaryHeading('Intro'), const SummaryTerms(['Token'])],
      [
        QuizQuestion(
          id: 'q1',
          type: QuestionType.multipleChoice,
          text: 'What is a token?',
          explanation: 'A lexical unit.',
          options: const ['A', 'B'],
          correctOptionIndex: 0,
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
    expect(loadedLesson.resources.single.name, 'notes.pdf');
    expect(loadedLesson.summary, hasLength(2));
    expect(loadedLesson.quiz.single.text, 'What is a token?');

    await freshRepo.deleteLesson('l1');
    final afterDelete = await freshRepo.load();
    expect(afterDelete, isEmpty);

    await db.close();
  });
}
