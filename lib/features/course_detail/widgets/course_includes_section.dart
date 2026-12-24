import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/utils/responsive.dart';

class CourseIncludesSection extends StatelessWidget {
  const CourseIncludesSection({super.key, required this.totalLectures});

  final int totalLectures;

  @override
  Widget build(BuildContext context) {
    final items = [
      (Icons.play_circle_outline, '${(totalLectures * 6).toStringAsFixed(0)} min on-demand video'),
      (Icons.article_outlined, '3 articles'),
      (Icons.download_outlined, '12 downloadable resources'),
      (Icons.devices_outlined, 'Access on mobile and TV'),
      (Icons.all_inclusive, 'Full lifetime access'),
      (Icons.emoji_events_outlined, 'Certificate of completion'),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('This course includes', style: AppTextStyles.h2),
        SizedBox(height: context.scale(14)),
        for (final item in items) ...[
          Row(
            children: [
              Icon(item.$1, size: context.scale(20), color: AppColors.textSecondary),
              SizedBox(width: context.scale(12)),
              Expanded(child: Text(item.$2, style: AppTextStyles.body)),
            ],
          ),
          SizedBox(height: context.scale(12)),
        ],
      ],
    );
  }
}
