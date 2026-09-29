import 'package:uuid/uuid.dart';

import 'quiz_question.dart';
import 'resource.dart';
import 'summary_block.dart';

class Lesson {
  String id;

  /// Id of the [Course] this lesson belongs to.
  String courseId;
  String name;
  DateTime date;
  List<Resource> resources;

  /// AI-generated summary for this lesson. Empty until generated.
  List<SummaryBlock> summary;

  /// AI-generated quiz for this lesson. Empty until generated.
  List<QuizQuestion> quiz;

  Lesson(
    this.id,
    this.courseId,
    this.name,
    this.date, [
    List<Resource>? resources,
    List<SummaryBlock>? summary,
    List<QuizQuestion>? quiz,
  ]) : resources = resources ?? [],
       summary = summary ?? [],
       quiz = quiz ?? [];

  static Lesson create(String courseId, String name, {DateTime? date}) {
    final lessonDate = date ?? DateTime.now();
    return Lesson(const Uuid().v4(), courseId, name, lessonDate);
  }

  void addResource(Resource resource) => resources.add(resource);

  void removeResource(String resourceId) =>
      resources.removeWhere((resource) => resource.id == resourceId);

  /// Whether at least one resource has finished processing, meaning a
  /// summary/quiz can be generated and shown for this lesson.
  bool get hasReadyResource =>
      resources.any((r) => r.status == ResourceStatus.ready);

  factory Lesson.fromJson(Map<String, dynamic> json) {
    return Lesson(
      json['id'] as String,
      json['courseId'] as String,
      json['name'] as String,
      DateTime.parse(json['date'] as String),
      (json['resources'] as List)
          .map((r) => Resource.fromJson(r as Map<String, dynamic>))
          .toList(),
      (json['summary'] as List)
          .map((b) => SummaryBlock.fromJson(b as Map<String, dynamic>))
          .toList(),
      (json['quiz'] as List)
          .map((q) => QuizQuestion.fromJson(q as Map<String, dynamic>))
          .toList(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'courseId': courseId,
      'name': name,
      'date': date.toIso8601String(),
      'resources': resources.map((r) => r.toJson()).toList(),
      'summary': summary.map((b) => b.toJson()).toList(),
      'quiz': quiz.map((q) => q.toJson()).toList(),
    };
  }
}
