import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/utils/number_format.dart';
import '../../../core/utils/responsive.dart';
import '../../../core/widgets/app_image.dart';
import '../../home/models/course.dart';
import '../course_detail_screen.dart';

/// A vertical course row — thumbnail, title, instructor, rating, and
/// optionally price/Bestseller — used by full-list screens like Instructor
/// profile ("My courses") and "Students also bought — See all".
class CourseListTile extends StatelessWidget {
  const CourseListTile({super.key, required this.course, this.showPriceAndBadge = false});

  final Course course;
  final bool showPriceAndBadge;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => Navigator.of(context).push(
        MaterialPageRoute(builder: (_) => CourseDetailScreen(course: course)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppImage(
            course.image,
            width: context.scale(72),
            height: context.scale(72),
            fit: BoxFit.cover,
            borderRadius: BorderRadius.circular(10),
          ),
          SizedBox(width: context.scale(12)),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  course.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.h3,
                ),
                SizedBox(height: context.scale(4)),
                Text(course.instructor, style: AppTextStyles.caption),
                SizedBox(height: context.scale(4)),
                Row(
                  children: [
                    Text(
                      course.rating.toStringAsFixed(1),
                      style: AppTextStyles.bodyText3.copyWith(
                        color: AppColors.textPrimary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    SizedBox(width: context.scale(4)),
                    Icon(Icons.star, size: context.scale(14), color: AppColors.accent),
                    SizedBox(width: context.scale(4)),
                    Text('(${formatThousands(course.reviewCount)})', style: AppTextStyles.caption),
                  ],
                ),
                if (showPriceAndBadge && course.price.isNotEmpty) ...[
                  SizedBox(height: context.scale(4)),
                  Text(course.price, style: AppTextStyles.h3),
                  if (course.bestseller) ...[
                    SizedBox(height: context.scale(4)),
                    Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: context.scale(8),
                        vertical: context.scale(3),
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.accentSurface,
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        'Bestseller',
                        style: AppTextStyles.caption.copyWith(
                          color: AppColors.accent,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
