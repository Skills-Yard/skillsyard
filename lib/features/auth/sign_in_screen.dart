import 'package:flutter/material.dart';

import '../../core/constants/app_images.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/utils/responsive.dart';
import '../../core/widgets/app_image.dart';
import 'sign_up_screen.dart';
import 'widgets/auth_divider.dart';
import 'widgets/social_login_row.dart';

class SignInScreen extends StatelessWidget {
  const SignInScreen({super.key});

  void _openSignUp(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const SignUpScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        automaticallyImplyLeading: false,
        actions: [
          IconButton(
            onPressed: () => Navigator.of(context).pop(),
            icon: const Icon(Icons.close, color: AppColors.textPrimary),
          ),
        ],
      ),
      body: SafeArea(
        child: ResponsiveCenter(
          child: Column(
            children: [
              Expanded(
                child: ListView(
                  children: [
                    AppImage(
                      AppImages.logo,
                      height: context.scale(72),
                      fit: BoxFit.contain,
                    ),
                    SizedBox(height: context.scale(24)),
                    Text('Log in to continue your learning journey', style: AppTextStyles.h1),
                    SizedBox(height: context.scale(28)),
                    const TextField(
                      keyboardType: TextInputType.emailAddress,
                      decoration: InputDecoration(hintText: 'Email'),
                    ),
                    SizedBox(height: context.scale(16)),
                    ElevatedButton(onPressed: () {}, child: const Text('Log in with email')),
                    SizedBox(height: context.scale(24)),
                    const AuthDivider(),
                    SizedBox(height: context.scale(24)),
                    const SocialLoginRow(),
                  ],
                ),
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text("Don't have an account?", style: AppTextStyles.bodyMuted),
                  TextButton(
                    onPressed: () => _openSignUp(context),
                    child: const Text('Sign Up'),
                  ),
                ],
              ),
              SizedBox(height: context.scale(8)),
            ],
          ),
        ),
      ),
    );
  }
}
