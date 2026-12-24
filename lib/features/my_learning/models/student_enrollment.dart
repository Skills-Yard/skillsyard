/// A lean enrollment + progress summary from the `getAllEnrollmentsOfStudent`
/// GraphQL query — no curriculum, just enough to show a course title and a
/// progress number. Not currently usable: the backend's auth guard on this
/// resolver rejects tokens that every other endpoint accepts (confirmed via
/// direct testing), so this is wired up ready to go once that's fixed.
class StudentEnrollment {
  const StudentEnrollment({
    required this.id,
    required this.studentId,
    required this.courseId,
    required this.courseTitle,
    required this.completionPercentage,
    required this.lessonsCompleted,
    required this.totalLessons,
  });

  factory StudentEnrollment.fromJson(Map<String, dynamic> json) {
    final course = json['courseId'] as Map<String, dynamic>?;
    final progress = json['progress'] as Map<String, dynamic>?;
    return StudentEnrollment(
      id: json['_id'] as String? ?? '',
      studentId: json['studentId'] as String? ?? '',
      courseId: course?['_id'] as String? ?? '',
      courseTitle: course?['title'] as String? ?? '',
      completionPercentage: (progress?['completionPercentage'] as num?)?.toDouble() ?? 0,
      lessonsCompleted: (progress?['lessonsCompleted'] as num?)?.toInt() ?? 0,
      totalLessons: (progress?['totalLessons'] as num?)?.toInt() ?? 0,
    );
  }

  final String id;
  final String studentId;
  final String courseId;
  final String courseTitle;
  final double completionPercentage;
  final int lessonsCompleted;
  final int totalLessons;
}
