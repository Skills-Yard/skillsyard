import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

import '../../../core/network/api_endpoints.dart';
import '../../../core/network/api_exception.dart';

class LessonVideoApi {
  LessonVideoApi(this._dio);

  final Dio _dio;

  Future<String> fetchVideoUrl({required String courseId, required String videoId}) async {
    try {
      final response = await _dio.get(ApiEndpoints.lessonVideoUrl(courseId, videoId));
      final url = _extractUrl(response.data);
      if (url == null || url.isEmpty) {
        if (kDebugMode) debugPrint('LessonVideoApi: no URL found in response ${response.data}');
        throw const ApiException("This lesson's video isn't available right now.");
      }
      return url;
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }

  /// The exact response shape wasn't confirmed ahead of time, so this checks
  /// the field names most REST APIs of this kind use before giving up.
  String? _extractUrl(dynamic data) {
    if (data is String) return data;
    if (data is Map) {
      final nested = data['data'];
      if (nested != null) {
        final fromNested = _extractUrl(nested);
        if (fromNested != null) return fromNested;
      }
      for (final key in const ['url', 'videoUrl', 'signedUrl', 'playbackUrl']) {
        final value = data[key];
        if (value is String && value.isNotEmpty) return value;
      }
    }
    return null;
  }
}
