import '../../../core/network/graphql_client.dart';
import '../models/student_enrollment.dart';

class EnrollmentsApi {
  EnrollmentsApi._();

  static const String _query = '{ getAllEnrollmentsOfStudent { _id studentId '
      'courseId { _id title } progress { completionPercentage lessonsCompleted totalLessons } } }';

  static Future<List<StudentEnrollment>> fetchAll() async {
    final data = await GraphqlClient.query(_query);
    final list = data['getAllEnrollmentsOfStudent'] as List<dynamic>? ?? [];
    return list.map((e) => StudentEnrollment.fromJson(e as Map<String, dynamic>)).toList();
  }
}
