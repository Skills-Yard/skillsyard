import 'dart:async';

import 'package:razorpay_flutter/razorpay_flutter.dart';

sealed class RazorpayCheckoutOutcome {}

class RazorpayCheckoutSuccess extends RazorpayCheckoutOutcome {
  RazorpayCheckoutSuccess({
    required this.paymentId,
    required this.orderId,
    required this.signature,
  });

  final String paymentId;
  final String? orderId;
  final String? signature;
}

class RazorpayCheckoutFailure extends RazorpayCheckoutOutcome {
  RazorpayCheckoutFailure({required this.code, required this.message});

  final int code;
  final String message;
}

/// Fires when the user backs out of the checkout sheet without paying —
/// Razorpay's SDKs report this as a payment error with a "cancelled"
/// description rather than a distinct event, so this class only exists at
/// this wrapper's level, not the plugin's.
class RazorpayCheckoutCancelled extends RazorpayCheckoutOutcome {}

/// Thin wrapper around `razorpay_flutter`'s event-listener API, exposing
/// one awaitable [open] call instead. A fresh [Razorpay] instance is
/// created per attempt and cleared once it resolves, so listeners from a
/// previous checkout can never fire into a new one.
class RazorpayCheckoutService {
  Future<RazorpayCheckoutOutcome> open({
    required String keyId,
    required String orderId,
    required int amountInPaise,
    required String currency,
    required String name,
    required String description,
  }) async {
    final razorpay = Razorpay();
    final completer = Completer<RazorpayCheckoutOutcome>();

    void complete(RazorpayCheckoutOutcome outcome) {
      if (!completer.isCompleted) completer.complete(outcome);
    }

    razorpay.on(Razorpay.EVENT_PAYMENT_SUCCESS, (PaymentSuccessResponse response) {
      complete(
        RazorpayCheckoutSuccess(
          paymentId: response.paymentId ?? '',
          orderId: response.orderId,
          signature: response.signature,
        ),
      );
    });

    razorpay.on(Razorpay.EVENT_PAYMENT_ERROR, (PaymentFailureResponse response) {
      final message = response.message ?? '';
      // A user-initiated dismissal is reported as an error whose message
      // mentions cancellation — surfaced as a distinct, non-alarming
      // outcome instead of a scary "payment failed" screen.
      if (message.toLowerCase().contains('cancel')) {
        complete(RazorpayCheckoutCancelled());
      } else {
        complete(
          RazorpayCheckoutFailure(
            code: response.code ?? 0,
            message: message.isEmpty ? 'Payment failed.' : message,
          ),
        );
      }
    });

    razorpay.on(Razorpay.EVENT_EXTERNAL_WALLET, (ExternalWalletResponse response) {
      // Only the standard card/UPI/netbanking flow is handled — an
      // external wallet pick is treated the same as backing out, rather
      // than as a (client-unverifiable) success.
      complete(RazorpayCheckoutCancelled());
    });

    razorpay.open({
      'key': keyId,
      'order_id': orderId,
      'amount': amountInPaise,
      'currency': currency,
      'name': name,
      'description': description,
    });

    try {
      return await completer.future;
    } finally {
      razorpay.clear();
    }
  }
}
