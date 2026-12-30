import '../../../core/network/graphql_client.dart';
import '../../../core/utils/course_image_url.dart';

/// A student's review, as shown on skillsyard.com.
class StudentReview {
  const StudentReview({
    required this.name,
    required this.text,
    this.photo = '',
    this.courseTitle = '',
    this.courseSlug,
  });

  factory StudentReview.fromJson(Map<String, dynamic> json) {
    final course = json['course'] as Map<String, dynamic>?;
    return StudentReview(
      name: (json['name'] as String? ?? '').trim(),
      text: (json['description'] as String? ?? '').trim(),
      photo: resolveCourseImageUrl(json['passportImage'] as String? ?? ''),
      courseTitle: course?['title'] as String? ?? '',
      courseSlug: course?['slug'] as String?,
    );
  }

  final String name;
  final String text;
  final String photo;
  final String courseTitle;

  /// Null when the review isn't tied to one course.
  final String? courseSlug;

  /// "Advance Program in Full Stack Web Development" -> "Full Stack Web Development".
  String get subject => courseTitle.isEmpty
      ? 'SkillsYard student'
      : courseTitle.replaceFirst(
          RegExp(r'^(advance (program|certification)|diploma) in ', caseSensitive: false),
          '',
        );
}

class ReviewsApi {
  ReviewsApi._();

  static Future<List<StudentReview>> fetchReviews() async {
    final data = await GraphqlClient.query(
      '{ getReviews { name passportImage description course { title slug } } }',
    );
    return (data['getReviews'] as List<dynamic>? ?? [])
        .map((e) => StudentReview.fromJson(e as Map<String, dynamic>))
        .where((r) => r.name.isNotEmpty && r.text.isNotEmpty)
        .toList();
  }
}
