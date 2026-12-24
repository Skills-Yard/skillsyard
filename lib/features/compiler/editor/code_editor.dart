import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/compiler_language.dart';
import '../theme/compiler_theme.dart';
import 'code_editing_controller.dart';

/// Code editor with a line-number gutter, syntax highlighting and
/// horizontal scrolling (lines never soft-wrap, so the gutter always lines
/// up with the code — the expected behaviour for source code).
class CodeEditor extends StatefulWidget {
  const CodeEditor({
    super.key,
    required this.language,
    required this.controller,
    required this.focusNode,
    required this.undoController,
    required this.textStyle,
    this.onRunShortcut,
  });

  final CompilerLanguage language;
  final CodeEditingController controller;
  final FocusNode focusNode;
  final UndoHistoryController undoController;

  /// Monospace style; its `fontSize` and `height` drive gutter alignment.
  final TextStyle textStyle;
  final VoidCallback? onRunShortcut;

  @override
  State<CodeEditor> createState() => _CodeEditorState();
}

class _CodeEditorState extends State<CodeEditor> {
  final _vertical = ScrollController();
  final _horizontal = ScrollController();

  static const double _lineHeight = 1.6;
  static const double _codePadding = 14;

  @override
  void initState() {
    super.initState();
    // Google Fonts load asynchronously; re-measure glyph width once they do.
    PaintingBinding.instance.systemFonts.addListener(_refresh);
    // The gutter highlights the caret line only while editing.
    widget.focusNode.addListener(_refresh);
  }

  @override
  void dispose() {
    PaintingBinding.instance.systemFonts.removeListener(_refresh);
    widget.focusNode.removeListener(_refresh);
    _vertical.dispose();
    _horizontal.dispose();
    super.dispose();
  }

  void _refresh() {
    if (mounted) setState(() {});
  }

  /// Inserts the language's indent unit, or indents/outdents every selected
  /// line when a range is selected (Tab / Shift+Tab on hardware keyboards).
  void _indent({bool outdent = false}) {
    final controller = widget.controller;
    final value = controller.value;
    final unit = widget.language.indentUnit;
    final selection = value.selection;
    if (!selection.isValid) return;

    if (selection.isCollapsed && !outdent) {
      controller.value = value.replaced(selection, unit);
      return;
    }

    final text = value.text;
    final lineStart = text.lastIndexOf('\n', math.max(0, selection.start - 1)) + 1;
    final effectiveStart = selection.start == 0 ? 0 : lineStart;
    final block = text.substring(effectiveStart, selection.end);
    final lines = block.split('\n');
    final updated = lines
        .map((line) {
          if (!outdent) return line.isEmpty ? line : '$unit$line';
          var remove = 0;
          while (remove < unit.length && remove < line.length && line[remove] == ' ') {
            remove++;
          }
          return line.substring(remove);
        })
        .join('\n');

    final newText = text.replaceRange(effectiveStart, selection.end, updated);
    controller.value = TextEditingValue(
      text: newText,
      selection: selection.isCollapsed
          ? TextSelection.collapsed(offset: math.max(effectiveStart, selection.start - (block.length - updated.length)))
          : TextSelection(baseOffset: effectiveStart, extentOffset: effectiveStart + updated.length),
    );
  }

  double _measureCharWidth(TextStyle style, TextScaler scaler) {
    final painter = TextPainter(
      text: TextSpan(text: 'MMMMMMMMMM', style: style),
      textDirection: TextDirection.ltr,
      textScaler: scaler,
      maxLines: 1,
    )..layout();
    final width = painter.width / 10;
    painter.dispose();
    return width;
  }

