import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/network/api_exception.dart';
import '../../core/storage/secure_storage_service.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/utils/responsive.dart';
import '../auth/provider/auth_provider.dart';
import '../onboarding/onboarding_screen.dart';

/// Settings, opened from the Profile tab.
class AccountScreen extends ConsumerStatefulWidget {
  const AccountScreen({super.key});

  @override
  ConsumerState<AccountScreen> createState() => _AccountScreenState();
}

class _AccountScreenState extends ConsumerState<AccountScreen> {
  bool _isLoggingOut = false;

  Future<void> _logout() async {
    setState(() => _isLoggingOut = true);
    try {
      await ref.read(authApiProvider).logout();
    } on ApiException catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.message)));
      }
    } catch (_) {
      // Best-effort — still log the user out locally below even if the
      // server call failed (e.g. offline, expired session).
    }

    await SecureStorageService.clearTokens();
    if (!mounted) return;

    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const OnboardingScreen()),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: Text('Settings', style: AppTextStyles.h2)),
      body: SafeArea(
        child: ResponsiveCenter(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SizedBox(height: context.scale(24)),
              OutlinedButton(
                onPressed: _isLoggingOut ? null : _logout,
                child: _isLoggingOut
                    ? SizedBox(
                        width: context.scale(20),
                        height: context.scale(20),
                        child: const CircularProgressIndicator(strokeWidth: 2),
                      )
                    : Text('Log out', style: AppTextStyles.body.copyWith(color: AppColors.error)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
