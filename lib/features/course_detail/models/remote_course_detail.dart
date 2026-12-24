/// Only the `getCourseBySlug` fields that have a clear home in the existing
/// course detail UI — everything else (FAQ, tags, career opportunities,
/// tools used, curriculum PDF, …) isn't rendered yet since there's no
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
  });

  factory RemoteCourseDetail.fromJson(Map<String, dynamic> json) {
    final price = json['price'] as Map<String, dynamic>?;
    final overview = json['courseOverview'] as Map<String, dynamic>?;
    final learnings = overview?['learnings'] as List<dynamic>?;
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
}
