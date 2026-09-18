import 'package:flutter/material.dart';
import 'package:skillsyard/core/constants/app_images.dart';

import '../../../core/utils/responsive.dart';

/// Row of placeholder social sign-in buttons — Google, Facebook, Apple.
/// Not wired to a real auth backend yet.
class SocialLoginRow extends StatelessWidget {
  const SocialLoginRow({super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(child: _SocialButton(img: AppImages.fb)),
        SizedBox(width: context.scale(12)),
        Expanded(child: _SocialButton(img: AppImages.google)),
        SizedBox(width: context.scale(12)),
        Expanded(child: _SocialButton(img: AppImages.apple)),
      ],
    );
  }
}

class _SocialButton extends StatelessWidget {
  const _SocialButton({required this.img});

  final String img;

  @override
  Widget build(BuildContext context) {
    return OutlinedButton(
      onPressed: () {},
      child: Image.asset(img,width: context.scale(24)),
    );
  }
}
