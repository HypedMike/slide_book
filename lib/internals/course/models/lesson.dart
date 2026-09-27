import 'package:uuid/uuid.dart';

import 'quiz_question.dart';
import 'resource.dart';
import 'summary_block.dart';

class Lesson {
  String id;
  String name;
  DateTime date;
  List<Resource> resources;

  /// AI-generated summary for this lesson. Empty until generated.
  List<SummaryBlock> summary;

  /// AI-generated quiz for this lesson. Empty until generated.
  List<QuizQuestion> quiz;

  Lesson(
    this.id,
    this.name,
    this.date, [
    List<Resource>? resources,
    List<SummaryBlock>? summary,
    List<QuizQuestion>? quiz,
  ]) : resources = resources ?? [],
       summary = summary ?? [],
       quiz = quiz ?? [];

  static Lesson create(String name, {DateTime? date}) {
    final lessonDate = date ?? DateTime.now();
    return Lesson(const Uuid().v4(), name, lessonDate);
  }

  void addResource(Resource resource) => resources.add(resource);

  void removeResource(String resourceId) =>
      resources.removeWhere((resource) => resource.id == resourceId);

  /// Whether at least one resource has finished processing, meaning a
  /// summary/quiz can be generated and shown for this lesson.
  bool get hasReadyResource =>
      resources.any((r) => r.status == ResourceStatus.ready);
}
