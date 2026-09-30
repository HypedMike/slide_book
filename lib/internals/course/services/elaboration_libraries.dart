/// A third-party library that AI-generated visualizations and exercises may
/// load. Only these exact, version-pinned CDN paths are allowed by the
/// sandbox's Content-Security-Policy; everything else must be inline.
class ElaborationLibrary {
  const ElaborationLibrary({
    required this.name,
    required this.basePath,
    required this.usage,
  });

  final String name;

  /// Version-pinned CDN folder, ending in `/`. Everything under it is
  /// allowed (e.g. KaTeX's fonts next to its CSS).
  final String basePath;

  /// How to include it, shown to the model verbatim.
  final String usage;
}

const _cdn = 'https://cdn.jsdelivr.net/npm';

const katexBasePath = '$_cdn/katex@0.16.11/';
const highlightJsBasePath = '$_cdn/@highlightjs/cdn-assets@11.9.0/';

const elaborationLibraries = [
  ElaborationLibrary(
    name: 'KaTeX 0.16.11 (math typesetting)',
    basePath: katexBasePath,
    usage:
        '<link rel="stylesheet" href="${katexBasePath}dist/katex.min.css">'
        '<script src="${katexBasePath}dist/katex.min.js"></script>'
        ' then katex.render(tex, element)',
  ),
  ElaborationLibrary(
    name: 'Chart.js 4.4.1 (charts)',
    basePath: '$_cdn/chart.js@4.4.1/',
    usage: '<script src="$_cdn/chart.js@4.4.1/dist/chart.umd.js"></script>',
  ),
  ElaborationLibrary(
    name: 'D3 7.9.0 (custom data visualizations)',
    basePath: '$_cdn/d3@7.9.0/',
    usage: '<script src="$_cdn/d3@7.9.0/dist/d3.min.js"></script>',
  ),
  ElaborationLibrary(
    name: 'Plotly 2.35.2 (scientific / 3D plots)',
    basePath: '$_cdn/plotly.js-dist-min@2.35.2/',
    usage:
        '<script src="$_cdn/plotly.js-dist-min@2.35.2/plotly.min.js"></script>',
  ),
  ElaborationLibrary(
    name: 'Mermaid 10.9.1 (diagrams: flowcharts, sequence, state, ER)',
    basePath: '$_cdn/mermaid@10.9.1/',
    usage: '<script src="$_cdn/mermaid@10.9.1/dist/mermaid.min.js"></script>',
  ),
  ElaborationLibrary(
    name: 'highlight.js 11.9.0 (code highlighting)',
    basePath: highlightJsBasePath,
    usage:
        '<script src="${highlightJsBasePath}highlight.min.js"></script>',
  ),
  ElaborationLibrary(
    name: 'p5.js 1.9.4 (animations, simulations)',
    basePath: '$_cdn/p5@1.9.4/',
    usage: '<script src="$_cdn/p5@1.9.4/lib/p5.min.js"></script>',
  ),
  ElaborationLibrary(
    name: 'three.js 0.160.0 (3D)',
    basePath: '$_cdn/three@0.160.0/',
    usage:
        '<script type="module">import * as THREE from '
        "'$_cdn/three@0.160.0/build/three.module.min.js';</script>",
  ),
];
