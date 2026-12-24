import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';

import '../theme/compiler_theme.dart';
import 'panels.dart';

/// Renders the HTML editor's document on-device and surfaces `console.*`
/// messages underneath, so learners can debug their scripts.
class HtmlPreviewPanel extends StatefulWidget {
  const HtmlPreviewPanel({super.key, required this.html, required this.revision});

  final String html;

  /// Bumped on every "Preview" tap; a change reloads the page.
  final int revision;

  @override
  State<HtmlPreviewPanel> createState() => _HtmlPreviewPanelState();
}

class _HtmlPreviewPanelState extends State<HtmlPreviewPanel> {
  late final WebViewController _controller;
  final List<JavaScriptConsoleMessage> _logs = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setBackgroundColor(Colors.white)
      ..setOnConsoleMessage((message) {
        if (!mounted) return;
        setState(() => _logs.add(message));
      })
      ..setNavigationDelegate(
        NavigationDelegate(
          onPageStarted: (_) => mounted ? setState(() => _loading = true) : null,
          onPageFinished: (_) => mounted ? setState(() => _loading = false) : null,
        ),
      );
    _load();
  }

  @override
  void didUpdateWidget(covariant HtmlPreviewPanel oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.revision != widget.revision) _load();
  }

  void _load() {
    _logs.clear();
    _controller.loadHtmlString(widget.html);
  }

  Color _levelColor(JavaScriptLogLevel level) => switch (level) {
    JavaScriptLogLevel.error => context.ide.error,
    JavaScriptLogLevel.warning => context.ide.warning,
    _ => context.ide.textSecondary,
  };

  @override
  Widget build(BuildContext context) {
    return IdePanel(
      child: Column(
        children: [
          PanelHeader(
            icon: Icons.web_rounded,
            title: 'Preview',
            trailing: [
              if (_loading)
                const Padding(
                  padding: EdgeInsets.only(right: 10),
                  child: SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2)),
                ),
              IdeIconButton(icon: Icons.refresh_rounded, tooltip: 'Reload', onPressed: () => setState(_load)),
            ],
          ),
          Expanded(child: WebViewWidget(controller: _controller)),
          if (_logs.isNotEmpty)
            Container(
              constraints: const BoxConstraints(maxHeight: 130),
              decoration: BoxDecoration(
                color: context.ide.editor,
                border: Border(top: BorderSide(color: context.ide.border)),
              ),
              child: ListView.builder(
                primary: false,
                shrinkWrap: true,
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                itemCount: _logs.length,
                itemBuilder: (context, i) {
                  final log = _logs[i];
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 4),
                    child: SelectableText(
                      '› ${log.message}',
                      style: CompilerText.mono(12.5, color: _levelColor(log.level), height: 1.45),
                    ),
                  );
                },
              ),
            ),
        ],
      ),
    );
  }
}
