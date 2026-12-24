import 'package:dio/dio.dart';

import '../../../core/network/api_client.dart';
import '../../../core/network/api_exception.dart';
import '../models/search_course_result.dart';

class SearchApi {
  SearchApi._();

  static Future<List<SearchCourseResult>> searchCourses(String query) async {
    try {
      final response = await ApiClient.instance.get(
        '/course/search',
        queryParameters: {'q': query},
      );
      final list = response.data['data'] as List<dynamic>;
      return list.map((e) => SearchCourseResult.fromJson(e as Map<String, dynamic>)).toList();
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }
}
