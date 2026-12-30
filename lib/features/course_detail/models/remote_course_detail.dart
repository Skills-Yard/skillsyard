import '../../../core/utils/course_image_url.dart';
import '../../my_learning/models/course_lesson.dart';

/// A tool taught in the course, with its logo.
class CourseTool {
  const CourseTool({required this.name, required this.image});

  final String name;
  final String image;
}

/// Only the `getCourseBySlug` fields that have a clear home in the existing
/// course detail UI — everything else (FAQ, tags, career opportunities,
/// curriculum PDF, …) isn't rendered yet since there's no
/// existing section for it.
class RemoteCourseDetail {
  const RemoteCourseDetail({
    required this.id,
    required this.title,
    required this.slug,
    required this.description,
    required this.coverImg,
    required this.level,
    required this.duration,
    required this.priceAmount,
    required this.learnings,
    required this.instructorNames,
    this.coverVideo = '',
    this.milestones = const [],
    this.tools = const [],
  });

  factory RemoteCourseDetail.fromJson(Map<String, dynamic> json) {
    final price = json['price'] as Map<String, dynamic>?;
    final overview = json['courseOverview'] as Map<String, dynamic>?;
    final learnings = overview?['learnings'] as List<dynamic>?;
    final curriculum = json['courseCurriculum'] as Map<String, dynamic>?;
    final milestones = curriculum?['milestones'] as List<dynamic>? ?? const [];
    final toolsUsed = json['toolsUsed'] as Map<String, dynamic>?;
    final tools = toolsUsed?['tools'] as List<dynamic>? ?? const [];
    final instructorNames = json['instructorNames'] as List<dynamic>?;

    return RemoteCourseDetail(
      id: json['_id'] as String,
      title: json['title'] as String,
      slug: json['slug'] as String,
      description: json['description'] as String?,
      coverImg: json['coverImg'] as String? ?? '',
      level: json['level'] as String? ?? '',
      duration: json['duration'] as int? ?? 0,
      priceAmount: (price?['amount'] as num?)?.toInt(),
      learnings: learnings?.map((e) => e as String).toList() ?? const [],
      instructorNames: instructorNames?.map((e) => e as String).toList() ?? const [],
      coverVideo: resolveCourseImageUrl(json['coverVideo'] as String? ?? ''),
      milestones: milestones
          .map((e) => CourseMilestone.fromJson(e as Map<String, dynamic>))
          .toList(),
      tools: [
        for (final tool in tools.cast<Map<String, dynamic>>())
          CourseTool(
            name: tool['head'] as String? ?? '',
            image: resolveCourseImageUrl(tool['img'] as String? ?? ''),
          ),
      ],
    );
  }

  final String id;
  final String title;
  final String slug;
  final String? description;
  final String coverImg;
  final String level;
  final int duration;
  final int? priceAmount;
  final List<String> learnings;
  final List<String> instructorNames;

  /// The course's preview video; empty when it has none.
  final String coverVideo;
  final List<CourseMilestone> milestones;
  final List<CourseTool> tools;
}
