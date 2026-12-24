class RemoteCourseSummary {
  const RemoteCourseSummary({
    required this.id,
    required this.title,
    required this.slug,
    required this.coverImg,
    required this.level,
    required this.duration,
    required this.categoryId,
    this.priceAmount,
  });

  factory RemoteCourseSummary.fromJson(Map<String, dynamic> json) {
    final price = json['price'] as Map<String, dynamic>?;
    return RemoteCourseSummary(
      id: json['_id'] as String,
      title: json['title'] as String,
      slug: json['slug'] as String,
      coverImg: json['coverImg'] as String? ?? '',
      level: json['level'] as String? ?? '',
      duration: json['duration'] as int? ?? 0,
      categoryId: json['category'] as String? ?? '',
      priceAmount: (price?['amount'] as num?)?.toInt(),
    );
  }

  final String id;
  final String title;
  final String slug;
  final String coverImg;
  final String level;
  final int duration;
  final String categoryId;
  final int? priceAmount;
}
