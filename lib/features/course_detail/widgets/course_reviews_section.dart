import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/utils/responsive.dart';
import '../course_reviews_screen.dart';
import '../models/course_detail_content.dart';

class CourseReviewsSection extends StatelessWidget {
  const CourseReviewsSection({super.key, required this.content, this.maxVisibleReviews = 3});

  final CourseDetailContent content;
  final int maxVisibleReviews;

  @override
  Widget build(BuildContext context) {
    final breakdown = content.ratingBreakdown;
    final visibleReviews = content.reviews.take(maxVisibleReviews).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Student Feedback', style: AppTextStyles.h2),
        SizedBox(height: context.scale(16)),
        Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Column(
              children: [
                Text(
                  content.course.rating.toStringAsFixed(1),
                  style: AppTextStyles.h1.copyWith(fontSize: 40),
                ),
                Icon(Icons.star, size: context.scale(20), color: AppColors.accent),
              ],
            ),
            SizedBox(width: context.scale(20)),
            Expanded(
              child: Column(
                children: [
                  for (int i = 0; i < breakdown.length; i++)
                    Padding(
                      padding: EdgeInsets.symmetric(vertical: context.scale(3)),
                      child: Row(
                        children: [
                          Text('${5 - i}', style: AppTextStyles.caption),
                          SizedBox(width: context.scale(6)),
                          Expanded(
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(4),
                              child: LinearProgressIndicator(
                                value: breakdown[i],
                                minHeight: context.scale(6),
                                backgroundColor: AppColors.surfaceMuted,
                                valueColor: const AlwaysStoppedAnimation(AppColors.accent),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
        SizedBox(height: context.scale(20)),
        for (final review in visibleReviews) ...[
          _ReviewTile(review: review),
          SizedBox(height: context.scale(16)),
        ],
        OutlinedButton(
          onPressed: () => Navigator.of(context).push(
            MaterialPageRoute(
              builder: (_) => CourseReviewsScreen(course: content.course, content: content),
            ),
          ),
          child: const Text('See More Reviews'),
        ),
      ],
    );
  }
}

class _ReviewTile extends StatelessWidget {
  const _ReviewTile({required this.review});

  final CourseReview review;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        CircleAvatar(
          radius: context.scale(18),
          backgroundColor: AppColors.surfaceMuted,
          child: Text(
            review.name.isNotEmpty ? review.name[0] : '?',
            style: AppTextStyles.bodyText1,
          ),
        ),
        SizedBox(width: context.scale(12)),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(review.name, style: AppTextStyles.h3),
              SizedBox(height: context.scale(2)),
              Row(
                children: [
                  ...List.generate(5, (i) {
                    final filled = i < review.rating.round();
                    return Icon(
                      filled ? Icons.star : Icons.star_border,
                      size: context.scale(14),
                      color: AppColors.accent,
                    );
                  }),
                  SizedBox(width: context.scale(8)),
                  Text(review.timeAgo, style: AppTextStyles.caption),
                ],
              ),
              SizedBox(height: context.scale(6)),
              Text(review.comment, style: AppTextStyles.body),
            ],
          ),
        ),
      ],
    );
  }
}
