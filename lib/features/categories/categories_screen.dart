import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/utils/responsive.dart';
import '../home/category_courses_screen.dart';
import '../home/models/course.dart';
import '../home/models/remote_category.dart';
import '../home/models/remote_course_summary.dart';

class CategoriesScreen extends StatelessWidget {
  const CategoriesScreen({super.key, required this.categories, required this.courses});

  final List<RemoteCategory> categories;
  final List<RemoteCourseSummary> courses;

  void _openCategory(BuildContext context, RemoteCategory category) {
    final coursesInCategory = courses
        .where((c) => c.categoryId == category.id)
        .map(Course.fromRemoteSummary)
        .toList();
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => CategoryCoursesScreen(category: category, courses: coursesInCategory),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text('Categories', style: AppTextStyles.h2),
        actions: [
          IconButton(
            onPressed: () {},
            icon: const Icon(Icons.cast, color: AppColors.textPrimary),
          ),
        ],
      ),
      body: SafeArea(
        child: ResponsiveCenter(
          child: ListView(
            children: [
              for (final category in categories) ...[
                SizedBox(height: context.scale(22)),
                GestureDetector(
                  onTap: () => _openCategory(context, category),
                  child: Text(
                    category.icon.isEmpty ? category.title : '${category.icon}  ${category.title}',
                    style: AppTextStyles.h3,
                  ),
                ),
              ],
              SizedBox(height: context.scale(22)),
            ],
          ),
        ),
      ),
    );
  }
}
