import '../../../core/utils/course_image_url.dart';

class PromotionalCampaign {
  const PromotionalCampaign({
    required this.id,
    required this.title,
    required this.description,
    required this.discountPercent,
    required this.discountCode,
    required this.bannerImage,
    required this.courseId,
    required this.courseSlug,
    required this.categorySlug,
    required this.isActive,
    required this.startDate,
    required this.endDate,
  });

  factory PromotionalCampaign.fromJson(Map<String, dynamic> json) {
    final course = json['course'] as Map<String, dynamic>?;
    final bannerImage = json['bannerImage'] as String? ?? '';
    return PromotionalCampaign(
      id: json['_id'] as String? ?? '',
      title: json['title'] as String? ?? '',
      description: json['description'] as String? ?? '',
      discountPercent: (json['discount'] as num?)?.toInt() ?? 0,
      discountCode: json['discountCode'] as String? ?? '',
      bannerImage: bannerImage.isNotEmpty ? resolveCourseImageUrl(bannerImage) : '',
      courseId: json['courseId'] as String? ?? '',
      courseSlug: course?['slug'] as String? ?? '',
      categorySlug: course?['categorySlug'] as String? ?? '',
      isActive: json['isActive'] as bool? ?? false,
      startDate: DateTime.tryParse(json['startDate'] as String? ?? ''),
      endDate: DateTime.tryParse(json['endDate'] as String? ?? ''),
    );
  }

  /// Whether this campaign is currently live — active flag plus inside its
  /// own start/end window.
  bool isLiveAt(DateTime now) {
    if (!isActive) return false;
    if (startDate != null && now.isBefore(startDate!)) return false;
    if (endDate != null && now.isAfter(endDate!)) return false;
    return true;
  }

  final String id;
  final String title;
  final String description;
  final int discountPercent;
  final String discountCode;
  final String bannerImage;
  final String courseId;
  final String courseSlug;
  final String categorySlug;
  final bool isActive;
  final DateTime? startDate;
  final DateTime? endDate;
}
