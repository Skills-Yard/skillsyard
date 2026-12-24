import 'package:dio/dio.dart';

import '../../../core/network/api_endpoints.dart';
import '../../../core/network/api_exception.dart';

/// Per-lesson progress signals — these three track a single lesson's own
/// watch session: started, periodic watch-time heartbeat, and finished.
class LessonProgressApi {
  LessonProgressApi(this._dio);

  final Dio _dio;

  /// Called every 15s while a lesson is being watched, reporting watch
  /// progress in seconds.
  Future<void> markInProgress({
    required String courseId,
    required String lessonId,
    required int watchedSeconds,
    required int totalSeconds,
  }) async {
    try {
      await _dio.post(
        ApiEndpoints.lessonInProgress(courseId, lessonId),
        data: {'watched': watchedSeconds, 'total': totalSeconds},
      );
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }

  /// Called every 15s while a direct-file video is playing, reporting watch
  /// position in seconds. Not called for the embed player — Bunny Stream's
  /// iframe gives no playback-position signal to read.
  Future<void> reportVideoProgress({
    required String courseId,
    required String lessonId,
    required int watchedSeconds,
    required int totalSeconds,
  }) async {
    try {
      await _dio.put(
        ApiEndpoints.lessonVideoProgress(courseId, lessonId),
        data: {'watched': watchedSeconds, 'total': totalSeconds},
      );
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }

  /// Called once a lesson's video has played through to the end.
  Future<void> markComplete({required String courseId, required String lessonId}) async {
    try {
      await _dio.post(ApiEndpoints.lessonComplete(courseId, lessonId));
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }
}
