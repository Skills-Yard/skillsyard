import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/utils/course_image_url.dart';
import '../../core/utils/number_format.dart';
import '../../core/utils/responsive.dart';
import '../../core/widgets/app_shimmer.dart';
import '../../core/widgets/shimmer_box.dart';
import '../checkout/widgets/checkout_mixin.dart';
import '../home/models/course.dart';
import 'models/course_detail_content.dart';
import 'models/price_breakdown.dart';
import 'models/remote_course_detail.dart';
import 'provider/course_detail_provider.dart';
import 'related_courses_screen.dart';
import 'widgets/course_curriculum_section.dart';
import 'widgets/course_description_section.dart';
import 'widgets/course_hero.dart';
import 'widgets/course_includes_section.dart';
import 'widgets/course_instructor_section.dart';
import 'widgets/course_learn_section.dart';
import 'widgets/course_list_tile.dart';
import 'widgets/course_plus_banner.dart';
import 'widgets/course_requirements_section.dart';
import 'widgets/course_reviews_section.dart';
import 'widgets/course_sticky_buy_bar.dart';
import 'widgets/promo_applied_banner.dart';

class CourseDetailScreen extends ConsumerWidget {
  const CourseDetailScreen({
    super.key,
    required this.course,
    this.promoCode,
    this.promoDiscountPercent,
  });

  final Course course;

  /// Set when this screen was opened from a live promotional banner — the
  /// buy flow uses this code directly instead of asking for one.
  final String? promoCode;

  /// The campaign's discount %, shown as a line item in the price card so
  /// the actual discounted amount is visible immediately, not only at
  /// checkout.
  final int? promoDiscountPercent;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final slug = course.slug;
    if (slug == null) {
      return _CourseDetailBody(
        course: course,
        content: CourseDetailContent(course),
        promoCode: promoCode,
        promoDiscountPercent: promoDiscountPercent,
      );
    }

    final detail = ref.watch(courseDetailProvider(slug));
    return detail.when(
      data: (remote) {
        final merged = _mergeCourse(course, remote);
        return _CourseDetailBody(
          course: merged,
          content: CourseDetailContent(merged, remote: remote),
          promoCode: promoCode,
          promoDiscountPercent: promoDiscountPercent,
        );
      },
      loading: () => const Scaffold(
        backgroundColor: AppColors.background,
        body: _CourseDetailSkeleton(),
      ),
      // Falls back to the fully-static content rather than an error screen —
      // the summary data we already have is enough to show something.
      error: (error, stackTrace) => _CourseDetailBody(
        course: course,
        content: CourseDetailContent(course),
        promoCode: promoCode,
        promoDiscountPercent: promoDiscountPercent,
      ),
    );
  }

  Course _mergeCourse(Course summary, RemoteCourseDetail remote) {
    return Course(
      title: remote.title,
      instructor: remote.instructorNames.isNotEmpty ? remote.instructorNames.first : summary.instructor,
      rating: summary.rating,
      reviewCount: summary.reviewCount,
      price: remote.priceAmount != null ? '₹${formatThousands(remote.priceAmount!)}.00' : summary.price,
      priceAmount: remote.priceAmount ?? summary.priceAmount,
      image: remote.coverImg.isNotEmpty ? resolveCourseImageUrl(remote.coverImg) : summary.image,
      bestseller: summary.bestseller,
      slug: summary.slug,
      id: remote.id,
    );
  }
}

class _CourseDetailSkeleton extends StatelessWidget {
  const _CourseDetailSkeleton();

