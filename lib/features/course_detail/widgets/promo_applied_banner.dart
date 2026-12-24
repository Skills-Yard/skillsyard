import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/utils/responsive.dart';

/// Shown when this course was opened from a live promotional banner —
/// confirms the discount code will be applied automatically at checkout.
class PromoAppliedBanner extends StatelessWidget {
  const PromoAppliedBanner({super.key, required this.code});

  final String code;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      color: AppColors.primary,
      padding: EdgeInsets.symmetric(
        horizontal: context.pagePadding,
        vertical: context.scale(10),
      ),
      child: Row(
        children: [
          Icon(Icons.local_offer_outlined, size: context.scale(16), color: AppColors.onDark),
          SizedBox(width: context.scale(8)),
          Expanded(
            child: Text(
              'Promo applied — code $code will be used at checkout',
              style: AppTextStyles.caption.copyWith(color: AppColors.onDark),
            ),
          ),
        ],
      ),
    );
  }
}
