import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/utils/responsive.dart';
import '../../core/widgets/app_image.dart';
import 'models/enrolled_course.dart';
import 'provider/my_courses_provider.dart';
import 'widgets/curriculum_tree.dart';

/// The enrolled-course view reached from My Learning — built entirely from
/// the `/my-courses` response, so no purchase-flow content (Buy/Add to cart)
/// and no re-fetch of the public catalog detail.
///
/// [initial] is what the My Learning list already had in hand when the user
/// tapped in — used immediately so this screen never has to show its own
/// loading state. Once a lesson reports progress, [myCoursesProvider] gets
/// invalidated and this re-watches it, swapping in the refreshed entry for
/// the same course so the progress bar here stays in sync after popping
/// back from a lesson.
class EnrolledCourseScreen extends ConsumerWidget {
  const EnrolledCourseScreen({super.key, required EnrolledCourse enrolled}) : initial = enrolled;

  final EnrolledCourse initial;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final myCourses = ref.watch(myCoursesProvider);
    final enrolled = myCourses.maybeWhen(
      data: (courses) => courses.firstWhere(
        (c) => c.course.id == initial.course.id,
        orElse: () => initial,
      ),
      orElse: () => initial,
    );

    final course = enrolled.course;
    final progress = (enrolled.completionPercentage / 100).clamp(0.0, 1.0);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(course.title, maxLines: 1, overflow: TextOverflow.ellipsis, style: AppTextStyles.h3),
      ),
      body: SafeArea(
        child: ResponsiveCenter(
          child: ListView(
            padding: EdgeInsets.zero,
            children: [
              AspectRatio(
                aspectRatio: 16 / 9,
                child: AppImage(course.image, fit: BoxFit.cover),
              ),
              Padding(
                padding: EdgeInsets.symmetric(horizontal: context.pagePadding, vertical: context.scale(20)),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(course.title, style: AppTextStyles.h1),
                    SizedBox(height: context.scale(6)),
                    Text('by ${course.instructor}', style: AppTextStyles.bodyMuted),
                    SizedBox(height: context.scale(18)),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: LinearProgressIndicator(
                        value: progress,
                        minHeight: context.scale(8),
                        backgroundColor: AppColors.surfaceMuted,
                        valueColor: const AlwaysStoppedAnimation(AppColors.primary),
                      ),
                    ),
                    SizedBox(height: context.scale(8)),
                    Text(
                      '${enrolled.lessonsCompleted}/${enrolled.totalLessons} lessons complete · '
                      '${enrolled.completionPercentage.toStringAsFixed(0)}%',
                      style: AppTextStyles.caption,
                    ),
                  ],
                ),
              ),
              const Divider(color: AppColors.divider, height: 1),
              Padding(
                padding: EdgeInsets.symmetric(horizontal: context.pagePadding, vertical: context.scale(20)),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Curriculum', style: AppTextStyles.h2),
                    SizedBox(height: context.scale(12)),
                    if (enrolled.milestones.isEmpty)
                      Text('Curriculum will appear here once it\'s published.', style: AppTextStyles.bodyMuted)
                    else
                      CurriculumTree(enrolled: enrolled),
                  ],
                ),
              ),
              SizedBox(height: context.scale(24)),
            ],
          ),
        ),
      ),
    );
  }
}
