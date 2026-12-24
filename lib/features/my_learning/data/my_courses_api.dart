import 'package:dio/dio.dart';

import '../../../core/network/api_endpoints.dart';
import '../../../core/network/api_exception.dart';
import '../models/enrolled_course.dart';

class MyCoursesApi {
  MyCoursesApi(this._dio);

  final Dio _dio;

  Future<List<EnrolledCourse>> fetchMyCourses() async {
    try {
      final response = await _dio.get(ApiEndpoints.myCourses);
      final list = response.data['data'] as List<dynamic>;
      return list
          .map((e) => EnrolledCourse.fromJson(e as Map<String, dynamic>))
          .toList();
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }
}
