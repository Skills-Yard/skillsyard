import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// A solid placeholder block, meant to sit inside an [AppShimmer] so it
/// picks up the sweeping highlight animation.
class ShimmerBox extends StatelessWidget {
  const ShimmerBox({super.key, this.width, this.height = 14, this.borderRadius});

  final double? width;
  final double height;
  final BorderRadius? borderRadius;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: AppColors.surfaceMuted,
        borderRadius: borderRadius ?? BorderRadius.circular(6),
      ),
    );
  }
}
