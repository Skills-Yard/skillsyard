import '../models/compiler_language.dart';

enum TokenType { comment, string, number, keyword, builtin, function, type, bracket, tag, attribute, meta }

class SyntaxToken {
  const SyntaxToken(this.start, this.end, this.type);

  final int start;
  final int end;
  final TokenType type;
}

/// Small regex-driven tokenizer. It is intentionally lexical (no parsing):
/// fast enough to re-run on every keystroke for typical learner programs,
/// and forgiving with half-typed code such as unterminated strings.
class SyntaxHighlighter {
  SyntaxHighlighter._(this._regex, this._types);

  final RegExp _regex;
  final List<TokenType> _types;

  static final Map<CompilerLanguage, SyntaxHighlighter> _cache = {};

  factory SyntaxHighlighter.forLanguage(CompilerLanguage language) =>
      _cache.putIfAbsent(language, () => _build(language));

  List<SyntaxToken> tokenize(String text) {
    final tokens = <SyntaxToken>[];
    for (final match in _regex.allMatches(text)) {
      if (match.end == match.start) continue;
      for (var i = 0; i < _types.length; i++) {
        if (match.group(i + 1) != null) {
          tokens.add(SyntaxToken(match.start, match.end, _types[i]));
          break;
        }
      }
    }
    return tokens;
  }

  static String _words(String list) => '\\b(?:${list.trim().split(RegExp(r'\s+')).join('|')})\\b';

  static const _number = r'\b(?:0[xX][0-9a-fA-F]+|\d+(?:\.\d+)?(?:[eE][+-]?\d+)?)[fFlLuU]*\b';
  static const _call = r'\b[A-Za-z_$][\w$]*(?=\s*\()';
  static const _pascal = r'\b[A-Z][A-Za-z0-9_]*\b';
  static const _brackets = r'[()\[\]{}]';
  static const _cBlockComment = r'//[^\n]*|/\*[\s\S]*?(?:\*/|$)';
  static const _dq = r'"(?:\\.|[^"\\\n])*"?';
  static const _sq = r"'(?:\\.|[^'\\\n])*'?";

