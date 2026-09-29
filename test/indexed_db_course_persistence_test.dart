import 'package:flutter_test/flutter_test.dart';
import 'package:idb_shim/idb_client_memory.dart';
import 'package:slide_book/internals/course/models/course.dart';
import 'package:slide_book/internals/course/models/lesson.dart';
import 'package:slide_book/internals/course/repositories/course_repository.dart';
import 'package:slide_book/internals/database/indexed_db_database.dart';

void main() {
  test('courses round-trip through the IndexedDB database', () async {
    final db = await IndexedDbDatabase.open(
      'test_db',
      storeNames: [CourseRepository.table],
      factory: idbFactoryMemory,
    );
    final repo = CourseRepository(db);

    final course = Course(
      'c1',
      'Linear Algebra',
      DateTime(2026, 1, 1),
      DateTime(2026, 1, 2),
      code: 'MATH 221',
      instructor: 'Prof. Chu',
      lessons: [Lesson('l1', 'Vectors', DateTime(2026, 1, 3))],
    );

    await repo.saveCourse(course);

    final freshRepo = CourseRepository(db);
    final loaded = await freshRepo.load();

    expect(loaded, hasLength(1));
    expect(loaded.single.id, 'c1');
    expect(loaded.single.code, 'MATH 221');
    expect(loaded.single.lessons.single.name, 'Vectors');

    await freshRepo.deleteCourse('c1');
    expect(await freshRepo.load(), isEmpty);

    await db.close();
  });
}
