import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/utils/responsive.dart';

class CourseRequirementsSection extends StatelessWidget {
  const CourseRequirementsSection({super.key, required this.requirements});

  final List<String> requirements;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Requirements', style: AppTextStyles.h2),
        SizedBox(height: context.scale(12)),
        for (final requirement in requirements) ...[
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: EdgeInsets.only(top: context.scale(7)),
                child: Container(
                  width: context.scale(5),
                  height: context.scale(5),
                  decoration: const BoxDecoration(
                    color: AppColors.textSecondary,
                    shape: BoxShape.circle,
                  ),
                ),
              ),
              SizedBox(width: context.scale(10)),
              Expanded(child: Text(requirement, style: AppTextStyles.body)),
            ],
          ),
          SizedBox(height: context.scale(8)),
        ],
      ],
    );
  }
}
