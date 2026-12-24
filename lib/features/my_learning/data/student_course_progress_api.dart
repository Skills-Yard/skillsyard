import '../../../core/network/graphql_client.dart';
import '../models/course_progress_summary.dart';

class StudentCourseProgressApi {
  StudentCourseProgressApi._();

  static Future<CourseProgressSummary> fetch(String courseId) async {
    final query = 'query { getStudentCourseProgress(courseId: "$courseId") { '
        'currentMilestoneId currentModuleId currentLessonId completionPercentage '
        'lessonsCompleted totalLessons estimatedCompletionDate } }';
    final data = await GraphqlClient.query(query);
    return CourseProgressSummary.fromJson(
      data['getStudentCourseProgress'] as Map<String, dynamic>,
    );
  }
}
