import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/course.dart';
import '../models/lesson.dart';
import '../models/quiz_question.dart';
import '../models/resource.dart';
import '../models/summary_block.dart';
import '../repositories/course_repository.dart';

/// The user's course catalogue, persisted to disk via [CourseRepository].
///
/// [courseRepositoryProvider] loads every course from the database once
/// during app startup (see `main.dart`), so [build] can read the result
/// synchronously here, the same way [LocalStorage] is read elsewhere. On
/// first run, with nothing in the database yet, this seeds representative
/// data — the same content the "Study Helper" design mock shipped with —
/// and persists it.
class CourseStore extends Notifier<List<Course>> {
  CourseRepository get _repository => ref.read(courseRepositoryProvider);

  @override
  List<Course> build() {
    final stored = ref.watch(courseRepositoryProvider).courses;
    if (stored.isNotEmpty) return stored;

    final seeded = _seedCourses();
    for (final course in seeded) {
      _repository.saveCourse(course);
    }
    return seeded;
  }

  Future<void> addCourse(Course course) async {
    await _repository.saveCourse(course);
    state = [...state, course];
  }

  Future<void> removeCourse(String courseId) async {
    await _repository.deleteCourse(courseId);
    state = state.where((c) => c.id != courseId).toList();
  }

  /// Persists in-place changes made to a course already in [state] (e.g. a
  /// new lesson, resource, summary or quiz) and refreshes the state list.
  Future<void> saveCourse(Course course) async {
    await _repository.saveCourse(course);
    state = [
      for (final c in state)
        if (c.id != course.id) c,
      course,
    ];
  }
}

final courseStoreProvider = NotifierProvider<CourseStore, List<Course>>(
  CourseStore.new,
);

/// Id of the course currently open in the course/lesson/quiz views.
class SelectedCourseStore extends Notifier<String> {
  @override
  String build() => 'adv-prog';

  void select(String courseId) => state = courseId;
}

final selectedCourseStoreProvider =
    NotifierProvider<SelectedCourseStore, String>(SelectedCourseStore.new);

/// The [Course] currently selected, looked up from [courseStoreProvider].
final selectedCourseProvider = Provider<Course?>((ref) {
  final id = ref.watch(selectedCourseStoreProvider);
  final courses = ref.watch(courseStoreProvider);
  for (final course in courses) {
    if (course.id == id) return course;
  }
  return courses.isEmpty ? null : courses.first;
});

/// Id of the lesson currently open in the lesson/quiz views, within the
/// selected course.
class SelectedLessonStore extends Notifier<String?> {
  @override
  String? build() => 'lexing-tokenization';

  void select(String? lessonId) => state = lessonId;
}

final selectedLessonStoreProvider =
    NotifierProvider<SelectedLessonStore, String?>(SelectedLessonStore.new);

/// The [Lesson] currently selected, looked up within [selectedCourseProvider].
final selectedLessonProvider = Provider<Lesson?>((ref) {
  final course = ref.watch(selectedCourseProvider);
  final lessonId = ref.watch(selectedLessonStoreProvider);
  if (course == null || lessonId == null) return null;
  for (final lesson in course.lessons) {
    if (lesson.id == lessonId) return lesson;
  }
  return null;
});

