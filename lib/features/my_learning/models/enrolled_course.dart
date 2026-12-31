import '../../../core/utils/course_image_url.dart';
import '../../home/models/course.dart';
import 'course_lesson.dart';

class EnrolledCourse {
  const EnrolledCourse({
    required this.course,
    required this.completionPercentage,
    required this.lessonsCompleted,
    required this.totalLessons,
    required this.enrollmentStatus,
    required this.milestones,
    required this.estimatedCompletionDate,
  });

  factory EnrolledCourse.fromJson(Map<String, dynamic> json) {
    final courseJson = json['courseId'] as Map<String, dynamic>;
    final progress = json['progress'] as Map<String, dynamic>?;
    final enrollment = json['currentEnrollment'] as Map<String, dynamic>?;
    final instructorNames = courseJson['instructorNames'] as List<dynamic>?;
    final curriculum = courseJson['courseCurriculum'] as Map<String, dynamic>?;
    final milestones = (curriculum?['milestones'] as List<dynamic>? ?? [])
        .map((e) => CourseMilestone.fromJson(e as Map<String, dynamic>))
        .toList();

    return EnrolledCourse(
      milestones: milestones,
      // My Learning only ever shows a course's own basic info (title,
      // image) and its enrollment progress — rating/price/review-count
      // belong to the public catalog card, not an already-purchased
      // course, so they're left at neutral defaults rather than fabricated
      // from fields this screen never displays.
      course: Course(
        title: courseJson['title'] as String,
        instructor: instructorNames != null && instructorNames.isNotEmpty
            ? instructorNames.first as String
            : 'SkillsYard Instructor',
        rating: 0,
        reviewCount: 0,
        image: resolveCourseImageUrl(courseJson['coverImg'] as String? ?? ''),
        slug: courseJson['slug'] as String,
        id: courseJson['_id'] as String,
      ),
      completionPercentage: (progress?['completionPercentage'] as num?)?.toDouble() ?? 0,
      lessonsCompleted: (progress?['lessonsCompleted'] as num?)?.toInt() ?? 0,
      totalLessons: (progress?['totalLessons'] as num?)?.toInt() ?? 0,
      enrollmentStatus: enrollment?['status'] as String? ?? '',
      estimatedCompletionDate: progress?['estimatedCompletionDate'] as String?,
    );
  }

  bool get isCompleted => completionPercentage >= 100;

  final Course course;
  final double completionPercentage;
  final int lessonsCompleted;
  final int totalLessons;
  final String enrollmentStatus;
  final List<CourseMilestone> milestones;
  final String? estimatedCompletionDate;
}
