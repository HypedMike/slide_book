import 'dart:convert';

import '../../ai/models/prompt_kind.dart';
import '../models/resource_elaboration.dart';
import 'elaboration_libraries.dart';

/// Prompts for the two elaboration steps: the outline prompts plan the
/// lesson, the section prompts write one planned section.
///
/// Each prompt is a template with `{{placeholder}}` slots (see
/// [PromptKind.placeholders]). The user can override a template in Settings;
/// [defaultTemplate] is what is used otherwise.
abstract final class ElaborationPrompts {
  static const _outlineSystem = r'''
You are an experienced university lecturer. The user will attach study material (a document or an image). Plan a university lesson that explains it thoroughly, as if teaching it in class.

Write every piece of text in {{language}}, whatever the language of the material.

Reply with ONLY a JSON object, no prose and no code fences, in this exact shape:
{"sections": [{"title": "Section title", "brief": "..."}]}

Rules:
- 3 to 8 sections, in teaching order: from motivation and fundamentals to advanced aspects and applications.
- Each "brief" is a plan for that section (4-8 sentences) that another lecturer could follow: the learning goals, the key concepts, definitions, formulas or examples to cover, and which content it will need:
  - which interactive visualizations (if any) would make a concept click, and what they should show;
  - which interactive exercises would test understanding. Tailor them to the subject instead of plain question/answer: e.g. step-by-step derivations or numeric problems with checking for maths and physics, code tracing or fill-in-the-code for computer science, ordering events on a timeline for history, classifying or labelling for biology, applying a rule to a case for law.
- Cover everything important in the material; do not invent topics it does not support, but you may add context a lecturer would give.
''';

  static const _outlineUser =
      'Plan the lesson for the attached material "{{resourceName}}".';

  static const _sectionSystem = r'''
You are an experienced university lecturer writing one section of a lesson about the study material the user attaches. The full lesson plan is given; write ONLY the requested section, following its brief, without repeating other sections.

Write every piece of text (including text inside HTML) in {{language}}.

Reply with ONLY a JSON object, no prose and no code fences, in this exact shape:
{"blocks": [
  {"type": "markdown", "markdown": "..."},
  {"type": "visualization", "title": "...", "html": "..."},
  {"type": "exercise", "title": "...", "html": "..."}
]}

Block types:
- "markdown": the explanation, like a lecturer's notes: clear, rigorous, with definitions, intuition, worked examples. Use GitHub Markdown (headings from ### down, lists, tables, fenced code blocks with a language). Write math as $inline$ or $$display$$ LaTeX. Do not repeat the section title.
- "visualization": an interactive widget that makes a concept easier to understand (e.g. sliders changing a plot, an animated algorithm, a diagram to explore). Placed between markdown blocks where it helps.
- "exercise": an interactive, self-checking exercise tailored to the subject, as planned in the brief. It must check the student's answer, give specific feedback (why it is wrong, a hint), and let them reveal a worked solution. Prefer rich interactions (numeric input with tolerance, step-by-step problems, drag to order, code tracing, labelling) over plain multiple choice. Exercises are shown in a separate "Questions" tab, so make each one understandable on its own.

Rules for "html":
- A fragment for inside <body>: no <!DOCTYPE>, <html>, <head> or <body> tags. Put CSS in a <style> tag and JS in <script> tags inside the fragment.
- Fully self-contained and offline: no fetch/XHR, no external images, fonts or stylesheets, no iframes, no alert/confirm/prompt. The ONLY external resources allowed are these libraries, included exactly like this:
{{libraries}}
- Each fragment runs in its own isolated frame, so do not rely on other blocks.
- Responsive: fill 100% of the available width (no fixed widths wider than 320px); height grows with content; no scrollable inner containers.
- Theme: use these CSS variables for colors so it works in light and dark mode: var(--bg), var(--surface), var(--text), var(--muted), var(--border), var(--accent), var(--positive), var(--negative). The font is inherited.
- Keep each fragment focused and under ~250 lines.

Keep the whole reply under about 9000 words.
''';

  static const _sectionUser = r'''
Material: "{{resourceName}}" (attached).

Lesson plan:
{{plan}}

Write section {{sectionNumber}}: "{{sectionTitle}}".''';

  /// The built-in text of [kind].
  static String defaultTemplate(PromptKind kind) => switch (kind) {
    PromptKind.outlineSystem => _outlineSystem,
    PromptKind.outlineUser => _outlineUser,
    PromptKind.sectionSystem => _sectionSystem,
    PromptKind.sectionUser => _sectionUser,
  };

  /// Replaces every `{{name}}` in [template] with `values[name]`. Unknown
  /// names are left as written, and substituted values are never re-scanned.
  static String render(String template, Map<String, String> values) {
    return template.replaceAllMapped(
      RegExp(r'\{\{(\w+)\}\}'),
      (m) => values[m[1]] ?? m[0]!,
    );
  }

  static String outlineSystemPrompt(
    String language, {
    String? template,
  }) => render(template ?? _outlineSystem, {'language': language});

  static String outlineUserPrompt(String resourceName, {String? template}) =>
      render(template ?? _outlineUser, {'resourceName': resourceName});

  static String sectionSystemPrompt(String language, {String? template}) {
    final libraries = elaborationLibraries
        .map((l) => '  - ${l.name}: ${l.usage}')
        .join('\n');
    return render(template ?? _sectionSystem, {
      'language': language,
      'libraries': libraries,
    });
  }

  static String sectionUserPrompt(
    String resourceName,
    ResourceElaboration elaboration,
    int index, {
    String? template,
  }) {
    final plan = [
      for (final (i, s) in elaboration.sections.indexed)
        {'number': i + 1, 'title': s.title, 'brief': s.brief},
    ];
    return render(template ?? _sectionUser, {
      'resourceName': resourceName,
      'plan': const JsonEncoder.withIndent('  ').convert(plan),
      'sectionNumber': '${index + 1}',
      'sectionTitle': elaboration.sections[index].title,
    });
  }

  static const invalidJsonRetry =
      'Your previous reply was not valid JSON in the requested shape. '
      'Reply again with ONLY the JSON object.';
}
