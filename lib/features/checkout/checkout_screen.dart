import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/design_text.dart';
import '../../core/utils/number_format.dart';
import '../../core/utils/responsive.dart';
import '../../core/widgets/app_image.dart';
import '../../core/widgets/tappable.dart';
import '../account/profile_images.dart';
import '../course_detail/data/sample_course.dart';
import '../course_detail/models/price_breakdown.dart';
import '../course_detail/widgets/design/course_assets.dart';
import '../course_detail/widgets/design/round_buttons.dart';
import '../course_detail/widgets/design/section_parts.dart';
import '../home/models/course.dart';
import '../home/provider/promotional_campaign_provider.dart';
import 'payment_status_screen.dart';
import 'widgets/discount_code_dialog.dart';

/// A coupon code and the percentage it takes off.
typedef Coupon = ({String code, int percent});

/// What the course costs, and its coupons, before the payment itself.
class CheckoutScreen extends ConsumerStatefulWidget {
  const CheckoutScreen({
    super.key,
    required this.course,
    this.promoCode,
    this.promoDiscountPercent,
  });

  final Course course;

  /// The coupon of the promotional banner the course was opened from. It is
  /// applied from the start.
  final String? promoCode;
  final int? promoDiscountPercent;

  @override
  ConsumerState<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends ConsumerState<CheckoutScreen> {
  late String _code = widget.promoCode ?? '';

  /// The coupons known for this course: its live campaigns.
  List<Coupon> _coupons() {
    final course = widget.course;
    if (course.id == null) return const [sampleCoupon];
    final banners = ref.watch(activePromoBannersProvider).valueOrNull ?? const [];
    final promo = widget.promoCode ?? '';
    return [
      if (promo.isNotEmpty) (code: promo, percent: widget.promoDiscountPercent ?? 0),
      for (final PromoBanner(:campaign) in banners)
        if (campaign.courseSlug == course.slug &&
            campaign.discountCode.isNotEmpty &&
            campaign.discountCode != promo)
          (code: campaign.discountCode, percent: campaign.discountPercent),
    ];
  }

  Future<void> _enterCode(List<Coupon> coupons) async {
    final code = await showDialog<String>(
      context: context,
      builder: (_) =>
          DiscountCodeDialog(initialCode: _code.isEmpty ? coupons.firstOrNull?.code : _code),
    );
    if (code != null && mounted) setState(() => _code = code);
  }

  void _pay() {
    if (widget.course.id == null) {
      ScaffoldMessenger.of(context)
        ..clearSnackBars()
        ..showSnackBar(
          const SnackBar(content: Text("This course isn't available for purchase yet.")),
        );
      return;
    }
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => PaymentStatusScreen(course: widget.course, discountCode: _code),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = context.scale;
    final course = widget.course;
    final coupons = _coupons();
    final applied = coupons
        .where((c) => c.code.toLowerCase() == _code.toLowerCase() && c.percent > 0)
        .firstOrNull;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark,
      child: Scaffold(
        backgroundColor: Colors.white,
        body: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 640),
            child: Column(
              children: [
                _Header(courseId: course.id),
                Expanded(
                  child: SingleChildScrollView(
                    padding: EdgeInsets.fromLTRB(s(16), s(16), s(16), s(24)),
                    child: Column(
                      children: [
                        _PriceCard(course: course, discountPercent: applied?.percent ?? 0),
                        SizedBox(height: s(28)),
                        _OffersCard(
                          couponText: switch ((applied, _code)) {
                            (final coupon?, _) => '${coupon.code} applied, ${coupon.percent}% off',
                            (_, final code) when code.isNotEmpty =>
                              '$code will be checked at payment',
                            _ => switch (coupons.length) {
                              0 => 'Have a coupon code?',
                              1 => '1 coupon available',
                              final count => '$count coupons available',
                            },
                          },
                          onCoupons: () => _enterCode(coupons),
                          onCashBack: () => showComingSoon(context, 'The Amazon Pay offer'),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        bottomNavigationBar: SafeArea(
          minimum: EdgeInsets.only(bottom: s(20)),
          child: Center(
            heightFactor: 1,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 640),
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: s(16)),
                child: Tappable(
                  onTap: _pay,
                  child: Container(
                    height: s(50),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      gradient: DesignColors.greenGradient,
                      borderRadius: BorderRadius.circular(s(12)),
                    ),
                    child: Text(
                      'Apply Now',
                      style: spartan(context, 18, FontWeight.w600, color: Colors.white),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.courseId});

  final String? courseId;

  @override
  Widget build(BuildContext context) {
    final s = context.scale;
    final top = math.max(MediaQuery.paddingOf(context).top + s(4), s(52));
    return Padding(
      padding: EdgeInsets.fromLTRB(s(16), top, s(16), s(12)),
      child: Row(
        children: [
          Tappable(
            onTap: () => Navigator.of(context).maybePop(),
            label: 'Back',
            child: const RoundButton(child: DesignIcon(CourseAssets.back, width: 20, height: 18)),
          ),
          SizedBox(width: s(12)),
          Expanded(
            child: Semantics(
              header: true,
              child: Text('Checkout', style: spartan(context, 24, FontWeight.w700)),
            ),
          ),
          SaveCourseButton(courseId: courseId),
        ],
      ),
    );
  }
}

class _Card extends StatelessWidget {
  const _Card({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final s = context.scale;
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(s(12)),
        boxShadow: [
          BoxShadow(color: const Color(0x1F000000), blurRadius: s(8), offset: Offset(s(1), s(1))),
        ],
      ),
      child: child,
    );
  }
}

String _rupees(int amount) => '₹${formatThousands(amount)}';

/// The old price struck through, where there is one, and the price to pay.
class _Price extends StatelessWidget {
  const _Price({required this.now, this.before, this.axis = Axis.horizontal});

  final int now;
  final int? before;
  final Axis axis;

  @override
  Widget build(BuildContext context) {
    final s = context.scale;
    return Flex(
      direction: axis,
      mainAxisSize: MainAxisSize.min,
      spacing: s(7),
      children: [
        if (before != null && before! > now)
          Text(
            _rupees(before!),
            semanticsLabel: 'Was ${_rupees(before!)}',
            style: spartan(
              context,
              14,
              FontWeight.w500,
              color: DesignColors.muted,
            ).copyWith(decoration: TextDecoration.lineThrough, decorationColor: DesignColors.muted),
          ),
        Text(
          _rupees(now),
          style: spartan(context, 20, FontWeight.w600, color: DesignColors.darkGreen),
        ),
      ],
    );
  }
}

class _PriceCard extends StatelessWidget {
  const _PriceCard({required this.course, required this.discountPercent});

  final Course course;
  final int discountPercent;

  @override
  Widget build(BuildContext context) {
    final s = context.scale;
    final amount = course.priceAmount;
    return _Card(
      child: Column(
        children: [
          Padding(
            padding: EdgeInsets.fromLTRB(s(12), s(12), s(13), s(12)),
            child: Row(
              children: [
                AppImage(
                  course.image,
                  width: s(78),
                  height: s(55),
                  cacheWidth: (s(78) * MediaQuery.devicePixelRatioOf(context) * 1.5).round(),
                  borderRadius: BorderRadius.circular(s(8)),
                ),
                SizedBox(width: s(8)),
                Expanded(
                  child: Text(
                    course.title,
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                    style: spartan(context, 14, FontWeight.w600),
                  ),
                ),
                if (amount != null) ...[
                  SizedBox(width: s(8)),
                  _Price(now: amount, before: course.mrp, axis: Axis.vertical),
                ],
              ],
            ),
          ),
          Container(height: s(2), color: const Color(0xFFEDEDED)),
          Container(
            constraints: BoxConstraints(minHeight: s(72)),
            padding: EdgeInsets.fromLTRB(s(12), s(12), s(13), s(12)),
            child: _toPay(context, amount),
          ),
        ],
      ),
    );
  }

  Widget _toPay(BuildContext context, int? amount) {
    final s = context.scale;
    // The sample course can't be bought, and shows the design's plain prices.
    final sample = course.id == null;
    final price = amount == null
        ? null
        : PriceBreakdown.fromBaseAmount(amount, discountPercent: discountPercent);
    final gst = sample ? 0 : price?.gst ?? 0;
    final notes = [
      if (gst > 0) 'Includes ${_rupees(gst)} GST (18%)',
      if (price != null && price.hasDiscount) 'Coupon: ${_rupees(price.discountAmount)} off',
    ];
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: s(5),
            children: [
              Text('To Pay', style: spartan(context, 24, FontWeight.w600)),
              for (final note in notes)
                Text(note, style: spartan(context, 13, FontWeight.w500, color: DesignColors.muted)),
            ],
          ),
        ),
        if (price == null)
          Text('Shown at payment', style: spartan(context, 14, FontWeight.w500))
        else
          _Price(
            now: price.basePrice + gst - price.discountAmount,
            before: course.mrp ?? price.basePrice + gst,
          ),
      ],
    );
  }
}

class _OffersCard extends StatelessWidget {
  const _OffersCard({required this.couponText, required this.onCoupons, required this.onCashBack});

  final String couponText;
  final VoidCallback onCoupons;
  final VoidCallback onCashBack;

  @override
  Widget build(BuildContext context) {
    final s = context.scale;
    return _Card(
      child: Padding(
        padding: EdgeInsets.fromLTRB(s(12), s(14), s(12), s(17)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Semantics(
              header: true,
              child: Text('Coupons & Offers', style: spartan(context, 18, FontWeight.w600)),
            ),
            SizedBox(height: s(13)),
            Tappable(
              onTap: onCoupons,
              child: _offer(
                context,
                'assets/images/checkout/coupon.svg',
                couponText,
                const DesignIcon(ProfileImages.chevron, width: 25, color: DesignColors.muted),
              ),
            ),
            Container(
              height: s(1),
              margin: EdgeInsets.fromLTRB(0, s(13), s(6), s(13)),
              color: DesignColors.line,
            ),
            _offer(
              context,
              'assets/images/checkout/amazon_pay.svg',
              'Get up to ₹200 cash back with Amazon Pay UPI',
              Tappable(
                onTap: onCashBack,
                child: Container(
                  width: s(74),
                  height: s(22),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(s(4)),
                    border: Border.all(color: DesignColors.darkGreen),
                  ),
                  child: Text(
                    'Apply',
                    style: spartan(context, 12, FontWeight.w600, color: DesignColors.darkGreen),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _offer(BuildContext context, String icon, String text, Widget trailing) {
    final s = context.scale;
    return Row(
      children: [
        DesignIcon(icon, width: 38),
        SizedBox(width: s(8)),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'COUPONS',
                style: spartan(context, 12, FontWeight.w500, color: DesignColors.muted),
              ),
              SizedBox(height: s(4)),
              Text(text, style: spartan(context, 16, FontWeight.w500)),
            ],
          ),
        ),
        SizedBox(width: s(8)),
        trailing,
      ],
    );
  }
}
