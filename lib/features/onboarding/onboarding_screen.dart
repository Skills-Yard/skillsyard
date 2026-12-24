import 'package:flutter/material.dart';

import '../../core/constants/app_images.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/utils/responsive.dart';
import '../../core/widgets/app_image.dart';
import '../auth/sign_in_screen.dart';
import '../questionnaire/career_goal_screen.dart';

class _OnboardingPage {
  const _OnboardingPage({
    required this.image,
    required this.title,
    required this.subtitle,
  });

  final String image;
  final String title;
  final String subtitle;
}

const List<_OnboardingPage> _pages = [
  _OnboardingPage(
    image: AppImages. onboardingTakeVideo,
    title: 'Take Video Courses',
    subtitle: 'Learn new skills anytime, anywhere, at your own pace.',
  ),
  _OnboardingPage(
    image: AppImages.onboardingLearnExperts,
    title: 'Learn From Experts',
    subtitle: 'Get guidance from mentors who have been there before.',
  ),
  _OnboardingPage(
    image: AppImages.onboardingGrowCareer,
    title: 'Grow Your Career',
    subtitle: 'Find the path that matches your goals and interests.',
  ),
];

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _pageController = PageController();
  int _page = 0;

  void _browse() {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const CareerGoalScreen()),
    );
  }

  void _signIn() {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const SignInScreen()),
    );
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: ResponsiveCenter(
          child: Column(
            children: [
              Expanded(
                child: PageView.builder(
                  controller: _pageController,
                  itemCount: _pages.length,
                  onPageChanged: (index) => setState(() => _page = index),
                  itemBuilder: (context, index) {
                    final page = _pages[index];
                    return Column(
                      children: [
                        SizedBox(height: context.scale(24)),
                        Expanded(
                          child: Center(
                            child: AspectRatio(
                              aspectRatio: 4 / 5,
                              child: AppImage(
                                page.image,
                                fit: BoxFit.cover,
                                width: double.infinity,
                                borderRadius: BorderRadius.circular(24),
                              ),
                            ),
                          ),
                        ),
                        SizedBox(height: context.scale(32)),
                        Text(
                          page.title,
                          textAlign: TextAlign.center,
                          style: AppTextStyles.h1,
                        ),
                        SizedBox(height: context.scale(12)),
                        Text(
                          page.subtitle,
                          textAlign: TextAlign.center,
                          style: AppTextStyles.bodyMuted,
                        ),
                      ],
                    );
                  },
                ),
              ),
              SizedBox(height: context.scale(10)),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(_pages.length, (index) {
                  final bool active = index == _page;
                  return AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    margin: EdgeInsets.symmetric(horizontal: context.scale(4)),
                    width: active ? context.scale(22) : context.scale(8),
                    height: context.scale(8),
                    decoration: BoxDecoration(
                      color: active ? AppColors.primary : AppColors.border,
                      borderRadius: BorderRadius.circular(8),
                    ),
                  );
                }),
              ),
              SizedBox(height: context.scale(28)),
              ElevatedButton(onPressed: _browse, child: const Text('Browse')),
              SizedBox(height: context.scale(12)),
              TextButton(onPressed: _signIn, child: const Text('Sign In')),
              SizedBox(height: context.scale(8)),
            ],
          ),
        ),
      ),
    );
  }
}
