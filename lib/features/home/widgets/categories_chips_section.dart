import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/utils/responsive.dart';
import '../../categories/categories_screen.dart';
import '../category_courses_screen.dart';
import '../models/course.dart';
import '../models/remote_category.dart';
import '../models/remote_course_summary.dart';

class CategoriesChipsSection extends StatelessWidget {
  const CategoriesChipsSection({super.key, required this.categories, required this.courses});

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
    final firstRow = <RemoteCategory>[];
    final secondRow = <RemoteCategory>[];
    for (var i = 0; i < categories.length; i++) {
      (i.isEven ? firstRow : secondRow).add(categories[i]);
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('Categories', style: AppTextStyles.h2),
            TextButton(
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => CategoriesScreen(categories: categories, courses: courses),
                ),
              ),
              child: const Text('See all'),
            ),
          ],
        ),
        SizedBox(height: context.scale(12)),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Column(
            children: [
              _CategoryChipRow(categories: firstRow, onTap: (c) => _openCategory(context, c)),
              SizedBox(height: context.scale(10)),
              _CategoryChipRow(categories: secondRow, onTap: (c) => _openCategory(context, c)),
            ],
          ),
        ),
      ],
    );
  }
}

class _CategoryChipRow extends StatelessWidget {
  const _CategoryChipRow({required this.categories, required this.onTap});

  final List<RemoteCategory> categories;
  final ValueChanged<RemoteCategory> onTap;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        for (int i = 0; i < categories.length; i++) ...[
          if (i != 0) SizedBox(width: context.scale(10)),
          GestureDetector(
            onTap: () => onTap(categories[i]),
            child: Container(
              padding: EdgeInsets.symmetric(
                horizontal: context.scale(16),
                vertical: context.scale(10),
              ),
              decoration: BoxDecoration(
                border: Border.all(color: AppColors.border),
                borderRadius: BorderRadius.circular(24),
              ),
              child: Text(
                categories[i].icon.isEmpty
                    ? categories[i].title
                    : '${categories[i].icon} ${categories[i].title}',
                style: AppTextStyles.bodyText1,
              ),
            ),
          ),
        ],
      ],
    );
  }
}
