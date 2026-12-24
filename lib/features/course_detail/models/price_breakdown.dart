import '../../../core/utils/number_format.dart';

/// Course price + 18% GST (on the course price itself) − promo discount (if
/// any, also off the course price) = Total — for display only. The amount
/// actually charged always comes from the backend's own `/transactions`
/// response, never from this calculation.
class PriceBreakdown {
  const PriceBreakdown({
    required this.basePrice,
    required this.discountPercent,
    required this.discountAmount,
    required this.gst,
    required this.total,
  });

  factory PriceBreakdown.fromBaseAmount(int baseAmountRupees, {int discountPercent = 0}) {
    final gstAmount = (baseAmountRupees * 0.18).round();
    final discountAmount =
        discountPercent > 0 ? (baseAmountRupees * discountPercent / 100).round() : 0;
    return PriceBreakdown(
      basePrice: baseAmountRupees,
      discountPercent: discountPercent,
      discountAmount: discountAmount,
      gst: gstAmount,
      total: baseAmountRupees + gstAmount - discountAmount,
    );
  }

  final int basePrice;
  final int discountPercent;
  final int discountAmount;
  final int gst;
  final int total;

  bool get hasDiscount => discountPercent > 0;

  String get basePriceLabel => '₹${formatThousands(basePrice)}.00';
  String get discountLabel => '-₹${formatThousands(discountAmount)}.00';
  String get gstLabel => '₹${formatThousands(gst)}.00';
  String get totalLabel => '₹${formatThousands(total)}.00';
}
