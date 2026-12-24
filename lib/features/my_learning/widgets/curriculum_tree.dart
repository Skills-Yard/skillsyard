import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/utils/responsive.dart';
import '../lesson_video_screen.dart';
import '../models/course_lesson.dart';
import '../models/enrolled_course.dart';

/// Milestones → modules → lessons, nested [ExpansionTile]s — built entirely
/// from the enrollment response's own curriculum data (no extra fetch).
class CurriculumTree extends StatelessWidget {
  const CurriculumTree({super.key, required this.enrolled});

  final EnrolledCourse enrolled;

  @override
  Widget build(BuildContext context) {
    final milestones = enrolled.milestones;
    return Container(
      decoration: BoxDecoration(
        border: Border.all(color: AppColors.border),
        borderRadius: BorderRadius.circular(14),
      ),
      clipBehavior: Clip.antiAlias,
      child: Theme(
        data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
        child: Column(
          children: [
            for (int i = 0; i < milestones.length; i++) ...[
              if (i != 0) const Divider(height: 1, color: AppColors.divider),
              ExpansionTile(
                initiallyExpanded: i == 0,
                tilePadding: EdgeInsets.symmetric(horizontal: context.scale(16)),
                childrenPadding: EdgeInsets.only(bottom: context.scale(8)),
                title: Text(milestones[i].title, style: AppTextStyles.h3),
                subtitle: Text('${milestones[i].modules.length} modules', style: AppTextStyles.caption),
                children: [
                  for (final module in milestones[i].modules)
                    _ModuleTile(module: module, enrolled: enrolled),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _ModuleTile extends StatelessWidget {
  const _ModuleTile({required this.module, required this.enrolled});

  final CourseModule module;
  final EnrolledCourse enrolled;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: context.scale(16)),
      child: ExpansionTile(
        tilePadding: EdgeInsets.zero,
        childrenPadding: EdgeInsets.only(bottom: context.scale(8)),
        title: Text(module.title, style: AppTextStyles.body),
        subtitle: Text('${module.lessons.length} lessons', style: AppTextStyles.caption),
        children: [
          for (final lesson in module.lessons) _LessonRow(lesson: lesson, enrolled: enrolled),
        ],
      ),
    );
  }
}

class _LessonRow extends StatelessWidget {
  const _LessonRow({required this.lesson, required this.enrolled});

  final CourseLesson lesson;
  final EnrolledCourse enrolled;

  @override
  Widget build(BuildContext context) {
    final dimmed = lesson.isLocked;
    return InkWell(
      onTap: () => _handleTap(context),
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: context.scale(10)),
        child: Row(
          children: [
            Icon(
              _leadingIcon,
              size: context.scale(18),
              color: dimmed ? AppColors.textMuted : AppColors.textPrimary,
            ),
            SizedBox(width: context.scale(10)),
            Expanded(
              child: Text(
                lesson.title,
                style: AppTextStyles.body.copyWith(
                  color: dimmed ? AppColors.textMuted : AppColors.textPrimary,
                ),
              ),
            ),
            SizedBox(width: context.scale(8)),
            if (lesson.isCompleted)
              Icon(Icons.check_circle, size: context.scale(18), color: AppColors.primary)
            else if (lesson.isLocked)
              Icon(Icons.lock_outline, size: context.scale(16), color: AppColors.textMuted),
          ],
        ),
      ),
    );
  }

  IconData get _leadingIcon {
    switch (lesson.type) {
      case LessonType.video:
        return Icons.play_circle_outline;
      case LessonType.quiz:
        return Icons.quiz_outlined;
      case LessonType.reading:
        return Icons.menu_book_outlined;
      case LessonType.codingQuiz:
        return Icons.code;
      case LessonType.assignment:
        return Icons.assignment_outlined;
      case LessonType.unknown:
        return Icons.circle_outlined;
    }
  }

  void _handleTap(BuildContext context) {
    if (lesson.isLocked) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Complete the previous lessons to unlock this one.')),
      );
      return;
    }
    if (lesson.type == LessonType.video) {
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => LessonVideoScreen(lesson: lesson, enrolled: enrolled),
        ),
      );
      return;
    }
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("This lesson type isn't supported in the app yet.")),
    );
  }
}
