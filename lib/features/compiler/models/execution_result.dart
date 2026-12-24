import 'dart:convert';

/// Outcome of a Judge0 submission, with base64 fields already decoded.
class ExecutionResult {
  const ExecutionResult({
    required this.statusId,
    required this.statusDescription,
    this.token,
    this.stdout = '',
    this.stderr = '',
    this.compileOutput = '',
    this.message = '',
    this.timeSeconds,
    this.memoryKb,
  });

  factory ExecutionResult.fromJson(Map<String, dynamic> json) {
    final status = (json['status'] as Map?)?.cast<String, dynamic>() ?? const {};
    return ExecutionResult(
      token: json['token'] as String?,
      statusId: (status['id'] as num?)?.toInt() ?? 0,
      statusDescription: status['description'] as String? ?? 'Unknown',
      stdout: _decode(json['stdout']),
      stderr: _decode(json['stderr']),
      compileOutput: _decode(json['compile_output']),
      message: _decode(json['message']),
      timeSeconds: double.tryParse('${json['time']}'),
      memoryKb: (json['memory'] as num?)?.toInt(),
    );
  }

  /// Judge0 base64 output can be line-wrapped (Ruby `encode64`), and program
  /// output may contain invalid UTF-8 — decode defensively.
  static String _decode(Object? value) {
    if (value is! String || value.isEmpty) return '';
    try {
      final cleaned = value.replaceAll(RegExp(r'\s'), '');
      return utf8.decode(base64.decode(cleaned), allowMalformed: true);
    } on FormatException {
      return value;
    }
  }

  final String? token;
  final int statusId;
  final String statusDescription;
  final String stdout;
  final String stderr;
  final String compileOutput;
  final String message;
  final double? timeSeconds;
  final int? memoryKb;

  // https://ce.judge0.com/statuses
  bool get isPending => statusId == 1 || statusId == 2;
  bool get isSuccess => statusId == 3;
  bool get isTimeLimit => statusId == 5;
  bool get isCompileError => statusId == 6;

  bool get hasAnyOutput => stdout.isNotEmpty || stderr.isNotEmpty || compileOutput.isNotEmpty;

  String get displayStatus => switch (statusId) {
    3 => 'Success',
    5 => 'Time limit exceeded',
    6 => 'Compilation error',
    7 || 8 || 9 || 10 || 11 || 12 => 'Runtime error',
    13 => 'Internal error',
    14 => 'Exec format error',
    _ => statusDescription,
  };

  String? get formattedTime => timeSeconds == null ? null : '${timeSeconds!.toStringAsFixed(3)}s';

  String? get formattedMemory {
    final kb = memoryKb;
    if (kb == null) return null;
    if (kb < 1024) return '$kb KB';
    return '${(kb / 1024).toStringAsFixed(1)} MB';
  }
}
