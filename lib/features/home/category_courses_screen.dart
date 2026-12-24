import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/utils/responsive.dart';
import '../course_detail/widgets/course_list_tile.dart';
import 'models/course.dart';
import 'models/remote_category.dart';

class CategoryCoursesScreen extends StatelessWidget {
  const CategoryCoursesScreen({super.key, required this.category, required this.courses});

  final RemoteCategory category;
  final List<Course> courses;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: Text(category.title, style: AppTextStyles.h3)),
      body: SafeArea(
        child: ResponsiveCenter(
          child: courses.isEmpty
              ? Center(
                  child: Text('No courses in this category yet.', style: AppTextStyles.bodyMuted),
                )
              : ListView(
                  children: [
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