List<Course> _seedCourses() {
  final now = DateTime.now();

  Lesson lesson(String id, String name, DateTime date, [List<Resource>? resources]) =>
      Lesson(id, name, date, resources);

  final advProgLessons = [
    lesson('rust-fundamentals', 'Rust Fundamentals', DateTime(now.year, 9, 3)),
    lesson('ownership-borrowing', 'Ownership & Borrowing', DateTime(now.year, 9, 8)),
    lesson('traits-generics', 'Traits & Generics', DateTime(now.year, 9, 12)),
    lesson('concurrency-in-rust', 'Concurrency in Rust', DateTime(now.year, 9, 17)),
    lesson(
      'compiler-architecture-overview',
      'Compiler Architecture Overview',
      DateTime(now.year, 9, 22),
    ),
    Lesson(
      'lexing-tokenization',
      'Lexing & Tokenization',
      DateTime(now.year, 9, 26),
      [
        Resource(
          'lexer-notes',
          'lexer-notes.pdf',
          ResourceType.pdf,
          '',
          status: ResourceStatus.ready,
        ),
        Resource(
          'grammar-spec',
          'grammar-spec.pdf',
          ResourceType.pdf,
          '',
          status: ResourceStatus.processing,
        ),
        Resource(
          'scanner-slides',
          'scanner-slides.pdf',
          ResourceType.pdf,
          '',
          status: ResourceStatus.error,
        ),
      ],
      _lexingSummary,
      _lexingQuiz,
    ),
    lesson('parsing-recursive-descent', 'Parsing: Recursive Descent', DateTime(now.year, 10, 1)),
    lesson('tree-walking-interpreters', 'Tree-Walking Interpreters', DateTime(now.year, 10, 6)),
    lesson('bytecode-vms', 'Bytecode VMs', DateTime(now.year, 10, 10)),
    lesson(
      'building-a-toy-language',
      'Building a Toy Language: Capstone',
      DateTime(now.year, 10, 15),
    ),
  ];

  return [
    Course(
      'adv-prog',
      'Advanced Programming',
      now,
      now,
      code: 'CS 344',
      instructor: 'Prof. Elena Marsh',
      lessons: advProgLessons,
    ),
    Course(
      'lin-alg',
      'Linear Algebra',
      now,
      now,
      code: 'MATH 221',
      instructor: 'Prof. David Chu',
      lessons: [
        lesson('vectors-spaces', 'Vectors & Spaces', DateTime(now.year, 9, 4)),
        lesson('matrix-operations', 'Matrix Operations', DateTime(now.year, 9, 11)),
        lesson('eigenvalues', 'Eigenvalues', DateTime(now.year, 9, 18)),
        lesson('determinants', 'Determinants', DateTime(now.year, 9, 25)),
        lesson('linear-transformations', 'Linear Transformations', DateTime(now.year, 10, 2)),
        lesson('diagonalization', 'Diagonalization', DateTime(now.year, 10, 9)),
      ],
    ),
    Course(
      'os',
      'Operating Systems',
      now,
      now,
      code: 'CS 310',
      instructor: 'Prof. Amara Bello',
      lessons: [
        lesson('processes-threads', 'Processes & Threads', DateTime(now.year, 9, 5)),
        lesson('scheduling', 'Scheduling', DateTime(now.year, 9, 12)),
        lesson('memory-management', 'Memory Management', DateTime(now.year, 9, 19)),
        lesson('virtual-memory', 'Virtual Memory', DateTime(now.year, 9, 26)),
        lesson('file-systems', 'File Systems', DateTime(now.year, 10, 3)),
        lesson('synchronization', 'Synchronization', DateTime(now.year, 10, 10)),
        lesson('deadlocks', 'Deadlocks', DateTime(now.year, 10, 17)),
        lesson('io-systems', 'I/O Systems', DateTime(now.year, 10, 24)),
      ],
    ),
    Course(
      'db',
      'Database Systems',
      now,
      now,
      code: 'CS 330',
      instructor: 'Prof. Ravi Shah',
      lessons: [
        lesson('relational-model', 'Relational Model', DateTime(now.year, 9, 6)),
        lesson('sql-fundamentals', 'SQL Fundamentals', DateTime(now.year, 9, 13)),
        lesson('normalization', 'Normalization', DateTime(now.year, 9, 20)),
        lesson('indexing', 'Indexing', DateTime(now.year, 9, 27)),
        lesson('transactions', 'Transactions', DateTime(now.year, 10, 4)),
      ],
    ),
    Course(
      'net',
      'Computer Networks',
      now,
      now,
      code: 'CS 305',
      instructor: 'Prof. Lucia Ferrer',
      lessons: [
        lesson('osi-model', 'OSI Model', DateTime(now.year, 9, 7)),
        lesson('tcp-ip', 'TCP/IP', DateTime(now.year, 9, 14)),
        lesson('routing', 'Routing', DateTime(now.year, 9, 21)),
      ],
    ),
  ];
}

