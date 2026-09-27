import 'package:uuid/uuid.dart';

enum QuestionType { multipleChoice, open }

/// An AI-generated quiz question attached to a [Lesson].
class QuizQuestion {
  String id;
  QuestionType type;
  String text;
  String explanation;
  List<String> options;

  /// Index into [options] of the correct answer. Only set when [type] is
  /// [QuestionType.multipleChoice].
  int? correctOptionIndex;

  QuizQuestion({
    String? id,
    required this.type,
    required this.text,
    required this.explanation,
    List<String>? options,
    this.correctOptionIndex,
  }) : id = id ?? const Uuid().v4(),
       options = options ?? [];

  bool get isMultipleChoice => type == QuestionType.multipleChoice;
}
