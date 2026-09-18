import 'package:flutter/material.dart';

import '../../core/data/browse_categories.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/utils/responsive.dart';
import '../../core/widgets/category_list.dart';

class SearchScreen extends StatelessWidget {
  const SearchScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: ResponsiveCenter(
          child: ListView(
            children: [
              SizedBox(height: context.scale(12)),
              TextField(
                decoration: InputDecoration(
                  hintText: 'Search',
                  prefixIcon: const Icon(Icons.search, color: AppColors.textMuted),
                ),
              ),
              SizedBox(height: context.scale(28)),
              Text('Top searches', style: AppTextStyles.h2),
              SizedBox(height: context.scale(14)),
              Wrap(
                spacing: context.scale(10),
                runSpacing: context.scale(10),
                children: [
                  for (final term in topSearches)
                    Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: context.scale(14),
                        vertical: context.scale(8),
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.surfaceMuted,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(term, style: AppTextStyles.bodyText1),
                    ),
                ],
              ),
              SizedBox(height: context.scale(28)),
              Text('Browse categories', style: AppTextStyles.h2),
              const CategoryList(showChevron: true),
              SizedBox(height: context.scale(24)),
            ],
          ),
        ),
      ),
    );
  }
}
