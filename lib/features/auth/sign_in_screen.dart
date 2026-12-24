import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants/app_images.dart';
import '../../core/network/api_exception.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/utils/responsive.dart';
import '../../core/widgets/app_image.dart';
import 'provider/auth_provider.dart';
import 'sign_up_screen.dart';
import 'widgets/auth_divider.dart';
import 'widgets/google_auth_mixin.dart';
import 'widgets/social_login_row.dart';
import 'widgets/verify_otp_dialog.dart';

class SignInScreen extends ConsumerStatefulWidget {
  const SignInScreen({super.key});

  @override
  ConsumerState<SignInScreen> createState() => _SignInScreenState();
}

class _SignInScreenState extends ConsumerState<SignInScreen> with GoogleAuthMixin {
  final _emailController = TextEditingController();
  bool _isSendingOtp = false;

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  void _openSignUp() {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const SignUpScreen()),
    );
  }

  Future<void> _loginWithEmail() async {
    final email = _emailController.text.trim();
    if (email.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter your email.')),
      );
      return;
    }

    setState(() => _isSendingOtp = true);
    try {
      final result = await ref.read(authApiProvider).sendOtp(email);
      if (!mounted) return;
      setState(() => _isSendingOtp = false);
      showDialog<void>(
        context: context,
        builder: (_) => VerifyOtpDialog(
          email: email,
          existingFirstName: result.existingFirstName,
          existingLastName: result.existingLastName,
        ),
      );
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() => _isSendingOtp = false);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.message)));
    } catch (_) {
      if (!mounted) return;
      setState(() => _isSendingOtp = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not send the code. Please try again.')),
      );
    }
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
                    TextField(
                      controller: _emailController,
                      keyboardType: TextInputType.emailAddress,
                      decoration: const InputDecoration(hintText: 'Email'),
                    ),
                    SizedBox(height: context.scale(16)),
                    ElevatedButton(
                      onPressed: _isSendingOtp ? null : _loginWithEmail,
                      child: _isSendingOtp
                          ? SizedBox(
                              width: context.scale(20),
                              height: context.scale(20),
                              child: const CircularProgressIndicator(
                                strokeWidth: 2,
                                color: AppColors.onDark,
                              ),
                            )
                          : const Text('Log in with email'),
                    ),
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
                  Text("Don't have an account?", style: AppTextStyles.bodyMuted),
                  TextButton(
                    onPressed: _openSignUp,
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
