/// One piece of content inside an [ElaborationSection].
sealed class ElaborationBlock {
  const ElaborationBlock();

  factory ElaborationBlock.fromJson(Map<String, dynamic> json) {
    switch (json['type'] as String) {
      case 'markdown':
        return MarkdownBlock(json['markdown'] as String);
      case 'visualization':
        return VisualizationBlock(
          title: json['title'] as String? ?? '',
          html: json['html'] as String,
        );
      case 'exercise':
        return ExerciseBlock(
          title: json['title'] as String? ?? '',
          html: json['html'] as String,
        );
      default:
        throw ArgumentError('Unknown ElaborationBlock type: ${json['type']}');
    }
  }

  Map<String, dynamic> toJson();
}

/// Explanatory prose, written in Markdown (with `$…$` / `$$…$$` math).
class MarkdownBlock extends ElaborationBlock {
  const MarkdownBlock(this.markdown);
  final String markdown;

  @override
  Map<String, dynamic> toJson() => {'type': 'markdown', 'markdown': markdown};
}

/// An interactive HTML/CSS/JS fragment that helps visualize a concept.
/// Shown in the Summary tab.
class VisualizationBlock extends ElaborationBlock {
  const VisualizationBlock({required this.title, required this.html});
  final String title;

  /// Body fragment (no `<html>`/`<head>`), rendered inside a sandbox.
  final String html;

  @override
  Map<String, dynamic> toJson() => {'type': 'visualization', 'title': title, 'html': html};
}

/// A self-checking interactive HTML/CSS/JS exercise. Shown in the Questions
/// tab.
class ExerciseBlock extends ElaborationBlock {
  const ExerciseBlock({required this.title, required this.html});
  final String title;

  /// Body fragment (no `<html>`/`<head>`), rendered inside a sandbox.
  final String html;

  @override
  Map<String, dynamic> toJson() => {'type': 'exercise', 'title': title, 'html': html};
}