final _lexingSummary = <SummaryBlock>[
  const SummaryHeading('What tokenization does'),
  const SummaryParagraph(
    'Tokenization is the first phase of a compiler or interpreter’s '
    'front end. It reads raw source text character by character and groups '
    'those characters into tokens — the smallest meaningful units a '
    'parser can work with, such as identifiers, keywords, numbers and '
    'operators.',
  ),
  const SummaryHeading('Key terms'),
  const SummaryTerms(['Token', 'Lexeme', 'DFA', 'Lookahead', 'Maximal munch']),
  const SummaryHeading('The scanning loop'),
  const SummaryBullets([
    'Read the next character and pick a starting state',
    'Follow transitions until no rule matches further',
    'Emit the longest lexeme matched, tagged with its token type',
    'Skip whitespace and comments between tokens',
  ]),
  const SummaryHeading('Common pitfalls'),
  const SummaryBullets([
    'Forgetting maximal munch and splitting multi-character operators like '
        '"==" into two tokens',
    'Not tracking line and column numbers, which makes later error '
        'messages unusable',
    'Treating keywords as a separate pass instead of a lookup after '
        'scanning an identifier',
  ]),
];

final _lexingQuiz = <QuizQuestion>[
  QuizQuestion(
    id: 'q1',
    type: QuestionType.multipleChoice,
    text:
        'Which data structure is typically used to implement a lexer’s '
        'states?',
    options: const [
      'Deterministic Finite Automaton (DFA)',
      'Binary search tree',
      'Priority heap',
      'Doubly linked list',
    ],
    correctOptionIndex: 0,
    explanation:
        'Lexers are usually implemented as DFAs: each character read moves '
        'the automaton to a new state, and reaching an accepting state '
        'emits a token.',
  ),
  QuizQuestion(
    id: 'q2',
    type: QuestionType.open,
    text: 'Explain the difference between a token and a lexeme.',
    explanation:
        'A lexeme is the raw substring matched in the source (e.g. '
        '"total"), while a token pairs that lexeme with a category, such '
        'as IDENTIFIER, plus any attributes the parser needs.',
  ),
  QuizQuestion(
    id: 'q3',
    type: QuestionType.multipleChoice,
    text: 'What does "maximal munch" mean during scanning?',
    options: const [
      'The scanner always matches the longest possible lexeme at each '
          'position',
      'The scanner stops at the first character it doesn’t recognize',
      'The scanner discards the longest token it finds',
      'The scanner reads the entire file into memory at once',
    ],
    correctOptionIndex: 0,
    explanation:
        'When multiple rules could match, the scanner picks the longest '
        'matching lexeme, so "==" is read as one token rather than two '
        '"=" tokens.',
  ),
  QuizQuestion(
    id: 'q4',
    type: QuestionType.open,
    text: 'Why is whitespace usually discarded during tokenization?',
    explanation:
        'Whitespace only separates tokens in most languages and carries '
        'no meaning for the grammar, so dropping it keeps the token '
        'stream simpler for the parser (Python-style significant '
        'indentation is a notable exception).',
  ),
  QuizQuestion(
    id: 'q5',
    type: QuestionType.multipleChoice,
    text: 'Which of these is not a typical token type?',
    options: const [
      'Identifier',
      'Keyword',
      'Abstract syntax tree node',
      'Numeric literal',
    ],
    correctOptionIndex: 2,
    explanation:
        'AST nodes are built by the parser from a sequence of tokens; '
        'they aren’t produced by the lexer itself.',
  ),
  QuizQuestion(
    id: 'q6',
    type: QuestionType.open,
    text: 'Describe one way a lexer can recover from an invalid character.',
    explanation:
        'A common approach is to emit an error token covering the '
        'offending character, report it as a diagnostic, and skip ahead '
        'one character so scanning can continue and surface further '
        'errors in the same pass.',
  ),
];
