/**
 * Renders AI-generated HTML in a fully sandboxed iframe: no scripts, no same-origin access,
 * and a CSP that blocks every network request, so the markup can only draw.
 */
const CSP = "default-src 'none'; style-src 'unsafe-inline'; img-src data:; font-src data:";

const BASE_STYLE = `body{margin:0;padding:16px 18px;background:#0f1115;color:#eceef2;font:14px/1.6 system-ui,sans-serif}
pre,code{font-family:ui-monospace,SFMono-Regular,Menlo,monospace}pre{margin:0;white-space:pre-wrap}`;

export function HtmlVisual({ html, title }: { html: string; title: string }) {
  const doc = `<!doctype html><meta charset="utf-8"><meta http-equiv="Content-Security-Policy" content="${CSP}"><style>${BASE_STYLE}</style>${html}`;
  return (
    <iframe
      title={title}
      sandbox=""
      referrerPolicy="no-referrer"
      srcDoc={doc}
      className="h-64 min-h-32 w-full resize-y overflow-auto rounded-xl border border-line bg-canvas"
    />
  );
}
