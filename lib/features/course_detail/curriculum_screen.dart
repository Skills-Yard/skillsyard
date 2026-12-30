import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/utils/responsive.dart';
import 'models/course_detail_content.dart';

class CurriculumScreen extends StatelessWidget {
  const CurriculumScreen({super.key, required this.content, this.openSection});

  final CourseDetailContent content;

  /// The section to show already opened.
  final int? openSection;

  @override
  Widget build(BuildContext context) {
    final sections = content.curriculum;
    final totalLectures = content.totalLectures;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: Text('Curriculum', style: AppTextStyles.h2)),
      body: SafeArea(
        child: ResponsiveCenter(
          child: ListView(
            children: [
              SizedBox(height: context.scale(4)),
              Text(
                [
                  '${sections.length} sections',
                  '$totalLectures lectures',
                  if (content.totalDurationLabel.isNotEmpty) content.totalDurationLabel,
                ].join(' • '),
                style: AppTextStyles.bodyMuted,
              ),
              SizedBox(height: context.scale(8)),
              Theme(
                data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
                child: Column(
                  children: [
                    for (int i = 0; i < sections.length; i++) ...[
                      if (i != 0) const Divider(height: 1, color: AppColors.divider),
                      ExpansionTile(
                        initiallyExpanded: i == openSection,
                        tilePadding: EdgeInsets.zero,
                        childrenPadding: EdgeInsets.only(bottom: context.scale(8)),
                        trailing: Icon(Icons.arrow_drop_down, color: AppColors.accent),
                        title: Text(
                          'Section ${i + 1} - ${sections[i].title}',
                          style: AppTextStyles.body,
                        ),
                        children: [
                          for (final lecture in sections[i].lectures)
                            Padding(
                              padding: EdgeInsets.symmetric(vertical: context.scale(14)),
                              child: Row(
                                children: [
                                  Icon(
                                    Icons.play_circle_outline,
                                    size: context.scale(18),
                                    color: AppColors.textMuted,
                                  ),
                                  SizedBox(width: context.scale(10)),
                                  Expanded(child: Text(lecture.title, style: AppTextStyles.body)),
                                  SizedBox(width: context.scale(8)),
                                  Text(lecture.duration, style: AppTextStyles.caption),
                                ],
                              ),
                            ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
              SizedBox(height: context.scale(16)),
            ],
          ),
        ),
      ),
    );
  }
}
