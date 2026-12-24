/// Languages offered by the in-app compiler.
///
/// [judge0Id] values match the SkillsYard Judge0 server (`GET /languages`).
/// HTML has no Judge0 runtime — it is rendered locally in a WebView.
enum CompilerLanguage {
  python(
    title: 'Python Editor',
    name: 'Python',
    runtime: 'Python 3.8',
    judge0Id: 71,
    fileName: 'main.py',
    indentUnit: '    ',
  ),
  javascript(
    title: 'JavaScript Editor',
    name: 'JavaScript',
    runtime: 'Node.js 12',
    judge0Id: 63,
    fileName: 'main.js',
    indentUnit: '  ',
  ),
  java(
    title: 'Java Compiler',
    name: 'Java',
    runtime: 'OpenJDK 13',
    judge0Id: 62,
    fileName: 'Main.java',
    indentUnit: '    ',
  ),
  cpp(title: 'C++ Compiler', name: 'C++', runtime: 'GCC 9.2', judge0Id: 54, fileName: 'main.cpp', indentUnit: '    '),
  html(
    title: 'HTML Editor',
    name: 'HTML',
    runtime: 'HTML5 / CSS / JS',
    judge0Id: null,
    fileName: 'index.html',
    indentUnit: '  ',
  ),
  sql(title: 'SQL Editor', name: 'SQL', runtime: 'SQLite 3', judge0Id: 82, fileName: 'main.sql', indentUnit: '  ');

  const CompilerLanguage({
    required this.title,
    required this.name,
    required this.runtime,
    required this.judge0Id,
    required this.fileName,
    required this.indentUnit,
  });

  final String title;
  final String name;
  final String runtime;
  final int? judge0Id;
  final String fileName;
  final String indentUnit;

  /// HTML is previewed on-device instead of executed remotely.
  bool get isPreview => judge0Id == null;

  /// Whether the program can read from stdin.
  bool get supportsStdin => !isPreview && this != CompilerLanguage.sql;

  String get template => switch (this) {
    CompilerLanguage.python =>
      '''# Online Python compiler (interpreter)
# Write and run Python online using this editor.

print("Hello, World!")
''',
    CompilerLanguage.javascript =>
      '''// Online JavaScript editor (Node.js)
// Write and run JavaScript online using this editor.

console.log("Hello, World!");
''',
    CompilerLanguage.java =>
      '''// Online Java compiler
// Keep the public class named Main so it compiles.

public class Main {
    public static void main(String[] args) {
        System.out.println("Hello, World!");
    }
}
''',
    CompilerLanguage.cpp =>
      '''// Online C++ compiler
// Write, compile and run C++ online using this editor.

#include <iostream>
using namespace std;

int main() {
    cout << "Hello, World!" << endl;
    return 0;
}
''',
    CompilerLanguage.html =>
      '''<!DOCTYPE html>
<html>
<head>
  <meta name="viewport" content="width=device-width, initial-scale=1" />
  <style>
    body {
      font-family: system-ui, sans-serif;
      display: grid;
      place-items: center;
      min-height: 90vh;
      background: #0b1311;
      color: #e8eef2;
    }
    h1 { color: #34d399; }
  </style>
</head>
<body>
  <div>
    <h1>Hello, World!</h1>
    <p id="msg">Edit the code and tap Preview.</p>
  </div>
  <script>
    document.getElementById("msg").textContent += " 🚀";
  </script>
</body>
</html>
''',
    CompilerLanguage.sql =>
      '''-- Online SQL editor (SQLite)
-- Create tables, insert rows and query them.

CREATE TABLE students (
  id INTEGER PRIMARY KEY,
  name TEXT NOT NULL,
  score INTEGER
);

INSERT INTO students (name, score) VALUES
  ('Asha', 92),
  ('Rohan', 85),
  ('Meera', 78);

.headers on
.mode column
SELECT name, score FROM students ORDER BY score DESC;
''',
  };
}
