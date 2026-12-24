import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

import '../models/execution_result.dart';

/// SkillsYard self-hosted Judge0 connection settings.
///
/// Values come from the git-ignored `.env` file at the project root:
///
/// ```sh
/// flutter run --dart-define-from-file=.env
/// flutter build apk --release --dart-define-from-file=.env
/// ```
///
/// `.vscode/launch.json` already passes this flag. In Android Studio, add it
/// under Run ▸ Edit Configurations ▸ Additional run args.
class Judge0Config {
  Judge0Config._();

  static const String baseUrl = String.fromEnvironment('JUDGE0_API_URL', defaultValue: 'https://judge.skillsyard.com');

  /// Sent as `X-Auth-Token` (Judge0's AUTHN header).
  static const String authToken = String.fromEnvironment('JUDGE0_TOKEN');

  static Map<String, String> get headers => {
    'Content-Type': 'application/json',
    if (authToken.isNotEmpty) 'X-Auth-Token': authToken,
  };
}

class CompilerException implements Exception {
  const CompilerException(this.message);

  final String message;

  factory CompilerException.fromDio(DioException e) {
    switch (e.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return const CompilerException('The compiler took too long to respond. Check your connection and try again.');
      case DioExceptionType.connectionError:
        return const CompilerException('Couldn\'t reach the compiler service. Check your internet connection.');
      default:
        break;
    }
    final code = e.response?.statusCode;
    if (code == 429) {
      return const CompilerException('Too many runs in a short time. Wait a few seconds and try again.');
    }
    if (code == 401 || code == 403) {
      return const CompilerException('The compiler service rejected the request (unauthorised).');
    }
    if (code == 413) {
      return const CompilerException('Your code is too large to run.');
    }
    final data = e.response?.data;
    if (code == 422 && data is Map && data.isNotEmpty) {
      final first = data.values.first;
      final detail = first is List && first.isNotEmpty ? first.first : first;
      return CompilerException('Invalid submission: $detail');
    }
    if (code != null && code >= 500) {
      return const CompilerException('The compiler service is having trouble right now. Please try again shortly.');
    }
    return const CompilerException('Something went wrong while running your code.');
  }

  @override
  String toString() => message;
}

/// Thrown when the user stops a run; the UI ignores it silently.
class CompilerCancelled implements Exception {
  const CompilerCancelled();
}

class Judge0Api {
  Judge0Api({Dio? dio}) : _dio = dio ?? _createDio();

  final Dio _dio;

  static const _fields = 'token,stdout,stderr,compile_output,message,status,time,memory';
  static const _pollInterval = Duration(milliseconds: 900);
  static const _maxPolls = 25;

  // Deliberately a standalone Dio: the app's auth interceptors must never
  // attach SkillsYard tokens to requests sent to a third-party service.
  static Dio _createDio() {
    final dio = Dio(
      BaseOptions(
        baseUrl: Judge0Config.baseUrl,
        headers: Judge0Config.headers,
        connectTimeout: const Duration(seconds: 15),
        sendTimeout: const Duration(seconds: 20),
        receiveTimeout: const Duration(seconds: 45),
      ),
    );
    if (kDebugMode) {
      dio.interceptors.add(
        InterceptorsWrapper(
          onResponse: (response, handler) {
            debugPrint('[Judge0] ${response.statusCode} ${response.requestOptions.path}');
            handler.next(response);
          },
          onError: (error, handler) {
            debugPrint('[Judge0] ${error.response?.statusCode ?? error.type} ${error.requestOptions.path}');
            handler.next(error);
          },
        ),
      );
    }
    return dio;
  }

  /// Submits [sourceCode] and resolves once Judge0 has a final verdict.
  ///
  /// Uses `wait=true` for a single round trip, then falls back to polling the
  /// submission token if the server returned it still queued/processing.
  Future<ExecutionResult> execute({
    required int languageId,
    required String sourceCode,
    String stdin = '',
    CancelToken? cancelToken,
  }) async {
    try {
      final response = await _dio.post<Map<String, dynamic>>(
        '/submissions',
        queryParameters: {'base64_encoded': 'true', 'wait': 'true', 'fields': _fields},
        data: {
          'language_id': languageId,
          'source_code': base64.encode(utf8.encode(sourceCode)),
          if (stdin.isNotEmpty) 'stdin': base64.encode(utf8.encode(stdin)),
        },
        cancelToken: cancelToken,
      );

      var result = ExecutionResult.fromJson(response.data ?? const {});
      final token = result.token;
      var polls = 0;
      while (result.isPending) {
        if (token == null || polls++ >= _maxPolls) {
          throw const CompilerException('Execution is taking longer than expected. Please try again.');
        }
        await Future<void>.delayed(_pollInterval);
        if (cancelToken?.isCancelled ?? false) throw const CompilerCancelled();
        final poll = await _dio.get<Map<String, dynamic>>(
          '/submissions/$token',
          queryParameters: {'base64_encoded': 'true', 'fields': _fields},
          cancelToken: cancelToken,
        );
        result = ExecutionResult.fromJson(poll.data ?? const {});
      }
      return result;
    } on DioException catch (e) {
      if (CancelToken.isCancel(e)) throw const CompilerCancelled();
      throw CompilerException.fromDio(e);
    }
  }
}
