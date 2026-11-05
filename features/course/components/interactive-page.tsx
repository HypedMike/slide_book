/**
 * Renders an AI-generated interactive HTML page. Scripts may run, but the iframe has an opaque origin
 * (no same-origin, no top navigation, no forms/popups) and a CSP that blocks every network request,
 * so the page can only draw and react to clicks.
 */
const CSP = "default-src 'none'; script-src 'unsafe-inline'; style-src 'unsafe-inline'; img-src data:; font-src data:";

export function InteractivePage({ html, title }: { html: string; title: string }) {
  const csp = `<meta http-equiv="Content-Security-Policy" content="${CSP}">`;
  const doc = /<head[^>]*>/i.test(html) ? html.replace(/<head[^>]*>/i, (m) => `${m}${csp}`) : `${csp}${html}`;
  return (
    <iframe
      title={title}
      sandbox="allow-scripts"
      referrerPolicy="no-referrer"
      srcDoc={doc}
      className="h-[80vh] min-h-96 w-full resize-y rounded-xl border border-line bg-canvas"
    />
  );
}
