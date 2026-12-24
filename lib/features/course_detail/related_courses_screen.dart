import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/utils/responsive.dart';
import '../home/models/course.dart';
import 'widgets/course_list_tile.dart';

class RelatedCoursesScreen extends StatelessWidget {
  const RelatedCoursesScreen({super.key, required this.courseTitle, required this.courses});

  final String courseTitle;
  final List<Course> courses;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(
          courseTitle,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: AppTextStyles.h3,
        ),
      ),
      body: SafeArea(
        child: ResponsiveCenter(
          child: ListView(
            children: [
              SizedBox(height: context.scale(16)),
              Text('Students also bought', style: AppTextStyles.h2),
              SizedBox(height: context.scale(16)),
              for (final course in courses) ...[
                CourseListTile(course: course, showPriceAndBadge: true),
                SizedBox(height: context.scale(20)),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
