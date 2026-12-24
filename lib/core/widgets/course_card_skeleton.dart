import 'package:flutter/material.dart';

import '../utils/responsive.dart';
import 'shimmer_box.dart';

/// Placeholder matching [CourseCard]'s shape — image, title, meta row.
class CourseCardSkeleton extends StatelessWidget {
  const CourseCardSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: context.scale(168),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ShimmerBox(
            height: context.scale(100),
            width: double.infinity,
            borderRadius: BorderRadius.circular(12),
          ),
          SizedBox(height: context.scale(8)),
          ShimmerBox(width: context.scale(140), height: context.scale(14)),
          SizedBox(height: context.scale(6)),
          ShimmerBox(width: context.scale(90), height: context.scale(12)),
          SizedBox(height: context.scale(8)),
          ShimmerBox(width: context.scale(60), height: context.scale(12)),
        ],
      ),
    );
  }
}
