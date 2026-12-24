import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/utils/responsive.dart';
import '../../../core/widgets/app_image.dart';
import '../enrolled_course_screen.dart';
import '../models/enrolled_course.dart';

/// A row showing an enrolled course's thumbnail, title, and progress —
/// tapping opens [EnrolledCourseScreen], not the purchase-flow course detail
/// page, since this course is already owned.
class EnrolledCourseTile extends StatelessWidget {
  const EnrolledCourseTile({super.key, required this.enrolled});

  final EnrolledCourse enrolled;

  @override
  Widget build(BuildContext context) {
    final course = enrolled.course;
    final progress = (enrolled.completionPercentage / 100).clamp(0.0, 1.0);

    return GestureDetector(
      onTap: () => Navigator.of(context).push(
        MaterialPageRoute(builder: (_) => EnrolledCourseScreen(enrolled: enrolled)),
      ),
      child: Container(
        padding: EdgeInsets.all(context.scale(12)),
        decoration: BoxDecoration(
          border: Border.all(color: AppColors.divider),
          borderRadius: BorderRadius.circular(14),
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
                  SizedBox(height: context.scale(10)),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: LinearProgressIndicator(
                      value: progress,
                      minHeight: context.scale(6),
                      backgroundColor: AppColors.surfaceMuted,
                      valueColor: const AlwaysStoppedAnimation(AppColors.primary),
                    ),
                  ),
                  SizedBox(height: context.scale(6)),
                  Text(
                    '${enrolled.lessonsCompleted}/${enrolled.totalLessons} lessons · '
                    '${enrolled.completionPercentage.toStringAsFixed(0)}% complete',
                    style: AppTextStyles.caption,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
