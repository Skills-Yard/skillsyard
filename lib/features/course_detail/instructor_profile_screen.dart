import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/utils/number_format.dart';
import '../../core/utils/responsive.dart';
import '../home/models/course.dart';
import 'models/course_detail_content.dart';
import 'widgets/course_list_tile.dart';

class InstructorProfileScreen extends StatefulWidget {
  const InstructorProfileScreen({super.key, required this.course, required this.content});

  final Course course;
  final CourseDetailContent content;

  @override
  State<InstructorProfileScreen> createState() => _InstructorProfileScreenState();
}

class _InstructorProfileScreenState extends State<InstructorProfileScreen> {
  bool _bioExpanded = false;

  @override
  Widget build(BuildContext context) {
    final course = widget.course;
    final content = widget.content;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: Text('Instructor', style: AppTextStyles.h2)),
      body: SafeArea(
        child: ResponsiveCenter(
          child: ListView(
            children: [
              SizedBox(height: context.scale(12)),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CircleAvatar(
                    radius: context.scale(34),
                    backgroundColor: AppColors.accentSurface,
                    child: Text(
                      course.instructor.isNotEmpty ? course.instructor[0] : '?',
                      style: AppTextStyles.h1.copyWith(color: AppColors.accent),
                    ),
                  ),
                  SizedBox(width: context.scale(16)),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(course.instructor, style: AppTextStyles.h1),
                        SizedBox(height: context.scale(4)),
                        Text(content.instructorTitle, style: AppTextStyles.bodyMuted),
                      ],
                    ),
                  ),
                ],
              ),
              SizedBox(height: context.scale(28)),
              Row(
                children: [
                  _StatColumn(
                    label: 'Total students',
                    value: formatThousands(content.studentCount),
                  ),
                  SizedBox(width: context.scale(32)),
                  _StatColumn(
                    label: 'Reviews',
                    value: formatThousands(course.reviewCount),
                  ),
                ],
              ),
              SizedBox(height: context.scale(28)),
              Text('About me', style: AppTextStyles.h2),
              SizedBox(height: context.scale(12)),
              Text(
                content.instructorBio,
                style: AppTextStyles.body,
                maxLines: _bioExpanded ? null : 4,
                overflow: _bioExpanded ? TextOverflow.visible : TextOverflow.ellipsis,
              ),
              TextButton(
                onPressed: () => setState(() => _bioExpanded = !_bioExpanded),
                child: Text(_bioExpanded ? 'Show less' : 'Show more'),
              ),
              SizedBox(height: context.scale(16)),
              Text('My courses (${content.instructorCourses.length})', style: AppTextStyles.h2),
              SizedBox(height: context.scale(12)),
              for (final other in content.instructorCourses) ...[
                CourseListTile(course: other),
                SizedBox(height: context.scale(16)),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _StatColumn extends StatelessWidget {
  const _StatColumn({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: AppTextStyles.caption),
        SizedBox(height: context.scale(4)),
        Text(value, style: AppTextStyles.h2),
      ],
    );
  }
}