  static SyntaxHighlighter _build(CompilerLanguage language) {
    final rules = <(TokenType, String)>[];
    var caseSensitive = true;

    switch (language) {
      case CompilerLanguage.python:
        rules.addAll([
          (TokenType.comment, r'#[^\n]*'),
          (TokenType.string, '"""[\\s\\S]*?(?:"""|\$)|\'\'\'[\\s\\S]*?(?:\'\'\'|\$)|$_dq|$_sq'),
          (TokenType.meta, r'@[A-Za-z_][\w.]*'),
          (
            TokenType.keyword,
            _words(
              'and as assert async await break class continue def del elif else except '
              'finally for from global if import in is lambda nonlocal not or pass raise '
              'return try while with yield match case True False None',
            ),
          ),
          (
            TokenType.builtin,
            _words(
              'print input len range int str float list dict set tuple bool type open '
              'enumerate zip map filter sorted reversed sum min max abs round isinstance '
              'super self cls object Exception ValueError TypeError KeyError IndexError',
            ),
          ),
          (TokenType.number, _number),
          (TokenType.function, _call),
          (TokenType.type, _pascal),
          (TokenType.bracket, _brackets),
        ]);
      case CompilerLanguage.javascript:
        rules.addAll([
          (TokenType.comment, _cBlockComment),
          (TokenType.string, '$_dq|$_sq|`(?:\\\\.|[^`\\\\])*`?'),
          (
            TokenType.keyword,
            _words(
              'break case catch class const continue debugger default delete do else '
              'export extends finally for function if import in instanceof let new return '
              'super switch this throw try typeof var void while with yield async await of '
              'static get set true false null undefined',
            ),
          ),
          (
            TokenType.builtin,
            _words(
              'console Math JSON Object Array String Number Boolean Promise Map Set Date '
              'Error RegExp parseInt parseFloat require module exports process setTimeout '
              'setInterval document window',
            ),
          ),
          (TokenType.number, _number),
          (TokenType.function, _call),
          (TokenType.type, _pascal),
          (TokenType.bracket, _brackets),
        ]);
      case CompilerLanguage.java:
        rules.addAll([
          (TokenType.comment, _cBlockComment),
          (TokenType.string, '"""[\\s\\S]*?(?:"""|\$)|$_dq|$_sq'),
          (TokenType.meta, r'@[A-Za-z_]\w*'),
          (
            TokenType.keyword,
            _words(
              'abstract assert boolean break byte case catch char class const continue '
              'default do double else enum extends final finally float for if implements '
              'import instanceof int interface long native new package private protected '
              'public return short static super switch synchronized this throw throws try '
              'void volatile while var record true false null',
            ),
          ),
          (TokenType.builtin, _words('System out in err println print printf length size')),
          (TokenType.number, _number),
          (TokenType.function, _call),
          (TokenType.type, _pascal),
          (TokenType.bracket, _brackets),
        ]);
      case CompilerLanguage.cpp:
        rules.addAll([
          (TokenType.comment, _cBlockComment),
          (TokenType.meta, r'#[ \t]*[A-Za-z_]+[^\n]*'),
          (TokenType.string, '$_dq|$_sq'),
          (
            TokenType.keyword,
            _words(
              'auto bool break case catch char class const constexpr continue default '
              'delete do double else enum explicit extern false float for friend if inline '
              'int long namespace new nullptr operator private protected public return short '
              'signed sizeof static struct switch template this throw true try typedef '
              'typename union unsigned using virtual void volatile while',
            ),
          ),
          (
            TokenType.builtin,
            _words(
              'std cout cin cerr endl string vector map set unordered_map pair '
              'printf scanf size_t',
            ),
          ),
          (TokenType.number, _number),
          (TokenType.function, _call),
          (TokenType.type, _pascal),
          (TokenType.bracket, _brackets),
        ]);
      case CompilerLanguage.html:
        rules.addAll([
          (TokenType.comment, r'<!--[\s\S]*?(?:-->|$)'),
          (TokenType.meta, r'<![A-Za-z][^>]*>'),
          (TokenType.tag, r'</?[A-Za-z][\w-]*|/?>'),
          (TokenType.attribute, r'\b[A-Za-z_:][\w:.-]*(?=\s*=\s*["\x27])'),
          (
            TokenType.string,
            r'"[^"\n]*"?|'
                "'[^'\\n]*'?",
          ),
        ]);
      case CompilerLanguage.sql:
        caseSensitive = false;
        rules.addAll([
          (TokenType.comment, r'--[^\n]*|/\*[\s\S]*?(?:\*/|$)'),
          (
            TokenType.string,
            r"'(?:''|[^'])*'?|"
                '"(?:""|[^"\\n])*"?',
          ),
          (TokenType.meta, r'(?<=^|\n)[ \t]*\.[a-z]+[^\n]*'),
          (
            TokenType.keyword,
            _words(
              'select from where insert into values update set delete create table drop '
              'alter add primary key foreign references not null unique default and or in '
              'is like between join inner left right outer cross on as order by group '
              'having limit offset distinct union all case when then else end exists '
              'index view autoincrement if asc desc check constraint begin commit '
              'transaction rollback replace',
            ),
          ),
          (TokenType.type, _words('integer int text real blob numeric varchar char boolean date datetime')),
          (
            TokenType.builtin,
            _words(
              'count sum avg min max upper lower length round coalesce ifnull abs '
              'substr trim date time strftime random',
            ),
          ),
          (TokenType.number, _number),
          (TokenType.bracket, r'[()]'),
        ]);
    }

    final pattern = rules.map((r) => '(${r.$2})').join('|');
    return SyntaxHighlighter._(
      RegExp(pattern, caseSensitive: caseSensitive),
      rules.map((r) => r.$1).toList(growable: false),
    );
  }
}