  @override
  Widget build(BuildContext context) {
    return AppShimmer(
      child: ListView(
        padding: EdgeInsets.zero,
        physics: const NeverScrollableScrollPhysics(),
        children: [
          AspectRatio(
            aspectRatio: 16 / 9,
            child: ShimmerBox(width: double.infinity, height: double.infinity, borderRadius: BorderRadius.zero),
          ),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: context.pagePadding),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(height: context.scale(20)),
                ShimmerBox(width: context.scale(220), height: context.scale(22)),
                SizedBox(height: context.scale(10)),
                ShimmerBox(width: context.scale(140), height: context.scale(14)),
                SizedBox(height: context.scale(16)),
                ShimmerBox(width: context.scale(100), height: context.scale(26)),
                SizedBox(height: context.scale(16)),
                ShimmerBox(width: double.infinity, height: context.scale(54), borderRadius: BorderRadius.circular(14)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _CourseDetailBody extends ConsumerStatefulWidget {
  const _CourseDetailBody({
    required this.course,
    required this.content,
    this.promoCode,
    this.promoDiscountPercent,
  });

  final Course course;
  final CourseDetailContent content;
  final String? promoCode;
  final int? promoDiscountPercent;

  static const int _maxVisibleRelatedCourses = 3;

  @override
  ConsumerState<_CourseDetailBody> createState() => _CourseDetailBodyState();
}

class _CourseDetailBodyState extends ConsumerState<_CourseDetailBody> with CheckoutMixin {
  @override
  Widget build(BuildContext context) {
    final course = widget.course;
    final content = widget.content;
    final relatedCourses = content.instructorCourses;
    final visibleRelated =
        relatedCourses.take(_CourseDetailBody._maxVisibleRelatedCourses).toList();

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        actions: [
          IconButton(
            onPressed: () {},
            icon: const Icon(Icons.cast, color: AppColors.textPrimary),
          ),
        ],
      ),
      body: ListView(
        padding: EdgeInsets.zero,
        children: [
          if (widget.promoCode != null) PromoAppliedBanner(code: widget.promoCode!),
          CourseHero(
            course: course,
            studentCount: content.studentCount,
            subtitle: content.heroSubtitle,
            promoDiscountPercent: widget.promoDiscountPercent,
            onBuyNow: () => startCheckout(course, promoCode: widget.promoCode),
          ),
          _sectionPadding(
            context,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const CoursePlusBanner(),
                SizedBox(height: context.scale(28)),
                CourseLearnSection(outcomes: content.learningOutcomes),
                SizedBox(height: context.scale(28)),
                CourseIncludesSection(totalLectures: content.totalLectures),
              ],
            ),
          ),
          const Divider(color: AppColors.divider, height: 1),
          _sectionPadding(
            context,
            child: CourseCurriculumSection(content: content),
          ),
          const Divider(color: AppColors.divider, height: 1),
          _sectionPadding(
            context,
            child: CourseRequirementsSection(requirements: content.requirements),
          ),
          const Divider(color: AppColors.divider, height: 1),
          _sectionPadding(
            context,
            child: CourseDescriptionSection(description: content.description),
          ),
          if (relatedCourses.isNotEmpty) ...[
            const Divider(color: AppColors.divider, height: 1),
            _sectionPadding(
              context,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Students also bought', style: AppTextStyles.h2),
                  SizedBox(height: context.scale(16)),
                  for (final related in visibleRelated) ...[
                    CourseListTile(course: related, showPriceAndBadge: true),
                    SizedBox(height: context.scale(20)),
                  ],
                  if (relatedCourses.length > visibleRelated.length)
                    OutlinedButton(
                      onPressed: () => Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => RelatedCoursesScreen(
                            courseTitle: course.title,
                            courses: relatedCourses,
                          ),
                        ),
                      ),
                      child: const Text('See all'),
                    ),
                ],
              ),
            ),
          ],
          const Divider(color: AppColors.divider, height: 1),
          _sectionPadding(
            context,
            child: CourseInstructorSection(content: content),
          ),
          const Divider(color: AppColors.divider, height: 1),
          _sectionPadding(
            context,
            child: CourseReviewsSection(content: content),
          ),
          SizedBox(height: context.scale(24)),
        ],
      ),
      bottomNavigationBar: CourseStickyBuyBar(
        price: course.priceAmount != null
            ? PriceBreakdown.fromBaseAmount(
                course.priceAmount!,
                discountPercent: widget.promoDiscountPercent ?? 0,
              ).totalLabel
            : course.price,
        onBuyNow: () => startCheckout(course, promoCode: widget.promoCode),
      ),
    );
  }

  Widget _sectionPadding(BuildContext context, {required Widget child}) {
    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: context.pagePadding,
        vertical: context.scale(24),
      ),
      child: child,
    );
  }
}
