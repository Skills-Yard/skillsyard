import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_exception.dart';
import '../../../core/storage/secure_storage_service.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/utils/responsive.dart';
import '../../home/main_shell.dart';
import '../../my_learning/provider/my_courses_provider.dart';
import '../../wishlist/provider/wishlist_provider.dart';
import '../provider/auth_provider.dart';

/// Shown after an OTP has been sent to [email] — collects the code (and,
/// only for a new email with no [existingFirstName]/[existingLastName], the
/// user's name), verifies it, stores the returned session tokens, and lands
/// on the main app.
class VerifyOtpDialog extends ConsumerStatefulWidget {
  const VerifyOtpDialog({
    super.key,
    required this.email,
    this.existingFirstName,
    this.existingLastName,
  });

  final String email;
  final String? existingFirstName;
  final String? existingLastName;

  bool get isExistingUser => existingFirstName != null;

  @override
  ConsumerState<VerifyOtpDialog> createState() => _VerifyOtpDialogState();
}

class _VerifyOtpDialogState extends ConsumerState<VerifyOtpDialog> {
  final _firstNameController = TextEditingController();
  final _lastNameController = TextEditingController();
  final _otpController = TextEditingController();
  bool _isVerifying = false;

  @override
  void dispose() {
    _firstNameController.dispose();
    _lastNameController.dispose();
    _otpController.dispose();
    super.dispose();
  }

  Future<void> _verify() async {
    final isExisting = widget.isExistingUser;
    final firstName = isExisting ? widget.existingFirstName! : _firstNameController.text.trim();
    final lastName = isExisting ? widget.existingLastName! : _lastNameController.text.trim();
    final otp = _otpController.text.trim();
    if ((!isExisting && (firstName.isEmpty || lastName.isEmpty)) || otp.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please fill in all fields.')),
      );
      return;
    }

    setState(() => _isVerifying = true);
    try {
      final result = await ref.read(authApiProvider).verifyOtp(
            firstName: firstName,
            lastName: lastName,
            email: widget.email,
            otp: otp,
          );
      await SecureStorageService.saveAccessToken(result.accessToken);
      if (result.refreshToken != null) {
        await SecureStorageService.saveRefreshToken(result.refreshToken!);
      }
      ref.invalidate(myCoursesProvider);
      ref.invalidate(wishlistIdsProvider);

      if (!mounted) return;
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (_) => const MainShell()),
        (route) => false,
      );
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() => _isVerifying = false);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.message)));
    } catch (_) {
      if (!mounted) return;
      setState(() => _isVerifying = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not verify that code. Please try again.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Padding(
        padding: EdgeInsets.all(context.scale(20)),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(child: Text('Verify your email', style: AppTextStyles.h2)),
                IconButton(
                  onPressed: () => Navigator.of(context).pop(),
                  icon: const Icon(Icons.close, color: AppColors.textPrimary),
                ),
              ],
            ),
            Text(
              'Enter the code sent to ${widget.email}',
              style: AppTextStyles.bodyMuted,
            ),
            SizedBox(height: context.scale(20)),
            if (!widget.isExistingUser) ...[
              TextField(
                controller: _firstNameController,
                textCapitalization: TextCapitalization.words,
                decoration: const InputDecoration(hintText: 'First name'),
              ),
              SizedBox(height: context.scale(14)),
              TextField(
                controller: _lastNameController,
                textCapitalization: TextCapitalization.words,
                decoration: const InputDecoration(hintText: 'Last name'),
              ),
              SizedBox(height: context.scale(14)),
            ],
            TextField(
              controller: _otpController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(hintText: 'OTP code'),
            ),
            SizedBox(height: context.scale(20)),
            ElevatedButton(
              onPressed: _isVerifying ? null : _verify,
              child: _isVerifying
                  ? SizedBox(
                      width: context.scale(20),
                      height: context.scale(20),
                      child: const CircularProgressIndicator(
                        strokeWidth: 2,
                        color: AppColors.onDark,
                      ),
                    )
                  : const Text('Verify'),
            ),
          ],
        ),
      ),
    );
  }
}
