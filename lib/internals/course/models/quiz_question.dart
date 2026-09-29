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

  factory QuizQuestion.fromJson(Map<String, dynamic> json) {
    return QuizQuestion(
      id: json['id'] as String,
      type: QuestionType.values.byName(json['type'] as String),
      text: json['text'] as String,
      explanation: json['explanation'] as String,
      options: List<String>.from(json['options'] as List),
      correctOptionIndex: json['correctOptionIndex'] as int?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'type': type.name,
      'text': text,
      'explanation': explanation,
      'options': options,
      'correctOptionIndex': correctOptionIndex,
    };
  }
}
