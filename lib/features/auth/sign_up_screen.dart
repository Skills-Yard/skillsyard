import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/utils/responsive.dart';
import 'widgets/auth_divider.dart';
import 'widgets/google_auth_mixin.dart';
import 'widgets/social_login_row.dart';

class SignUpScreen extends ConsumerStatefulWidget {
  const SignUpScreen({super.key});

  @override
  ConsumerState<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends ConsumerState<SignUpScreen> with GoogleAuthMixin {
  bool _receiveOffers = true;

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
                    Text('Sign up to start your learning journey', style: AppTextStyles.h1),
                    SizedBox(height: context.scale(28)),
                    const TextField(
                      keyboardType: TextInputType.emailAddress,
                      decoration: InputDecoration(hintText: 'Email'),
                    ),
                    SizedBox(height: context.scale(16)),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        SizedBox(
                          width: context.scale(22),
                          height: context.scale(22),
                          child: Checkbox(
                            value: _receiveOffers,
                            onChanged: (value) => setState(() => _receiveOffers = value ?? false),
                          ),
                        ),
                        SizedBox(width: context.scale(10)),
                        Expanded(
                          child: Text(
                            'Send me special offers, personalized recommendations, and learning tips',
                            style: AppTextStyles.caption,
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: context.scale(20)),
                    ElevatedButton(onPressed: () {}, child: const Text('Sign Up With Email')),
                    SizedBox(height: context.scale(24)),
                    const AuthDivider(),
                    SizedBox(height: context.scale(24)),
                    SocialLoginRow(
                      onGooglePressed: signInWithGoogle,
                      isGoogleLoading: isGoogleLoading,
                    ),
                  ],
                ),
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text('Already have an account?', style: AppTextStyles.bodyMuted),
                  TextButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: const Text('Log in'),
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
