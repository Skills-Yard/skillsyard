import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/judge0_api.dart';
import '../models/compiler_language.dart';

final judge0ApiProvider = Provider<Judge0Api>((ref) => Judge0Api());

/// In-session scratchpad: code and stdin per language survive leaving the
/// editor or switching languages, until the app is closed.
class CompilerDrafts {
  final Map<CompilerLanguage, String> _code = {};
  final Map<CompilerLanguage, String> _stdin = {};

  String codeFor(CompilerLanguage language) => _code[language] ?? language.template;
  void saveCode(CompilerLanguage language, String code) => _code[language] = code;

  String stdinFor(CompilerLanguage language) => _stdin[language] ?? '';
  void saveStdin(CompilerLanguage language, String stdin) => _stdin[language] = stdin;
}

final compilerDraftsProvider = Provider<CompilerDrafts>((ref) => CompilerDrafts());

class EditorSettings {
  const EditorSettings({this.fontFamily = 'Source Code Pro', this.fontSize = 14});

  static const List<String> fontFamilies = [
    'Source Code Pro',
    'JetBrains Mono',
    'Fira Code',
    'Roboto Mono',
    'IBM Plex Mono',
  ];
  static const double minFontSize = 11;
  static const double maxFontSize = 24;

  final String fontFamily;
  final double fontSize;

  EditorSettings copyWith({String? fontFamily, double? fontSize}) => EditorSettings(
    fontFamily: fontFamily ?? this.fontFamily,
    fontSize: (fontSize ?? this.fontSize).clamp(minFontSize, maxFontSize),
  );
}

final editorSettingsProvider = StateProvider<EditorSettings>((ref) => const EditorSettings());
