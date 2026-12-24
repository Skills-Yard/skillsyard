import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/compiler_language.dart';
import '../theme/compiler_theme.dart';
import 'syntax_highlighter.dart';

/// [TextEditingController] that renders its text with syntax highlighting.
///
/// Tokens are cached per text value, so cursor moves and selection changes
/// don't re-run the tokenizer.
class CodeEditingController extends TextEditingController {
  CodeEditingController({super.text, required CompilerLanguage language})
    : _highlighter = SyntaxHighlighter.forLanguage(language);

  final SyntaxHighlighter _highlighter;

  String? _cachedText;
  List<SyntaxToken> _cachedTokens = const [];

  static TextStyle styleFor(TokenType type, CompilerPalette p) => switch (type) {
    TokenType.comment => TextStyle(color: p.synComment, fontStyle: FontStyle.italic),
    TokenType.string => TextStyle(color: p.synString),
    TokenType.number => TextStyle(color: p.synNumber),
    TokenType.keyword => TextStyle(color: p.synKeyword, fontWeight: FontWeight.w600),
    TokenType.builtin => TextStyle(color: p.synBuiltin, fontWeight: FontWeight.w600),
    TokenType.function => TextStyle(color: p.synFunction),
    TokenType.type => TextStyle(color: p.synType),
    TokenType.bracket => TextStyle(color: p.synBracket),
    TokenType.tag => TextStyle(color: p.synTag),
    TokenType.attribute => TextStyle(color: p.synAttribute),
    TokenType.meta => TextStyle(color: p.synMeta),
  };

  List<SyntaxToken> get _tokens {
    if (_cachedText != text) {
      _cachedTokens = _highlighter.tokenize(text);
      _cachedText = text;
    }
    return _cachedTokens;
  }

  @override
  TextSpan buildTextSpan({required BuildContext context, TextStyle? style, required bool withComposing}) {
    final source = text;
    final palette = context.ide;
    final composing = withComposing && value.isComposingRangeValid ? value.composing : TextRange.empty;
    final children = <TextSpan>[];

    // Emits [start, end) with [tokenStyle], underlining whatever part of it
    // overlaps the IME composing region so keyboards still work correctly.
    void emit(int start, int end, TextStyle? tokenStyle) {
      if (start >= end) return;
      if (!composing.isValid || composing.isCollapsed || composing.end <= start || composing.start >= end) {
        children.add(TextSpan(text: source.substring(start, end), style: tokenStyle));
        return;
      }
      final cStart = composing.start.clamp(start, end);
      final cEnd = composing.end.clamp(start, end);
      const underline = TextStyle(decoration: TextDecoration.underline);
      if (cStart > start) children.add(TextSpan(text: source.substring(start, cStart), style: tokenStyle));
      children.add(TextSpan(text: source.substring(cStart, cEnd), style: tokenStyle?.merge(underline) ?? underline));
      if (cEnd < end) children.add(TextSpan(text: source.substring(cEnd, end), style: tokenStyle));
    }

    var cursor = 0;
    for (final token in _tokens) {
      if (token.start < cursor) continue;
      emit(cursor, token.start, null);
      emit(token.start, token.end, styleFor(token.type, palette));
      cursor = token.end;
    }
    emit(cursor, source.length, null);

    return TextSpan(style: style, children: children);
  }
}

/// Keeps indentation when pressing Enter, indents one level after block
/// openers (`:`, `{`, `(`, `[`, opening HTML tags) and splits `{|}` pairs onto
/// separate lines, like a desktop IDE.
class AutoIndentFormatter extends TextInputFormatter {
  AutoIndentFormatter(this.language);

  final CompilerLanguage language;

  static final _leadingWhitespace = RegExp(r'^[ \t]*');
  static final _openingTag = RegExp(r'<([A-Za-z][\w-]*)(?:\s[^<>]*)?>$');
  static const _voidTags = {
    'area',
    'base',
    'br',
    'col',
    'embed',
    'hr',
    'img',
    'input',
    'link',
    'meta',
    'source',
    'track',
    'wbr',
    '!doctype',
  };
  static const _pairs = {'{': '}', '(': ')', '[': ']'};

  @override
  TextEditingValue formatEditUpdate(TextEditingValue oldValue, TextEditingValue newValue) {
    final selection = newValue.selection;
    if (newValue.text.length != oldValue.text.length + 1 || !selection.isCollapsed) {
      return newValue;
    }
    final caret = selection.baseOffset;
    if (caret < 1 || newValue.text[caret - 1] != '\n') return newValue;
    // Only react to a newline typed at the caret, not pastes or replacements.
    if (newValue.text.replaceRange(caret - 1, caret, '') != oldValue.text) return newValue;

    final before = newValue.text.substring(0, caret - 1);
    final line = before.substring(before.lastIndexOf('\n') + 1);
    final indent = _leadingWhitespace.firstMatch(line)!.group(0)!;
    final trimmed = line.trimRight();
    final after = newValue.text.substring(caret);

    var opens = false;
    var closesImmediately = false;
    if (language == CompilerLanguage.html) {
      final tag = _openingTag.firstMatch(trimmed)?.group(1)?.toLowerCase();
      opens = tag != null && !_voidTags.contains(tag) && !trimmed.endsWith('/>') && !line.contains('</$tag');
      closesImmediately = opens && after.startsWith('</');
    } else if (trimmed.isNotEmpty) {
      final last = trimmed[trimmed.length - 1];
      opens = _pairs.containsKey(last) || (last == ':' && language == CompilerLanguage.python);
      closesImmediately = _pairs.containsKey(last) && after.startsWith(_pairs[last]!);
    }

    final inserted = indent + (opens ? language.indentUnit : '');
    final trailing = closesImmediately ? '\n$indent' : '';
    return TextEditingValue(
      text: newValue.text.replaceRange(caret, caret, inserted + trailing),
      selection: TextSelection.collapsed(offset: caret + inserted.length),
    );
  }
}
