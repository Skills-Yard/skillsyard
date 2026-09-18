import 'package:flutter/material.dart';

import '../../core/constants/app_images.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/utils/responsive.dart';
import '../../core/widgets/app_image.dart';
import '../auth/sign_in_screen.dart';
import 'models/course.dart';
import 'widgets/categories_chips_section.dart';
import 'widgets/course_section.dart';

class FeaturedScreen extends StatefulWidget {
  const FeaturedScreen({super.key});

  @override
  State<FeaturedScreen> createState() => _FeaturedScreenState();
}

class _FeaturedScreenState extends State<FeaturedScreen> {
  bool _showPromo = true;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: AppImage(
          AppImages.logo,
          height: context.scale(32),
          fit: BoxFit.contain,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const SignInScreen()),
            ),
            child: const Text('SIGN IN'),
          ),
        ],
      ),
      body: SafeArea(
        child: ResponsiveCenter(
          child: ListView(
            children: [
              if (_showPromo) ...[
                _PromoBanner(onClose: () => setState(() => _showPromo = false)),
                SizedBox(height: context.scale(20)),
              ],
              CourseSection(
                titlePrefix: 'Top courses in ',
                highlight: 'Design',
                courses: designCourses,
              ),
              SizedBox(height: context.scale(28)),
              const CategoriesChipsSection(),
              SizedBox(height: context.scale(28)),
              CourseSection(
                titlePrefix: 'Top courses in ',
                highlight: 'Business',
                courses: businessCourses,
              ),
              SizedBox(height: context.scale(32)),
            ],
          ),
        ),
      ),
    );
  }
}

class _PromoBanner extends StatelessWidget {
  const _PromoBanner({required this.onClose});

  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(
        horizontal: context.scale(16),
        vertical: context.scale(14),
      ),
      decoration: BoxDecoration(
        color: AppColors.accentSurface,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Save 30% on Personal Plan', style: AppTextStyles.h3),
                SizedBox(height: context.scale(4)),
                Text('4h left!', style: AppTextStyles.caption),
              ],
            ),
          ),
          IconButton(
            onPressed: onClose,
            icon: const Icon(Icons.close, size: 18, color: AppColors.textMuted),
          ),
        ],
      ),
    );
  }
}