  @override
  Widget build(BuildContext context) {
    final scaler = MediaQuery.textScalerOf(context);
    final style = widget.textStyle.copyWith(height: _lineHeight, color: context.ide.textPrimary);
    final strut = StrutStyle.fromTextStyle(style, forceStrutHeight: true);
    final charWidth = _measureCharWidth(style, scaler);
    final lineHeightPx = scaler.scale(style.fontSize ?? 14) * _lineHeight;

    return CallbackShortcuts(
      bindings: {
        const SingleActivator(LogicalKeyboardKey.tab): _indent,
        const SingleActivator(LogicalKeyboardKey.tab, shift: true): () => _indent(outdent: true),
        if (widget.onRunShortcut != null) ...{
          const SingleActivator(LogicalKeyboardKey.enter, control: true): widget.onRunShortcut!,
          const SingleActivator(LogicalKeyboardKey.enter, meta: true): widget.onRunShortcut!,
        },
      },
      child: ValueListenableBuilder<TextEditingValue>(
        valueListenable: widget.controller,
        builder: (context, value, _) {
          final lines = value.text.split('\n');
          final lineCount = lines.length;
          final longestLine = lines.fold<int>(0, (m, l) => math.max(m, l.length));
          final caret = value.selection.isValid ? value.selection.extentOffset.clamp(0, value.text.length) : -1;
          final currentLine = caret < 0 ? -1 : '\n'.allMatches(value.text.substring(0, caret)).length;
          final digits = math.max(2, '$lineCount'.length);
          final gutterWidth = digits * charWidth * 0.95 + 26;

          return LayoutBuilder(
            builder: (context, constraints) {
              final viewportWidth = constraints.maxWidth - gutterWidth;
              final contentWidth = math.max(viewportWidth, longestLine * charWidth + _codePadding * 2 + 24);
              // Fill the viewport so tapping anywhere places the caret.
              final minLines = math.max(1, ((constraints.maxHeight - _codePadding * 2) / lineHeightPx).floor());

              return Scrollbar(
                controller: _vertical,
                child: SingleChildScrollView(
                  controller: _vertical,
                  padding: const EdgeInsets.symmetric(vertical: _codePadding),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _Gutter(
                        width: gutterWidth,
                        lineCount: lineCount,
                        currentLine: widget.focusNode.hasFocus ? currentLine : -1,
                        style: style,
                        strut: strut,
                      ),
                      Expanded(
                        child: SingleChildScrollView(
                          controller: _horizontal,
                          scrollDirection: Axis.horizontal,
                          child: SizedBox(
                            width: contentWidth,
                            child: Padding(
                              padding: const EdgeInsets.symmetric(horizontal: _codePadding),
                              child: TextField(
                                controller: widget.controller,
                                focusNode: widget.focusNode,
                                undoController: widget.undoController,
                                maxLines: null,
                                minLines: minLines,
                                style: style,
                                strutStyle: strut,
                                keyboardType: TextInputType.multiline,
                                textInputAction: TextInputAction.newline,
                                autocorrect: false,
                                enableSuggestions: false,
                                enableIMEPersonalizedLearning: false,
                                smartDashesType: SmartDashesType.disabled,
                                smartQuotesType: SmartQuotesType.disabled,
                                textCapitalization: TextCapitalization.none,
                                cursorColor: context.ide.accent,
                                cursorWidth: 2,
                                scrollPhysics: const NeverScrollableScrollPhysics(),
                                inputFormatters: [AutoIndentFormatter(widget.language)],
                                decoration: const InputDecoration.collapsed(hintText: ''),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}

class _Gutter extends StatelessWidget {
  const _Gutter({
    required this.width,
    required this.lineCount,
    required this.currentLine,
    required this.style,
    required this.strut,
  });

  final double width;
  final int lineCount;
  final int currentLine;
  final TextStyle style;
  final StrutStyle strut;

  @override
  Widget build(BuildContext context) {
    final muted = style.copyWith(color: context.ide.textMuted, fontWeight: FontWeight.w400);
    final active = style.copyWith(color: context.ide.accent, fontWeight: FontWeight.w600);
    final spans = <TextSpan>[
      for (var i = 0; i < lineCount; i++)
        TextSpan(text: i == lineCount - 1 ? '${i + 1}' : '${i + 1}\n', style: i == currentLine ? active : muted),
    ];
    return ExcludeSemantics(
      child: Container(
        width: width,
        padding: const EdgeInsets.only(right: 12),
        child: Text.rich(
          TextSpan(children: spans),
          textAlign: TextAlign.right,
          strutStyle: strut,
          softWrap: false,
        ),
      ),
    );
  }
}
