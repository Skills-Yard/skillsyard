import 'package:flutter/material.dart';

import '../../../core/data/browse_categories.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/utils/responsive.dart';

class CategoriesChipsSection extends StatelessWidget {
  const CategoriesChipsSection({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('Categories', style: AppTextStyles.h2),
            TextButton(onPressed: () {}, child: const Text('See all')),
          ],
        ),
        Wrap(
          spacing: context.scale(10),
          runSpacing: context.scale(10),
          children: [
            for (final category in browseCategories)
              Container(
                padding: EdgeInsets.symmetric(
                  horizontal: context.scale(16),
                  vertical: context.scale(10),
                ),
                decoration: BoxDecoration(
                  border: Border.all(color: AppColors.border),
                  borderRadius: BorderRadius.circular(24),
                ),
                child: Text(category, style: AppTextStyles.bodyText1),
              ),
          ],
        ),
      ],
    );
  }
}
