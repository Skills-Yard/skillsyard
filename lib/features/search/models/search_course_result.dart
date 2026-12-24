class SearchCourseResult {
  const SearchCourseResult({
    required this.id,
    required this.title,
    required this.slug,
    required this.coverImg,
    required this.rating,
    required this.reviewCount,
    required this.priceAmount,
    required this.instructorNames,
  });

  factory SearchCourseResult.fromJson(Map<String, dynamic> json) {
    final price = json['price'] as Map<String, dynamic>?;
    final engagement = json['engagement'] as Map<String, dynamic>?;
    final instructorNames = json['instructorNames'] as List<dynamic>?;

    return SearchCourseResult(
      id: json['_id'] as String,
      title: json['title'] as String,
      slug: json['slug'] as String,
      coverImg: json['coverImg'] as String? ?? '',
      rating: (json['rating'] as num?)?.toDouble() ?? 4.7,
      reviewCount: (engagement?['totalReviews'] as num?)?.toInt() ?? 0,
      priceAmount: (price?['amount'] as num?)?.toInt(),
      instructorNames: instructorNames?.map((e) => e as String).toList() ?? const [],
    );
  }

  final String id;
  final String title;
  final String slug;
  final String coverImg;
  final double rating;
  final int reviewCount;
  final int? priceAmount;
  final List<String> instructorNames;
}
