import 'package:flutter/material.dart';

import '../utils/responsive.dart';
import 'shimmer_box.dart';

/// Placeholder matching [CourseListTile]'s shape — thumbnail + text rows.
class CourseTileSkeleton extends StatelessWidget {
  const CourseTileSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ShimmerBox(
          width: context.scale(72),
          height: context.scale(72),
          borderRadius: BorderRadius.circular(10),
        ),
        SizedBox(width: context.scale(12)),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ShimmerBox(width: double.infinity, height: context.scale(14)),
              SizedBox(height: context.scale(8)),
              ShimmerBox(width: context.scale(100), height: context.scale(12)),
              SizedBox(height: context.scale(8)),
              ShimmerBox(width: context.scale(70), height: context.scale(12)),
            ],
          ),
        ),
      ],
    );
  }
}
