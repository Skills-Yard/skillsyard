import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/utils/responsive.dart';
import '../models/course.dart';
import 'course_card.dart';

class CourseSection extends StatelessWidget {
  const CourseSection({
    super.key,
    required this.titlePrefix,
    required this.highlight,
    required this.courses,
  });

  final String titlePrefix;
  final String highlight;
  final List<Course> courses;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        RichText(
          text: TextSpan(
            style: AppTextStyles.h2,
            children: [
              TextSpan(text: titlePrefix),
              TextSpan(
                text: highlight,
                style: AppTextStyles.h2.copyWith(color: AppColors.accent),
              ),
            ],
          ),
        ),
        SizedBox(height: context.scale(16)),
        IntrinsicHeight(
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (int i = 0; i < courses.length; i++) ...[
                  if (i != 0) SizedBox(width: context.scale(14)),
                  CourseCard(course: courses[i]),
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }
}
