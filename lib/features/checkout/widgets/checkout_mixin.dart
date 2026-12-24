import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../home/models/course.dart';
import '../payment_status_screen.dart';
import 'discount_code_dialog.dart';

/// Drives "Buy now": asks for an optional discount code, then hands off to
/// [PaymentStatusScreen] which runs the actual checkout. When [promoCode] is
/// given (the course was opened from a live promotional banner), that code
/// is used directly and the dialog is skipped entirely.
mixin CheckoutMixin<T extends ConsumerStatefulWidget> on ConsumerState<T> {
  Future<void> startCheckout(Course course, {String? promoCode}) async {
    if (course.id == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("This course isn't available for purchase yet.")),
      );
      return;
    }

    String discountCode;
    if (promoCode != null && promoCode.isNotEmpty) {
      discountCode = promoCode;
    } else {
      final entered = await showDialog<String>(
        context: context,
        builder: (_) => const DiscountCodeDialog(),
      );
      if (entered == null) return; // dialog closed without continuing
      discountCode = entered;
    }
    if (!mounted) return;

    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => PaymentStatusScreen(course: course, discountCode: discountCode),
      ),
    );
  }
}
