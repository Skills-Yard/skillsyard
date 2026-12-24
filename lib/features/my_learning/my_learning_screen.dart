import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/utils/responsive.dart';
import '../../core/widgets/app_shimmer.dart';
import '../../core/widgets/course_tile_skeleton.dart';
import '../../core/widgets/empty_state_browse_screen.dart';
import '../compiler/compilers_screen.dart';
import 'models/enrolled_course.dart';
import 'provider/my_courses_provider.dart';
import 'widgets/enrolled_course_tile.dart';

class MyLearningScreen extends ConsumerWidget {
  const MyLearningScreen({super.key});

  static const _emptyState = EmptyStateBrowseScreen(
    appBarTitle: 'My courses',
    headline: 'What will you learn first?',
    subtitle: 'Your courses will go here.',
    actions: [_CompilerAction()],
  );

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final myCourses = ref.watch(myCoursesProvider);

    return myCourses.when(
      data: (courses) => courses.isEmpty ? _emptyState : _MyCoursesList(courses: courses),
      loading: () => const _MyLearningSkeleton(),
      // Falls back to the same empty state rather than an error screen — the
      // most common cause here is simply not being signed in yet.
      error: (error, stackTrace) => _emptyState,
    );
  }
}

/// Header shortcut to the online compilers / code playground.
class _CompilerAction extends StatelessWidget {
  const _CompilerAction();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: 4),
      child: IconButton(
        tooltip: 'Online compilers',
        onPressed: () => Navigator.of(context).push(CompilersScreen.route()),
        icon: const Icon(Icons.code_rounded, color: AppColors.textPrimary),
      ),
    );
  }
}

class _MyCoursesList extends StatelessWidget {
  const _MyCoursesList({required this.courses});

  final List<EnrolledCourse> courses;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text('My courses', style: AppTextStyles.h2),
        actions: const [_CompilerAction()],
      ),
      body: SafeArea(
        child: ResponsiveCenter(
          child: ListView.separated(
            padding: EdgeInsets.symmetric(vertical: context.scale(16)),
            itemCount: courses.length,
            separatorBuilder: (context, index) => SizedBox(height: context.scale(14)),
            itemBuilder: (context, index) => EnrolledCourseTile(enrolled: courses[index]),
          ),
        ),
      ),
    );
  }
}

class _MyLearningSkeleton extends StatelessWidget {
  const _MyLearningSkeleton();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text('My courses', style: AppTextStyles.h2),
        actions: const [_CompilerAction()],
      ),
      body: SafeArea(
        child: ResponsiveCenter(
          child: AppShimmer(
            child: ListView(
              padding: EdgeInsets.symmetric(vertical: context.scale(16)),
              children: [
                for (int i = 0; i < 4; i++) ...[
                  const CourseTileSkeleton(),
                  SizedBox(height: context.scale(20)),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
