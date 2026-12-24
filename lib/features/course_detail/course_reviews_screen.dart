import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/utils/number_format.dart';
import '../../core/utils/responsive.dart';
import '../home/models/course.dart';
import 'models/course_detail_content.dart';

class CourseReviewsScreen extends StatelessWidget {
  const CourseReviewsScreen({super.key, required this.course, required this.content});

  final Course course;
  final CourseDetailContent content;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(
          course.title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: AppTextStyles.h3,
        ),
      ),
      body: SafeArea(
        child: ResponsiveCenter(
          child: ListView(
            children: [
              SizedBox(height: context.scale(12)),
              Center(
                child: Column(
                  children: [
                    Text('Reviews', style: AppTextStyles.h2),
                    SizedBox(height: context.scale(8)),
                    Text(
                      course.rating.toStringAsFixed(1),
                      style: AppTextStyles.h1.copyWith(fontSize: 34),
                    ),
                    SizedBox(height: context.scale(4)),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: List.generate(5, (i) {
                        final filled = i < course.rating.round();
                        return Icon(
                          filled ? Icons.star : Icons.star_border,
                          size: context.scale(18),
                          color: AppColors.accent,
                        );
                      }),
                    ),
                    SizedBox(height: context.scale(4)),
                    Text('${formatThousands(course.reviewCount)} Ratings', style: AppTextStyles.bodyMuted),
                  ],
                ),
              ),
              SizedBox(height: context.scale(28)),
              for (final review in content.reviews) ...[
                _ReviewCard(review: review),
                SizedBox(height: context.scale(24)),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _ReviewCard extends StatelessWidget {
  const _ReviewCard({required this.review});

  final CourseReview review;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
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
                ],
              ),
            ),
          ],
        ),
        SizedBox(height: context.scale(8)),
        Text(review.comment, style: AppTextStyles.body),
        if (review.instructorReply != null) ...[
          SizedBox(height: context.scale(12)),
          Container(
            width: double.infinity,
            padding: EdgeInsets.all(context.scale(12)),
            decoration: BoxDecoration(
              color: AppColors.surfaceMuted,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: context.scale(10),
                        vertical: context.scale(4),
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.black,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.check_circle, size: context.scale(13), color: AppColors.white),
                          SizedBox(width: context.scale(4)),
                          Text(
                            'Instructor',
                            style: AppTextStyles.caption.copyWith(color: AppColors.white),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(width: context.scale(8)),
                    if (review.replyTimeAgo != null)
                      Text(review.replyTimeAgo!, style: AppTextStyles.caption),
                  ],
                ),
                SizedBox(height: context.scale(8)),
                Text(review.instructorReply!, style: AppTextStyles.body),
              ],
            ),
          ),
        ],
      ],
    );
  }
}
