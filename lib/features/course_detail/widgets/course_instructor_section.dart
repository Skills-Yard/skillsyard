import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/utils/responsive.dart';
import '../instructor_profile_screen.dart';
import '../models/course_detail_content.dart';

class CourseInstructorSection extends StatelessWidget {
  const CourseInstructorSection({super.key, required this.content});

  final CourseDetailContent content;

  @override
  Widget build(BuildContext context) {
    final course = content.course;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Instructor', style: AppTextStyles.h2),
        SizedBox(height: context.scale(14)),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CircleAvatar(
              radius: context.scale(28),
              backgroundColor: AppColors.accentSurface,
              child: Text(
                course.instructor.isNotEmpty ? course.instructor[0] : '?',
                style: AppTextStyles.h2.copyWith(color: AppColors.accent),
              ),
            ),
            SizedBox(width: context.scale(14)),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(course.instructor, style: AppTextStyles.h3),
                  SizedBox(height: context.scale(4)),
                  Text(content.instructorTitle, style: AppTextStyles.bodyMuted),
                ],
              ),
            ),
          ],
        ),
        SizedBox(height: context.scale(16)),
        Wrap(
          spacing: context.scale(20),
          runSpacing: context.scale(10),
          children: [
            _InstructorStat(icon: Icons.star, label: '${course.rating} Instructor rating'),
            _InstructorStat(
              icon: Icons.people_outline,
              label: '${_formatCount(content.studentCount)} Students',
            ),
            _InstructorStat(
              icon: Icons.play_circle_outline,
              label: '${content.instructorCourseCount} Courses',
            ),
          ],
        ),
        SizedBox(height: context.scale(14)),
        Text(content.instructorBio, style: AppTextStyles.body, maxLines: 3, overflow: TextOverflow.ellipsis),
        SizedBox(height: context.scale(10)),
        OutlinedButton(
          onPressed: () => Navigator.of(context).push(
            MaterialPageRoute(
              builder: (_) => InstructorProfileScreen(course: course, content: content),
            ),
          ),
          child: const Text('View profile'),
        ),
      ],
    );
  }

  String _formatCount(int count) {
    if (count >= 1000) return '${(count / 1000).toStringAsFixed(1)}k';
    return '$count';
  }
}

class _InstructorStat extends StatelessWidget {
  const _InstructorStat({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: context.scale(16), color: AppColors.textSecondary),
        SizedBox(width: context.scale(6)),
        Text(label, style: AppTextStyles.caption),
      ],
    );
  }
}
