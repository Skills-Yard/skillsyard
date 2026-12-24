import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/utils/responsive.dart';
import '../curriculum_screen.dart';
import '../models/course_detail_content.dart';

/// Shows at most the first [maxVisibleSections] sections inline, with a
/// "N more sections" button that opens the full [CurriculumScreen] when
/// there are more than that.
class CourseCurriculumSection extends StatelessWidget {
  const CourseCurriculumSection({super.key, required this.content, this.maxVisibleSections = 6});

  final CourseDetailContent content;
  final int maxVisibleSections;

  @override
  Widget build(BuildContext context) {
    final sections = content.curriculum;
    final visible = sections.take(maxVisibleSections).toList();
    final remaining = sections.length - visible.length;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Curriculum', style: AppTextStyles.h2),
        SizedBox(height: context.scale(4)),
        Text(
          '${sections.length} sections • ${content.totalLectures} lectures • ${content.totalDurationLabel}',
          style: AppTextStyles.bodyMuted,
        ),
        SizedBox(height: context.scale(12)),
        Container(
          decoration: BoxDecoration(
            border: Border.all(color: AppColors.border),
            borderRadius: BorderRadius.circular(14),
          ),
          clipBehavior: Clip.antiAlias,
          child: Theme(
            data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
            child: Column(
              children: [
                for (int i = 0; i < visible.length; i++) ...[
                  if (i != 0) const Divider(height: 1, color: AppColors.divider),
                  ExpansionTile(
                    initiallyExpanded: i == 0,
                    tilePadding: EdgeInsets.symmetric(horizontal: context.scale(16)),
                    childrenPadding: EdgeInsets.only(bottom: context.scale(8)),
                    title: Text(visible[i].title, style: AppTextStyles.h3),
                    subtitle: Text(visible[i].subtitle, style: AppTextStyles.caption),
                    children: [
                      for (final lecture in visible[i].lectures)
                        Padding(
                          padding: EdgeInsets.symmetric(
                            horizontal: context.scale(16),
                            vertical: context.scale(14),
                          ),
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
                if (remaining > 0)
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: context.scale(16)),
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: TextButton(
                        onPressed: () => Navigator.of(context).push(
                          MaterialPageRoute(builder: (_) => CurriculumScreen(content: content)),
                        ),
                        child: Text('$remaining more sections'),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
