import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:skillsyard/features/compiler/editor/code_editing_controller.dart';
import 'package:skillsyard/features/compiler/editor/syntax_highlighter.dart';
import 'package:skillsyard/features/compiler/models/compiler_language.dart';
import 'package:skillsyard/features/compiler/models/execution_result.dart';

TextEditingValue _typeNewline(String before, String after, CompilerLanguage language) {
  final old = TextEditingValue(
    text: before + after,
    selection: TextSelection.collapsed(offset: before.length),
  );
  final typed = TextEditingValue(
    text: '$before\n$after',
    selection: TextSelection.collapsed(offset: before.length + 1),
  );
  return AutoIndentFormatter(language).formatEditUpdate(old, typed);
}

void main() {
  group('SyntaxHighlighter', () {
    test('every language pattern compiles and tokenizes its template', () {
      for (final language in CompilerLanguage.values) {
        final tokens = SyntaxHighlighter.forLanguage(language).tokenize(language.template);
        expect(tokens, isNotEmpty, reason: language.name);
        for (var i = 1; i < tokens.length; i++) {
          expect(tokens[i].start, greaterThanOrEqualTo(tokens[i - 1].end), reason: language.name);
        }
      }
    });

    test('python classifies comment, builtin, string and brackets', () {
      const code = '# hi\nprint("x")';
      final tokens = SyntaxHighlighter.forLanguage(CompilerLanguage.python).tokenize(code);
      String text(SyntaxToken t) => code.substring(t.start, t.end);
      expect(tokens.map((t) => (text(t), t.type)), [
        ('# hi', TokenType.comment),
        ('print', TokenType.builtin),
        ('(', TokenType.bracket),
        ('"x"', TokenType.string),
        (')', TokenType.bracket),
      ]);
    });

    test('unterminated strings and comments do not throw', () {
      for (final language in CompilerLanguage.values) {
        SyntaxHighlighter.forLanguage(language).tokenize('"abc\n/* x\n\'\'\' y\n<!-- z');
      }
    });
  });

  group('AutoIndentFormatter', () {
    test('keeps indentation and indents after python colon', () {
      final v = _typeNewline('def f():', '', CompilerLanguage.python);
      expect(v.text, 'def f():\n    ');
      expect(v.selection.baseOffset, v.text.length);
    });

    test('splits braces onto their own lines', () {
      final v = _typeNewline('int main() {', '}', CompilerLanguage.cpp);
      expect(v.text, 'int main() {\n    \n}');
      expect(v.selection.baseOffset, 'int main() {\n    '.length);
    });

    test('indents inside an html opening tag but not void tags', () {
      expect(_typeNewline('  <div>', '</div>', CompilerLanguage.html).text, '  <div>\n    \n  </div>');
      expect(_typeNewline('  <br>', '', CompilerLanguage.html).text, '  <br>\n  ');
    });

    test('colon does not indent in JavaScript', () {
      expect(_typeNewline('  a:', '', CompilerLanguage.javascript).text, '  a:\n  ');
    });
  });

  group('ExecutionResult', () {
    test('decodes line-wrapped base64 and utf8', () {
      final encoded = base64.encode(utf8.encode('héllo ✓\n' * 10));
      final wrapped = [for (var i = 0; i < encoded.length; i += 60) encoded.substring(i, (i + 60).clamp(0, encoded.length))].join('\n');
      final r = ExecutionResult.fromJson({
        'stdout': wrapped,
        'status': {'id': 3, 'description': 'Accepted'},
        'time': '0.012',
        'memory': 3336,
      });
      expect(r.stdout, 'héllo ✓\n' * 10);
      expect(r.isSuccess, isTrue);
      expect(r.formattedTime, '0.012s');
      expect(r.formattedMemory, '3.3 MB');
    });
  });
}
