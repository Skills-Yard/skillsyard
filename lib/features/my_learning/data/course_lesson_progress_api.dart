import '../../../core/network/graphql_client.dart';
import '../models/lesson_progress_record.dart';

class CourseLessonProgressApi {
  CourseLessonProgressApi._();

  static Future<List<LessonProgressRecord>> fetch(String courseId) async {
    final query = 'query { getCourseLessonProgress(courseId: "$courseId") { '
        '_id studentId courseId lessonId milestoneId moduleId status '
        'skippedAt skippedReason skippedBy startedAt completedAt timeSpent '
        'createdAt updatedAt } }';
    final data = await GraphqlClient.query(query);
    final list = data['getCourseLessonProgress'] as List<dynamic>? ?? [];
    return list.map((e) => LessonProgressRecord.fromJson(e as Map<String, dynamic>)).toList();
  }
}
