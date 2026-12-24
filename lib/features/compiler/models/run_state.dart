import 'execution_result.dart';

sealed class RunState {
  const RunState();
}

class RunIdle extends RunState {
  const RunIdle();
}

class RunInProgress extends RunState {
  const RunInProgress();
}

class RunCompleted extends RunState {
  const RunCompleted(this.result, {this.hint});

  final ExecutionResult result;

  /// Friendly, learner-oriented tip for common mistakes (missing stdin,
  /// wrong Java class name, …).
  final String? hint;

  /// Everything printed, in the order a terminal would show it.
  String get plainText =>
      [result.compileOutput, result.stdout, result.stderr].where((s) => s.isNotEmpty).join('\n').trimRight();
}

class RunFailed extends RunState {
  const RunFailed(this.message);

  final String message;
}
