/// One lesson's tracking record from the `getCourseLessonProgress(courseId:)`
/// GraphQL query.
///
/// Note: confirmed via direct testing that this currently always returns an
/// empty list — a REST call to `/lesson-progress/.../in-progress` was made
/// for a lesson, returned a real record from the backend's lesson-progress
/// collection, and an immediate re-query of this field for the same course
/// still came back `[]`. This resolver isn't reading the collection the
/// REST endpoints write to (or its filter is broken) — a backend bug, not
/// fixable from the app side.
class LessonProgressRecord {
  const LessonProgressRecord({
    required this.id,
    required this.studentId,
    required this.courseId,
    required this.lessonId,
    required this.milestoneId,
    required this.moduleId,
    required this.status,
    required this.skippedAt,
    required this.skippedReason,
    required this.skippedBy,
    required this.startedAt,
    required this.completedAt,
    required this.timeSpent,
    required this.createdAt,
    required this.updatedAt,
  });

  factory LessonProgressRecord.fromJson(Map<String, dynamic> json) {
    return LessonProgressRecord(
      id: json['_id'] as String? ?? '',
      studentId: json['studentId'] as String? ?? '',
      courseId: json['courseId'] as String? ?? '',
      lessonId: json['lessonId'] as String? ?? '',
      milestoneId: json['milestoneId'] as String? ?? '',
      moduleId: json['moduleId'] as String? ?? '',
      status: json['status'] as String? ?? '',
      skippedAt: json['skippedAt'] as String?,
      skippedReason: json['skippedReason'] as String?,
      skippedBy: json['skippedBy'] as String?,
      startedAt: json['startedAt'] as String?,
      completedAt: json['completedAt'] as String?,
      timeSpent: (json['timeSpent'] as num?)?.toInt() ?? 0,
      createdAt: json['createdAt'] as String?,
      updatedAt: json['updatedAt'] as String?,
    );
  }

  bool get isCompleted => status == 'COMPLETED';

  final String id;
  final String studentId;
  final String courseId;
  final String lessonId;
  final String milestoneId;
  final String moduleId;
  final String status;
  final String? skippedAt;
  final String? skippedReason;
  final String? skippedBy;
  final String? startedAt;
  final String? completedAt;
  final int timeSpent;
  final String? createdAt;
  final String? updatedAt;
}
