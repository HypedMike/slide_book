import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../theme/app_tokens.dart';
import '../theme/theme_mode_store.dart';
import 'ds_buttons.dart';

/// Renders a full HTML document (scripts included) in an embedded web
/// view, reloading it whenever [html] changes.
///
/// Linux has no embedded web view, so there it offers to open the page in
/// the system browser instead.
class DSHtmlView extends StatefulWidget {
  const DSHtmlView({super.key, required this.html});

  final String html;

  /// Whether this platform can embed a web view.
  static bool get isSupported =>
      kIsWeb || defaultTargetPlatform != TargetPlatform.linux;

  @override
  State<DSHtmlView> createState() => _DSHtmlViewState();
}

class _DSHtmlViewState extends State<DSHtmlView> {
  InAppWebViewController? _controller;

  @override
  void didUpdateWidget(covariant DSHtmlView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.html != widget.html) {
      _controller?.loadData(data: widget.html, baseUrl: WebUri('about:blank'));
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!DSHtmlView.isSupported) return _OpenInBrowser(html: widget.html);
    return InAppWebView(
      initialData: InAppWebViewInitialData(
        data: widget.html,
        baseUrl: WebUri('about:blank'),
      ),
      initialSettings: InAppWebViewSettings(
        transparentBackground: true,
        // Web: the page runs in an iframe; keep it away from the app's
        // origin (and its stored API key).
        iframeSandbox: {Sandbox.ALLOW_SCRIPTS},
      ),
      onWebViewCreated: (controller) => _controller = controller,
    );
  }
}

class _OpenInBrowser extends ConsumerWidget {
  const _OpenInBrowser({required this.html});

  final String html;

  Future<void> _open() async {
    final dir = await getTemporaryDirectory();
    final file = File(p.join(dir.path, 'slide_book_${html.hashCode}.html'));
    await file.writeAsString(html);
    await launchUrl(Uri.file(file.path));
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = ref.watch(appColorsProvider);
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            'This content can’t be shown inside the app on this platform.',
            textAlign: TextAlign.center,
            style: dsText(weight: FontWeight.w500, size: 13, color: colors.labelAssistive),
          ),
          const SizedBox(height: 12),
          DSButton(
            label: 'Open in browser',
            leadingIcon: Icons.open_in_new,
            size: DSButtonSize.small,
            onPressed: _open,
          ),
        ],
      ),
    );
  }
}
