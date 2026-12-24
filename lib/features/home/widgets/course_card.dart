import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/utils/responsive.dart';
import '../../../core/widgets/app_image.dart';
import '../../course_detail/course_detail_screen.dart';
import '../../wishlist/widgets/wishlist_heart_button.dart';
import '../models/course.dart';

class CourseCard extends StatelessWidget {
  const CourseCard({super.key, required this.course});

  final Course course;

  void _openDetail(BuildContext context) {
    Navigator.of(
      context,
    ).push(MaterialPageRoute(builder: (_) => CourseDetailScreen(course: course)));
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => _openDetail(context),
      child: SizedBox(
        width: context.scale(168),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Stack(
              children: [
                AppImage(
                  course.image,
                  height: context.scale(100),
                  width: double.infinity,
                  fit: BoxFit.cover,
                  borderRadius: BorderRadius.circular(12),
                ),
                if (course.id != null)
                  Positioned(
                    top: context.scale(6),
                    right: context.scale(6),
                    child: WishlistHeartButton(courseId: course.id!),
                  ),
              ],
            ),
            SizedBox(height: context.scale(8)),
            Text(
              course.title,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyles.h3,
            ),
            SizedBox(height: context.scale(2)),
            Text(
              course.instructor,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyles.caption,
            ),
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
                Text('(${_formatCount(course.reviewCount)})', style: AppTextStyles.caption),
              ],
            ),
            // if (course.price.isNotEmpty) ...[
            //   SizedBox(height: context.scale(4)),
            //   Text(course.price, style: AppTextStyles.h3),
            // ],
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
        ),
      ),
    );
  }

  String _formatCount(int count) {
    if (count >= 1000) return '${(count / 1000).toStringAsFixed(1)}k';
    return '$count';
  }
}
