import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants/app_images.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/utils/responsive.dart';
import '../../core/widgets/app_image.dart';
import '../../core/widgets/app_shimmer.dart';
import '../../core/widgets/course_card_skeleton.dart';
import '../../core/widgets/shimmer_box.dart';
import '../auth/sign_in_screen.dart';
import 'models/course.dart';
import 'provider/catalog_provider.dart';
import 'widgets/categories_chips_section.dart';
import 'widgets/course_section.dart';
import 'widgets/promo_banner_section.dart';

class FeaturedScreen extends ConsumerStatefulWidget {
  const FeaturedScreen({super.key});

  @override
  ConsumerState<FeaturedScreen> createState() => _FeaturedScreenState();
}

class _FeaturedScreenState extends ConsumerState<FeaturedScreen> {
  @override
  Widget build(BuildContext context) {
    final catalog = ref.watch(catalogProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: AppImage(AppImages.logo, height: context.scale(32), fit: BoxFit.contain),
        actions: [
          TextButton(
            onPressed: () =>
                Navigator.of(context).push(MaterialPageRoute(builder: (_) => const SignInScreen())),
            child: const Text('SIGN IN'),
          ),
        ],
      ),
      body: SafeArea(
        child: ResponsiveCenter(
          child: catalog.when(
            data: (data) {
              final categoriesWithCourses = data.categories
                  .where((c) => data.courses.any((course) => course.categoryId == c.id))
                  .toList();

              return ListView(
                children: [
                  const PromoBannerSection(),
                  SizedBox(height: context.scale(20)),
                  for (int i = 0; i < categoriesWithCourses.length; i++) ...[
                    CourseSection(
                      titlePrefix: 'Top courses in ',
                      highlight: categoriesWithCourses[i].title,
                      courses: data.courses
                          .where((course) => course.categoryId == categoriesWithCourses[i].id)
                          .map(Course.fromRemoteSummary)
                          .toList(),
                    ),
                    SizedBox(height: context.scale(28)),
                    if (i == 0) ...[
                      CategoriesChipsSection(categories: data.categories, courses: data.courses),
                      SizedBox(height: context.scale(28)),
                    ],
                  ],
                  SizedBox(height: context.scale(4)),
                ],
              );
            },
            loading: () => const _FeaturedSkeleton(),
            error: (error, stackTrace) => Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text('Could not load courses.', style: AppTextStyles.bodyMuted),
                  SizedBox(height: context.scale(12)),
                  OutlinedButton(
                    onPressed: () => ref.invalidate(catalogProvider),
                    child: const Text('Retry'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _FeaturedSkeleton extends StatelessWidget {
  const _FeaturedSkeleton();

  @override
  Widget build(BuildContext context) {
    return AppShimmer(
      child: ListView(
        physics: const NeverScrollableScrollPhysics(),
        children: [
          ShimmerBox(
            width: double.infinity,
            height: context.scale(70),
            borderRadius: BorderRadius.circular(14),
          ),
          SizedBox(height: context.scale(28)),
          ShimmerBox(width: context.scale(180), height: context.scale(20)),
          SizedBox(height: context.scale(16)),
          IntrinsicHeight(
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              physics: const NeverScrollableScrollPhysics(),
              child: Row(
                children: [
                  for (int i = 0; i < 3; i++) ...[
                    if (i != 0) SizedBox(width: context.scale(14)),
                    const CourseCardSkeleton(),
                  ],
                ],
              ),
            ),
          ),
          SizedBox(height: context.scale(28)),
          ShimmerBox(width: context.scale(120), height: context.scale(20)),
          SizedBox(height: context.scale(12)),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            physics: const NeverScrollableScrollPhysics(),
            child: Row(
              children: [
                for (int i = 0; i < 3; i++) ...[
                  if (i != 0) SizedBox(width: context.scale(10)),
                  ShimmerBox(
                    width: context.scale(90),
                    height: context.scale(38),
                    borderRadius: BorderRadius.circular(24),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
