import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../features/home/category_courses_screen.dart';
import '../../features/home/data/catalog_api.dart';
import '../../features/home/models/course.dart';
import '../../features/home/models/remote_category.dart';
import '../../features/home/provider/catalog_provider.dart';
import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';
import '../utils/responsive.dart';
import 'app_shimmer.dart';
import 'shimmer_box.dart';

/// Renders the real category list (via [catalogProvider]) and, on tap,
/// opens [CategoryCoursesScreen] filtered to that category.
class CategoryList extends ConsumerWidget {
  const CategoryList({super.key, this.showChevron = false});

  final bool showChevron;

  void _openCategory(BuildContext context, Catalog catalog, RemoteCategory category) {
    final coursesInCategory = catalog.courses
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
  Widget build(BuildContext context, WidgetRef ref) {
    final catalog = ref.watch(catalogProvider);

    return catalog.when(
      data: (data) {
        final categories = data.categories;
        return Column(
          children: [
            for (final category in categories) ...[
              InkWell(
                onTap: () => _openCategory(context, data, category),
                child: Padding(
                  padding: EdgeInsets.symmetric(vertical: context.scale(14)),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          category.icon.isEmpty
                              ? category.title
                              : '${category.icon}  ${category.title}',
                          style: AppTextStyles.h3,
                        ),
                      ),
                      if (showChevron)
                        const Icon(Icons.chevron_right, color: AppColors.textMuted),
                    ],
                  ),
                ),
              ),
              if (category != categories.last) const Divider(color: AppColors.divider, height: 1),
            ],
          ],
        );
      },
      loading: () => AppShimmer(
        child: Column(
          children: [
            for (int i = 0; i < 5; i++) ...[
              Padding(
                padding: EdgeInsets.symmetric(vertical: context.scale(14)),
                child: Row(
                  children: [
                    ShimmerBox(width: context.scale(140), height: context.scale(16)),
                  ],
                ),
              ),
              if (i != 4) const Divider(color: AppColors.divider, height: 1),
            ],
          ],
        ),
      ),
      error: (error, stackTrace) => Padding(
        padding: EdgeInsets.symmetric(vertical: context.scale(24)),
        child: Text('Could not load categories.', style: AppTextStyles.bodyMuted),
      ),
    );
  }
}
