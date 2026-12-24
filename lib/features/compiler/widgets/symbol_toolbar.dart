import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/compiler_language.dart';
import '../theme/compiler_theme.dart';

/// Bar shown above the soft keyboard with the symbols code needs most —
/// they're buried two pages deep on phone keyboards.
class SymbolToolbar extends StatelessWidget {
  const SymbolToolbar({
    super.key,
    required this.language,
    required this.onInsert,
    required this.onTab,
    required this.undoController,
    required this.onDismissKeyboard,
  });

  final CompilerLanguage language;
  final ValueChanged<String> onInsert;
  final VoidCallback onTab;
  final UndoHistoryController undoController;
  final VoidCallback onDismissKeyboard;

  List<String> get _symbols => switch (language) {
    CompilerLanguage.python => const [
      '(',
      ')',
      ':',
      '"',
      "'",
      '[',
      ']',
      '=',
      '{',
      '}',
      '#',
      '+',
      '-',
      '*',
      '/',
      '<',
      '>',
      '_',
      ',',
      '.',
      '%',
      '!',
    ],
    CompilerLanguage.html => const [
      '<',
      '>',
      '/',
      '"',
      '=',
      "'",
      '{',
      '}',
      ':',
      ';',
      '(',
      ')',
      '#',
      '.',
      '-',
      '!',
      '&',
    ],
    CompilerLanguage.sql => const ['(', ')', ';', "'", ',', '*', '=', '<', '>', '.', '_', '%', '-', '+', '"'],
    _ => const [
      '{',
      '}',
      '(',
      ')',
      ';',
      '"',
      "'",
      '[',
      ']',
      '=',
      '<',
      '>',
      '+',
      '-',
      '*',
      '/',
      '&',
      '|',
      '!',
      ':',
      ',',
      '.',
      '_',
      '#',
    ],
  };

  @override
  Widget build(BuildContext context) {
    // TextFieldTapRegion: taps here count as "inside" the editor, so the
    // keyboard stays open while inserting symbols.
    return TextFieldTapRegion(
      child: Container(
        height: 46,
        decoration: BoxDecoration(
          color: context.ide.surface,
          border: Border(top: BorderSide(color: context.ide.border)),
        ),
        child: Row(
          children: [
            _KeyButton(label: '⇥', tooltip: 'Indent', onTap: onTab, wide: true),
            ValueListenableBuilder<UndoHistoryValue>(
              valueListenable: undoController,
              builder: (context, value, _) => Row(
                children: [
                  _KeyButton(
                    icon: Icons.undo_rounded,
                    tooltip: 'Undo',
                    onTap: value.canUndo ? undoController.undo : null,
                  ),
                  _KeyButton(
                    icon: Icons.redo_rounded,
                    tooltip: 'Redo',
                    onTap: value.canRedo ? undoController.redo : null,
                  ),
                ],
              ),
            ),
            Container(width: 1, height: 22, color: context.ide.border),
            Expanded(
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 4),
                children: [for (final s in _symbols) _KeyButton(label: s, onTap: () => onInsert(s))],
              ),
            ),
            Container(width: 1, height: 22, color: context.ide.border),
            _KeyButton(icon: Icons.keyboard_hide_rounded, tooltip: 'Hide keyboard', onTap: onDismissKeyboard),
          ],
        ),
      ),
    );
  }
}

class _KeyButton extends StatelessWidget {
  const _KeyButton({this.label, this.icon, this.tooltip, required this.onTap, this.wide = false});

  final String? label;
  final IconData? icon;
  final String? tooltip;
  final VoidCallback? onTap;
  final bool wide;

  @override
  Widget build(BuildContext context) {
    final enabled = onTap != null;
    final color = enabled ? context.ide.textPrimary : context.ide.textMuted;
    Widget button = Padding(
      padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 6),
      child: Material(
        color: context.ide.surfaceRaised,
        borderRadius: BorderRadius.circular(8),
        child: InkWell(
          canRequestFocus: false,
          borderRadius: BorderRadius.circular(8),
          onTap: enabled
              ? () {
                  HapticFeedback.selectionClick();
                  onTap!();
                }
              : null,
          child: Container(
            constraints: BoxConstraints(minWidth: wide ? 44 : 36),
            alignment: Alignment.center,
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: icon != null
                ? Icon(icon, size: 18, color: color)
                : Text(
                    label!,
                    style: CompilerText.mono(16, color: color, weight: FontWeight.w600),
                  ),
          ),
        ),
      ),
    );
    if (tooltip != null) button = Tooltip(message: tooltip!, child: button);
    return button;
  }
}
