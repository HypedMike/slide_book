import 'dart:convert';
import 'dart:ui';

import 'package:markdown/markdown.dart' as md;

import '../shared/theme/app_colors.dart';
import 'models/elaboration_block.dart';
import 'models/resource_elaboration.dart';
import 'services/elaboration_libraries.dart';

/// Builds the HTML pages the lesson's Summary and Questions tabs show in a
/// web view.
///
/// Markdown is rendered into the page itself; every visualization and
/// exercise runs in its own `sandbox="allow-scripts"` iframe (no
/// same-origin access), which reports its height back so it never needs
/// an inner scrollbar. A Content-Security-Policy limits every document to
/// inline code plus the pinned [elaborationLibraries].
abstract final class ElaborationHtml {
  /// The Summary tab: every section's explanation and visualizations.
  static String summary(ResourceElaboration elaboration, AppColors colors) {
    final body = StringBuffer();
    var frameId = 0;
    for (final section in elaboration.sections) {
      body.writeln(
        '<details open><summary><h2>${_escape(section.title)}</h2></summary>'
        '<div class="section-body">',
      );
      final blocks = section.blocks;
      if (blocks == null) {
        body.writeln(
          '<p class="pending">This section hasn’t been written yet.</p>',
        );
      } else {
        for (final block in blocks) {
          switch (block) {
            case MarkdownBlock(:final markdown):
              body.writeln(
                '<div class="prose">${_markdownToHtml(markdown)}</div>',
              );
            case VisualizationBlock(:final title, :final html):
              body.writeln(_frame(frameId++, title, html, colors));
            case ExerciseBlock():
              break;
          }
        }
      }
      body.writeln('</div></details>');
    }
    return _page(body.toString(), colors);
  }

  /// Whether [elaboration] has any exercise to show in the Questions tab.
  static bool hasExercises(ResourceElaboration elaboration) => elaboration
      .sections
      .any((s) => s.blocks?.any((b) => b is ExerciseBlock) ?? false);

  /// The Questions tab: every section's exercises, under its title.
  static String exercises(ResourceElaboration elaboration, AppColors colors) {
    final body = StringBuffer();
    var frameId = 0;
    for (final section in elaboration.sections) {
      final exercises =
          section.blocks?.whereType<ExerciseBlock>().toList() ?? const [];
      if (exercises.isEmpty) continue;
      body.writeln(
        '<details open><summary><h2>${_escape(section.title)}</h2></summary>'
        '<div class="section-body">',
      );
      for (final exercise in exercises) {
        body.writeln(_frame(frameId++, exercise.title, exercise.html, colors));
      }
      body.writeln('</div></details>');
    }
    return _page(body.toString(), colors);
  }

  static final _csp = () {
    final libs = elaborationLibraries.map((l) => l.basePath).join(' ');
    return [
      "default-src 'none'",
      "script-src 'unsafe-inline' 'unsafe-eval' $libs",
      "style-src 'unsafe-inline' $libs",
      'font-src data: $libs',
      'img-src data: blob: $libs',
      "connect-src 'none'",
      "form-action 'none'",
    ].join('; ');
  }();

  static String _themeCss(AppColors colors) {
    final dark = colors.bgNormal.computeLuminance() < 0.5;
    return '''
:root {
  color-scheme: ${dark ? 'dark' : 'light'};
  --bg: ${_hex(colors.bgNormal)};
  --surface: ${_hex(colors.bgAlternative)};
  --text: ${_hex(colors.labelNormal)};
  --strong: ${_hex(colors.labelStrong)};
  --muted: ${_hex(colors.labelAlternative)};
  --border: ${_hex(colors.lineNeutral)};
  --fill: ${_hex(colors.fillAlternative)};
  --accent: ${_hex(colors.primaryNormal)};
  --positive: ${_hex(colors.statusPositive)};
  --negative: ${_hex(colors.statusNegative)};
}
html, body { margin: 0; background: var(--bg); color: var(--text);
  font: 14px/1.65 -apple-system, BlinkMacSystemFont, "Segoe UI", Roboto, "Helvetica Neue", Arial, sans-serif; }
''';
  }

