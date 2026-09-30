import 'elaboration_block.dart';

/// The AI's university-lesson-style explanation of a [Resource].
///
/// Generated in two steps: first an outline (the list of [sections], each
/// with only a [ElaborationSection.brief]), then each section's
/// [ElaborationSection.blocks] one at a time.
class ResourceElaboration {
  ResourceElaboration({required this.language, required this.sections});

  /// Language the lesson is written in, fixed when the outline is made so
  /// that continuing a stopped run stays consistent.
  final String language;
  final List<ElaborationSection> sections;

  bool get isComplete => sections.every((s) => s.isGenerated);

  int get generatedCount => sections.where((s) => s.isGenerated).length;

  factory ResourceElaboration.fromJson(Map<String, dynamic> json) {
    return ResourceElaboration(
      language: json['language'] as String,
      sections: (json['sections'] as List)
          .map((s) => ElaborationSection.fromJson(s as Map<String, dynamic>))
          .toList(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'language': language,
      'sections': sections.map((s) => s.toJson()).toList(),
    };
  }
}

class ElaborationSection {
  ElaborationSection({
    required this.title,
    required this.brief,
    this.blocks,
  });

  final String title;

  /// What the outline planned for this section: goals, key concepts and
  /// which visualizations/exercises fit. Used to generate [blocks].
  final String brief;

  /// The section's content, `null` until it has been generated.
  List<ElaborationBlock>? blocks;

  bool get isGenerated => blocks != null;

  factory ElaborationSection.fromJson(Map<String, dynamic> json) {
    final blocks = json['blocks'] as List?;
    return ElaborationSection(
      title: json['title'] as String,
      brief: json['brief'] as String? ?? '',
      blocks: blocks
          ?.map((b) => ElaborationBlock.fromJson(b as Map<String, dynamic>))
          .toList(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'title': title,
      'brief': brief,
      'blocks': blocks?.map((b) => b.toJson()).toList(),
    };
  }
}
