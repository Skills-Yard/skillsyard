import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/utils/responsive.dart';

class CourseStickyBuyBar extends StatelessWidget {
  const CourseStickyBuyBar({super.key, required this.price, required this.onBuyNow});

  final String price;
  final VoidCallback onBuyNow;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        color: AppColors.surface,
        border: Border(top: BorderSide(color: AppColors.border)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: context.pagePadding,
            vertical: context.scale(12),
          ),
          child: Row(
            children: [
              Text(price, style: AppTextStyles.h2),
              const Spacer(),
              SizedBox(
                width: context.scale(160),
                child: ElevatedButton(onPressed: onBuyNow, child: const Text('Buy now')),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
