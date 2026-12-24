import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/utils/responsive.dart';

class CoursePlusBanner extends StatelessWidget {
  const CoursePlusBanner({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(context.scale(16)),
      decoration: BoxDecoration(
        color: AppColors.accentSurface,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Get this course with SkillsYard Plus', style: AppTextStyles.h3),
          SizedBox(height: context.scale(4)),
          Text(
            'Unlimited access to this course and 1,000+ more, starting at ₹850/mo after trial.',
            style: AppTextStyles.bodyMuted,
          ),
          SizedBox(height: context.scale(12)),
          OutlinedButton(onPressed: () {}, child: const Text('Start subscription')),
        ],
      ),
    );
  }
}
