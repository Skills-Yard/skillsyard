import 'package:flutter/material.dart';

import '../data/browse_categories.dart';
import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';
import '../utils/responsive.dart';

class CategoryList extends StatelessWidget {
  const CategoryList({super.key, this.showChevron = false, this.onTap});

  final bool showChevron;
  final ValueChanged<String>? onTap;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        for (final category in browseCategories) ...[
          InkWell(
            onTap: onTap == null ? null : () => onTap!(category),
            child: Padding(
              padding: EdgeInsets.symmetric(vertical: context.scale(14)),
              child: Row(
                children: [
                  Expanded(child: Text(category, style: AppTextStyles.h3)),
                  if (showChevron)
                    const Icon(Icons.chevron_right, color: AppColors.textMuted),
                ],
              ),
            ),
          ),
          if (category != browseCategories.last)
            const Divider(color: AppColors.divider, height: 1),
        ],
      ],
    );
  }
}
