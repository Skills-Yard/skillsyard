import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';

import '../theme/app_colors.dart';

/// Wraps a skeleton layout (built from [ShimmerBox]es) with the app's
/// standard shimmer sweep — used in place of a bare loading spinner
/// wherever we're waiting on content that has a known shape.
class AppShimmer extends StatelessWidget {
  const AppShimmer({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Shimmer.fromColors(
      baseColor: AppColors.surfaceMuted,
      highlightColor: AppColors.surface,
      child: child,
    );
  }
}
