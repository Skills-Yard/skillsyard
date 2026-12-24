/// From the `getStudentCourseProgress(courseId:)` GraphQL query — the same
/// shape the REST `/my-courses` response's `progress` object already
/// carries for each enrolled course, fetchable on demand for just one
/// course here instead of the whole list.
///
/// Note: the backend currently throws when a course has no progress record
/// yet (`completionPercentage` is a non-nullable field but the resolver can
/// return null for it) — [GraphqlClient] surfaces that as an [ApiException]
/// rather than crashing, but it means this query fails for courses with no
/// tracked progress until that's fixed server-side.
class CourseProgressSummary {
  const CourseProgressSummary({
    required this.currentMilestoneId,
    required this.currentModuleId,
    required this.currentLessonId,
    required this.completionPercentage,
    required this.lessonsCompleted,
    required this.totalLessons,
    required this.estimatedCompletionDate,
  });

  factory CourseProgressSummary.fromJson(Map<String, dynamic> json) {
    return CourseProgressSummary(
      currentMilestoneId: json['currentMilestoneId'] as String?,
      currentModuleId: json['currentModuleId'] as String?,
      currentLessonId: json['currentLessonId'] as String?,
      completionPercentage: (json['completionPercentage'] as num?)?.toDouble() ?? 0,
      lessonsCompleted: (json['lessonsCompleted'] as num?)?.toInt() ?? 0,
      totalLessons: (json['totalLessons'] as num?)?.toInt() ?? 0,
      estimatedCompletionDate: json['estimatedCompletionDate'] as String?,
    );
  }

  final String? currentMilestoneId;
  final String? currentModuleId;
  final String? currentLessonId;
  final double completionPercentage;
  final int lessonsCompleted;
  final int totalLessons;
  final String? estimatedCompletionDate;
}
