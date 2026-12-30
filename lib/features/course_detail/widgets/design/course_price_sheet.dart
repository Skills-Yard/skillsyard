import 'package:flutter/material.dart';

import '../../../../core/theme/design_text.dart';
import '../../../../core/utils/responsive.dart';
import '../../../home/models/course.dart';
import '../../models/price_breakdown.dart';
import 'course_assets.dart';
import 'course_calls.dart';

/// Shows what the course costs before "Apply Now" goes on to the payment.
/// Gives true to go on. A course without a known price skips it.
Future<bool> confirmCoursePrice(
  BuildContext context,
  Course course, {
  String? promoCode,
  int? promoDiscountPercent,
}) async {
  final amount = course.priceAmount;
  if (amount == null || course.id == null) return true;
  final price = PriceBreakdown.fromBaseAmount(amount, discountPercent: promoDiscountPercent ?? 0);
  final go = await showModalBottomSheet<bool>(
    context: context,
    backgroundColor: Colors.white,
    showDragHandle: true,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (context) => _PriceSheet(course: course, price: price, promoCode: promoCode),
  );
  return go ?? false;
}

class _PriceSheet extends StatelessWidget {
  const _PriceSheet({required this.course, required this.price, this.promoCode});

  final Course course;
  final PriceBreakdown price;
  final String? promoCode;

  @override
  Widget build(BuildContext context) {
    final s = context.scale;
    Widget row(String label, String value, {bool total = false, Color? color}) => Padding(
      padding: EdgeInsets.only(top: s(12)),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: total
                  ? spartan(context, 20, FontWeight.w700)
                  : spartan(context, 16, FontWeight.w500, color: DesignColors.muted),
            ),
          ),
          Text(
            value,
            style: total
                ? spartan(context, 24, FontWeight.w700)
                : spartan(context, 16, FontWeight.w600, color: color ?? DesignColors.ink),
          ),
        ],
      ),
    );
    return SafeArea(
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(s(20), 0, s(20), s(20)),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(course.title, style: spartan(context, 22, FontWeight.w700)),
            if (promoCode?.isNotEmpty ?? false) ...[
              SizedBox(height: s(8)),
              Text(
                'Promo applied — code $promoCode will be used at checkout',
                style: spartan(context, 14, FontWeight.w500, color: DesignColors.green),
              ),
            ],
            SizedBox(height: s(6)),
            row('Course price', price.basePriceLabel),
            row('GST (18%)', price.gstLabel),
            if (price.hasDiscount)
              row(
                'Promo discount (${price.discountPercent}%)',
                price.discountLabel,
                color: DesignColors.green,
              ),
            SizedBox(height: s(14)),
            const Divider(height: 1, color: Color(0xFFE5E7EB)),
            row('Total', price.totalLabel, total: true),
            SizedBox(height: s(20)),
            CourseButton(
              label: 'Continue',
              onTap: () => Navigator.of(context).pop(true),
              height: 50,
              background: DesignColors.green,
              foreground: Colors.white,
            ),
          ],
        ),
      ),
    );
  }
}

/// The bar fixed to the bottom of the page.
class CourseBottomBar extends StatelessWidget {
  const CourseBottomBar({super.key, required this.onApply, required this.onScheduleCall});

  final VoidCallback onApply;
  final VoidCallback onScheduleCall;

  @override
  Widget build(BuildContext context) {
    final s = context.scale;
    return DecoratedBox(
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: DesignColors.faint)),
      ),
      child: SafeArea(
        top: false,
        minimum: EdgeInsets.only(bottom: s(20)),
        child: Padding(
          padding: EdgeInsets.fromLTRB(s(16), s(20), s(16), 0),
          child: Row(
            children: [
              Expanded(
                child: CourseButton(
                  label: 'Schedule a Call',
                  icon: CourseAssets.calendar,
                  onTap: onScheduleCall,
                  height: 50,
                  background: Colors.white,
                  foreground: DesignColors.ink,
                  border: DesignColors.faint,
                ),
              ),
              SizedBox(width: s(12)),
              Expanded(
                child: CourseButton(
                  label: 'Apply Now',
                  onTap: onApply,
                  height: 50,
                  background: DesignColors.green,
                  foreground: Colors.white,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