  static String _page(String body, AppColors colors) {
    final dark = colors.bgNormal.computeLuminance() < 0.5;
    final hljsTheme = dark ? 'github-dark' : 'github';
    return '''
<!DOCTYPE html>
<html>
<head>
<meta charset="utf-8">
<meta http-equiv="Content-Security-Policy" content="$_csp">
<meta name="viewport" content="width=device-width, initial-scale=1">
<base target="_blank">
<link rel="stylesheet" href="${katexBasePath}dist/katex.min.css">
<link rel="stylesheet" href="${highlightJsBasePath}styles/$hljsTheme.min.css">
<style>
${_themeCss(colors)}
body { padding: 4px 4px 32px; }
details { border-bottom: 1px solid var(--border); padding: 4px 0 12px; }
summary { display: flex; align-items: center; gap: 8px; cursor: pointer; list-style: none; user-select: none; }
summary::-webkit-details-marker { display: none; }
summary::before { content: ''; flex: none; width: 7px; height: 7px; margin: 0 4px 0 2px;
  border-right: 2px solid var(--muted); border-bottom: 2px solid var(--muted);
  transform: rotate(-45deg); transition: transform .15s; }
details[open] > summary::before { transform: rotate(45deg); }
h2 { color: var(--strong); font-size: 18px; line-height: 1.4; margin: 10px 0; }
.section-body { padding-left: 21px; }
.prose h3, .prose h4 { color: var(--strong); margin: 18px 0 6px; line-height: 1.4; }
.prose h3 { font-size: 15px; } .prose h4 { font-size: 14px; }
.prose p { margin: 8px 0; }
.prose a { color: var(--accent); }
.prose code { background: var(--fill); border-radius: 4px; padding: 1px 4px; font-size: 13px; }
.prose pre { background: var(--fill); border-radius: 8px; padding: 12px; overflow-x: auto; }
.prose pre code { background: none; padding: 0; }
.prose table { border-collapse: collapse; margin: 10px 0; display: block; overflow-x: auto; }
.prose th, .prose td { border: 1px solid var(--border); padding: 6px 10px; text-align: left; }
.prose blockquote { margin: 10px 0; padding: 2px 12px; border-left: 3px solid var(--accent); color: var(--muted); }
.prose .katex-display { overflow-x: auto; overflow-y: hidden; }
figure { margin: 14px 0; }
figcaption { color: var(--muted); font-size: 12.5px; font-weight: 600; margin-bottom: 6px; }
iframe.block { display: block; width: 100%; height: 160px; border: 1px solid var(--border); border-radius: 10px; }
.pending { color: var(--muted); font-style: italic; }
</style>
</head>
<body>
$body
<script src="${katexBasePath}dist/katex.min.js"></script>
<script src="${katexBasePath}dist/contrib/auto-render.min.js"></script>
<script src="${highlightJsBasePath}highlight.min.js"></script>
<script>
window.addEventListener('message', function (e) {
  var d = e.data;
  if (!d || typeof d.slideBookFrame !== 'number') return;
  var f = document.querySelector('iframe[data-frame="' + d.slideBookFrame + '"]');
  if (f && e.source === f.contentWindow) f.style.height = Math.min(Math.max(d.height, 40), 4000) + 'px';
});
try {
  renderMathInElement(document.body, {
    delimiters: [{left: '\$\$', right: '\$\$', display: true}, {left: '\$', right: '\$', display: false}],
    throwOnError: false
  });
} catch (_) {}
try { document.querySelectorAll('.prose pre code').forEach(function (el) { hljs.highlightElement(el); }); } catch (_) {}
</script>
</body>
</html>''';
  }

  /// A sandboxed iframe running one AI-written HTML fragment.
  static String _frame(
    int id,
    String title,
    String fragment,
    AppColors colors,
  ) {
    final doc =
        '''
<!DOCTYPE html>
<html>
<head>
<meta charset="utf-8">
<meta http-equiv="Content-Security-Policy" content="$_csp">
<meta name="viewport" content="width=device-width, initial-scale=1">
<style>
${_themeCss(colors)}
html, body { background: var(--surface); }
body { padding: 14px; }
button, input, select, textarea { font: inherit; color: inherit; }
</style>
</head>
<body>
$fragment
<script>
(function () {
  function report() {
    parent.postMessage({slideBookFrame: $id, height: document.documentElement.scrollHeight}, '*');
  }
  try { new ResizeObserver(report).observe(document.documentElement); } catch (_) {}
  window.addEventListener('load', report);
  report();
})();
</script>
</body>
</html>''';
    final caption = title.trim().isEmpty
        ? ''
        : '<figcaption>${_escape(title)}</figcaption>';
    return '<figure>$caption<iframe class="block" data-frame="$id" sandbox="allow-scripts" '
        'srcdoc="${_escape(doc)}"></iframe></figure>';
  }

  static final _displayMath = RegExp(r'\$\$[\s\S]+?\$\$');
  static final _inlineMath = RegExp(
    r'(?<![\\$])\$(?![\s$])[^\n$]+?(?<![\s\\])\$',
  );
  static final _placeholder = RegExp(r'MATHPLACEHOLDER(\d+)END');

  /// Converts Markdown to HTML, keeping `$…$`/`$$…$$` math verbatim so
  /// Markdown doesn't mangle `_`/`*` inside it (KaTeX renders it later).
  static String _markdownToHtml(String markdown) {
    final math = <String>[];
    String protect(Match m) {
      math.add(m[0]!);
      return 'MATHPLACEHOLDER${math.length - 1}END';
    }

    final protectedMarkdown = markdown
        .replaceAllMapped(_displayMath, protect)
        .replaceAllMapped(_inlineMath, protect);
    final html = md.markdownToHtml(
      protectedMarkdown,
      extensionSet: md.ExtensionSet.gitHubWeb,
    );
    return html.replaceAllMapped(
      _placeholder,
      (m) => _escape(math[int.parse(m[1]!)]),
    );
  }

  static String _escape(String text) => const HtmlEscape().convert(text);

  static String _hex(Color color) =>
      '#${(color.toARGB32() & 0xFFFFFF).toRadixString(16).padLeft(6, '0')}';
}
