import 'package:flutter/material.dart';
import 'package:skillsyard/core/constants/app_images.dart';

import '../../../core/utils/responsive.dart';

/// Row of social sign-in buttons — Google, Facebook, Apple. Facebook and
/// Apple are still placeholders; Google is wired via [onGooglePressed].
class SocialLoginRow extends StatelessWidget {
  const SocialLoginRow({
    super.key,
    this.onGooglePressed,
    this.isGoogleLoading = false,
  });

  final VoidCallback? onGooglePressed;
  final bool isGoogleLoading;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(child: _SocialButton(img: AppImages.fb, onPressed: () {})),
        SizedBox(width: context.scale(12)),
        Expanded(
          child: _SocialButton(
            img: AppImages.google,
            onPressed: onGooglePressed ?? () {},
            isLoading: isGoogleLoading,
          ),
        ),
        SizedBox(width: context.scale(12)),
        Expanded(child: _SocialButton(img: AppImages.apple, onPressed: () {})),
      ],
    );
  }
}

class _SocialButton extends StatelessWidget {
  const _SocialButton({
    required this.img,
    required this.onPressed,
    this.isLoading = false,
  });

  final String img;
  final VoidCallback onPressed;
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    return OutlinedButton(
      onPressed: isLoading ? null : onPressed,
      child: isLoading
          ? SizedBox(
              width: context.scale(18),
              height: context.scale(18),
              child: const CircularProgressIndicator(strokeWidth: 2),
            )
          : Image.asset(img, width: context.scale(24)),
    );
  }
}
