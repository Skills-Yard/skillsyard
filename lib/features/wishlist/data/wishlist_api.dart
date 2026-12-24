import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

import '../../../core/network/api_endpoints.dart';
import '../../../core/network/api_exception.dart';

class WishlistApi {
  WishlistApi(this._dio);

  final Dio _dio;

  Future<void> addToWishlist(String courseId) async {
    try {
      await _dio.post(ApiEndpoints.wishlistCourse(courseId));
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }

  Future<void> removeFromWishlist(String courseId) async {
    try {
      await _dio.delete(ApiEndpoints.wishlistCourse(courseId));
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }

  /// Only the set of wishlisted course ids is needed — the actual course
  /// data (title/image/rating/etc.) comes from the catalog already fetched
  /// for the home screen, not from whatever shape this endpoint's entries
  /// happen to have.
  Future<Set<String>> fetchWishlistedCourseIds() async {
    try {
      final response = await _dio.get(ApiEndpoints.wishlist);
      final list = response.data['data'] as List<dynamic>? ?? [];
      final ids = list.map(_extractCourseId).whereType<String>().toSet();
      if (list.isNotEmpty && ids.isEmpty && kDebugMode) {
        debugPrint('WishlistApi: could not extract course ids from ${response.data}');
      }
      return ids;
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }

  String? _extractCourseId(dynamic item) {
    if (item is String) return item;
    if (item is Map) {
      final courseId = item['courseId'];
      if (courseId is String) return courseId;
      if (courseId is Map) return (courseId['_id'] ?? courseId['id']) as String?;
      return (item['_id'] ?? item['id']) as String?;
    }
    return null;
  }
}
