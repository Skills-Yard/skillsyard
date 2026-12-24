import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/utils/responsive.dart';
import '../../../core/widgets/app_image.dart';
import '../../home/models/course.dart';
import '../models/price_breakdown.dart';

class CourseHero extends StatelessWidget {
  const CourseHero({
    super.key,
    required this.course,
    required this.studentCount,
    required this.subtitle,
    required this.onBuyNow,
    this.promoDiscountPercent,
  });

  final Course course;
  final int studentCount;
  final String subtitle;
  final VoidCallback onBuyNow;

  /// Set when this course was opened from a live promotional banner — shown
  /// as a line item in the price card so the discounted amount is visible
  /// up front, not only discovered at checkout.
  final int? promoDiscountPercent;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AspectRatio(
          aspectRatio: 16 / 9,
          child: Stack(
            fit: StackFit.expand,
            children: [
              AppImage(course.image, fit: BoxFit.cover),
              DecoratedBox(
                decoration: BoxDecoration(color: AppColors.black.withValues(alpha: 0.25)),
              ),
              Center(
                child: Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: context.scale(16),
                    vertical: context.scale(10),
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.white,
                    borderRadius: BorderRadius.circular(24),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.play_arrow, size: context.scale(18), color: AppColors.textPrimary),
                      SizedBox(width: context.scale(6)),
                      Text('Preview this course', style: AppTextStyles.bodyText1),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
        Padding(
          padding: EdgeInsets.symmetric(horizontal: context.pagePadding),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(height: context.scale(20)),
              Text(course.title, style: AppTextStyles.h1),
              SizedBox(height: context.scale(8)),
              Text('by ${course.instructor}', style: AppTextStyles.bodyMuted),
              SizedBox(height: context.scale(10)),
              Wrap(
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: context.scale(10),
                runSpacing: context.scale(8),
                children: [
                  if (course.bestseller)
                    Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: context.scale(8),
                        vertical: context.scale(3),
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.accentSurface,
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        'Bestseller',
                        style: AppTextStyles.caption.copyWith(
                          color: AppColors.accent,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        course.rating.toStringAsFixed(1),
                        style: AppTextStyles.bodyText1.copyWith(fontWeight: FontWeight.w700),
                      ),
                      SizedBox(width: context.scale(4)),
                      Icon(Icons.star, size: context.scale(14), color: AppColors.accent),
                      SizedBox(width: context.scale(4)),
                      Text('(${_formatCount(course.reviewCount)})', style: AppTextStyles.caption),
                    ],
                  ),
                  Text('${_formatCount(studentCount)} students', style: AppTextStyles.caption),
                ],
              ),
              SizedBox(height: context.scale(4)),
              Text(subtitle, style: AppTextStyles.caption),
              SizedBox(height: context.scale(16)),
              if (course.priceAmount != null)
                _PriceBreakdownCard(
                  breakdown: PriceBreakdown.fromBaseAmount(
                    course.priceAmount!,
                    discountPercent: promoDiscountPercent ?? 0,
                  ),
                )
              else
                Text(course.price, style: AppTextStyles.h1),
              SizedBox(height: context.scale(16)),
              Row(
                children: [
                  Expanded(
                    flex: 3,
                    child: ElevatedButton(onPressed: onBuyNow, child: const Text('Buy now')),
                  ),
                  SizedBox(width: context.scale(12)),
                  Expanded(
                    flex: 2,
                    child: OutlinedButton(onPressed: () {}, child: const Text('Add to cart')),
                  ),
                ],
              ),
              SizedBox(height: context.scale(12)),
              Row(
                children: [
                  Icon(Icons.verified_outlined, size: context.scale(16), color: AppColors.textMuted),
                  SizedBox(width: context.scale(6)),
                  Expanded(
                    child: Text('30-Day Money-Back Guarantee', style: AppTextStyles.caption),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  String _formatCount(int count) {
    if (count >= 1000) return '${(count / 1000).toStringAsFixed(1)}k';
    return '$count';
  }
}

class _PriceBreakdownCard extends StatelessWidget {
  const _PriceBreakdownCard({required this.breakdown});

  final PriceBreakdown breakdown;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(context.scale(14)),
      decoration: BoxDecoration(
        color: AppColors.surfaceMuted,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _PriceRow(label: 'Course price', value: breakdown.basePriceLabel),
          SizedBox(height: context.scale(6)),
          _PriceRow(label: 'GST (18%)', value: breakdown.gstLabel),
          if (breakdown.hasDiscount) ...[
            SizedBox(height: context.scale(6)),
            _PriceRow(
              label: 'Promo discount (${breakdown.discountPercent}%)',
              value: breakdown.discountLabel,
              valueStyle: AppTextStyles.bodyText1.copyWith(color: AppColors.primary),
            ),
          ],
          SizedBox(height: context.scale(10)),
          const Divider(color: AppColors.divider, height: 1),
          SizedBox(height: context.scale(10)),
          _PriceRow(
            label: 'Total',
            value: breakdown.totalLabel,
            labelStyle: AppTextStyles.h3,
            valueStyle: AppTextStyles.h1,
          ),
        ],
      ),
    );
  }
}

class _PriceRow extends StatelessWidget {
  const _PriceRow({
    required this.label,
    required this.value,
    this.labelStyle,
    this.valueStyle,
  });

  final String label;
  final String value;
  final TextStyle? labelStyle;
  final TextStyle? valueStyle;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Text(label, style: labelStyle ?? AppTextStyles.bodyMuted),
        const Spacer(),
        Text(value, style: valueStyle ?? AppTextStyles.body),
      ],
    );
  }
}
