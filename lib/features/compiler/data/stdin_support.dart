import '../models/compiler_language.dart';

/// Helpers that make program input (stdin) behave like a real terminal,
/// whatever the learner types into the Input tab.
class StdinSupport {
  StdinSupport._();

  static final _lineBreaks = RegExp(r'\r\n?| | |\u0085');
  static final _oddSpaces = RegExp(r'[   -   　\t]');
  static final _invisible = RegExp(r'[​-‍⁠﻿]');

  /// Cleans what the user typed so programs can parse it reliably:
  /// - unifies line endings to `\n`,
  /// - turns non-breaking / exotic spaces from mobile keyboards into plain
  ///   spaces (tabs are kept),
  /// - removes zero-width characters and BOMs,
  /// - replaces smart quotes and dashes some keyboards insert anyway,
  /// - strips trailing spaces on each line (`int("5 ")` style surprises),
  /// - ends with exactly one newline, so `input()`, `cin`, `Scanner`,
  ///   `getline` and `readLine` all see the last value.
  static String normalize(String raw) {
    if (raw.trim().isEmpty) return '';
    var text = raw
        .replaceAll(_lineBreaks, '\n')
        .replaceAllMapped(_oddSpaces, (m) => m[0] == '\t' ? '\t' : ' ')
        .replaceAll(_invisible, '')
        .replaceAll(RegExp('[‘’‚′]'), "'")
        .replaceAll(RegExp('[“”„″]'), '"')
        .replaceAll(RegExp('[‒–—−]'), '-');
    final lines = text.split('\n').map((l) => l.trimRight()).toList();
    while (lines.isNotEmpty && lines.last.isEmpty) {
      lines.removeLast();
    }
    return '${lines.join('\n')}\n';
  }

  /// JavaScript has no built-in console input in Node, so learners who write
  /// `prompt("Name?")` or `require('prompt-sync')()` would get a
  /// ReferenceError / "Cannot find module". This shim makes both read lines
  /// from the Input tab. It is put on the first line (no newline added) so
  /// error line numbers in the user's code stay the same.
  static const _jsPrelude =
      '(function(){var M=require("module"),fs=require("fs"),L=null,i=0;'
      'function n(){if(L===null){var d="";try{d=fs.readFileSync(0,"utf8")}catch(e){}'
      'L=d.split(/\\r?\\n/);if(L.length&&L[L.length-1]==="")L.pop()}'
      'return i<L.length?L[i++]:null}'
      'function p(q,def){if(q!==undefined&&q!==null&&String(q)!=="")'
      '{process.stdout.write(String(q));var v=n();process.stdout.write((v===null?"":v)+"\\n")}'
      'else{v=n()}return v===null&&def!==undefined?String(def):v}'
      'if(typeof globalThis.prompt!=="function")globalThis.prompt=p;'
      'var r=M.prototype.require;M.prototype.require=function(x){'
      'if(x==="prompt-sync")return function(){return p};'
      'if(x==="readline-sync")return{question:function(q){var v=p(q);return v===null?"":v},'
      'questionInt:function(q){return parseInt(p(q),10)},questionFloat:function(q){return parseFloat(p(q))}};'
      'return r.apply(this,arguments)}})();';

  /// Source actually sent to Judge0 for [language].
  static String prepareSource(CompilerLanguage language, String source) {
    if (language == CompilerLanguage.javascript && !source.startsWith('#!')) {
      return '$_jsPrelude$source';
    }
    return source;
  }
}
