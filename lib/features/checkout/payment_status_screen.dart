import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/network/api_exception.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/utils/responsive.dart';
import '../home/main_shell.dart';
import '../home/models/course.dart';
import '../my_learning/provider/my_courses_provider.dart';
import 'data/razorpay_checkout_service.dart';
import 'provider/transaction_provider.dart';

enum _PaymentStage { processing, success, failure }

/// Full-screen payment flow reached after the discount-code step — runs
/// create-transaction → Razorpay checkout → verify-transaction, showing a
/// dedicated view for each stage instead of a button spinner + snackbar.
class PaymentStatusScreen extends ConsumerStatefulWidget {
  const PaymentStatusScreen({super.key, required this.course, required this.discountCode});

  final Course course;
  final String discountCode;

  @override
  ConsumerState<PaymentStatusScreen> createState() => _PaymentStatusScreenState();
}

class _PaymentStatusScreenState extends ConsumerState<PaymentStatusScreen> {
  _PaymentStage _stage = _PaymentStage.processing;
  String _failureMessage = 'Something went wrong. Please try again.';

  @override
  void initState() {
    super.initState();
    _runPayment();
  }

  Future<void> _runPayment() async {
    setState(() => _stage = _PaymentStage.processing);

    final courseId = widget.course.id;
    if (courseId == null) {
      _fail("This course isn't available for purchase.");
      return;
    }

    try {
      final transactionApi = ref.read(transactionApiProvider);
      final description = 'Enrollment for ${widget.course.title}';
      final created = await transactionApi.createTransaction(
        courseId: courseId,
        discountCode: widget.discountCode,
        description: description,
      );
      if (!mounted) return;

      final outcome = await RazorpayCheckoutService().open(
        keyId: created.keyId,
        orderId: created.orderId,
        amountInPaise: created.finalAmount,
        currency: created.currency,
        name: 'SkillsYard',
        description: description,
      );
      if (!mounted) return;

      switch (outcome) {
        case RazorpayCheckoutSuccess(:final paymentId, :final orderId, :final signature):
          final result = await transactionApi.verifyTransaction(
            razorpayOrderId: orderId ?? created.orderId,
            razorpayPaymentId: paymentId,
            razorpaySignature: signature ?? '',
          );
          if (!mounted) return;
          if (result.success) {
            _succeed();
          } else {
            _fail('Payment could not be confirmed. Please contact support.');
          }
        case RazorpayCheckoutFailure(:final message):
          _fail(message);
        case RazorpayCheckoutCancelled():
          // User backed out on purpose — just return to the course.
          if (mounted) Navigator.of(context).pop();
      }
    } on ApiException catch (e) {
      _fail(e.message);
    } catch (_) {
      _fail('Something went wrong. Please try again.');
    }
  }

  void _succeed() {
    if (!mounted) return;
    // The new enrollment won't show in My Learning until this refetches.
    ref.invalidate(myCoursesProvider);
    setState(() => _stage = _PaymentStage.success);
    // Brief pause so the success state actually gets seen, then land on
    // the main app — replacing the whole stack rather than pushing on top.
    Future.delayed(const Duration(milliseconds: 1600), () {
      if (!mounted) return;
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (_) => const MainShell()),
        (route) => false,
      );
    });
  }

  void _fail(String message) {
    if (!mounted) return;
    setState(() {
      _stage = _PaymentStage.failure;
      _failureMessage = message;
    });
  }

  @override
  Widget build(BuildContext context) {
    // Blocks swiping/back navigation away mid-payment — the Razorpay sheet
    // already gives the user its own way out (surfaced as
    // RazorpayCheckoutCancelled), so there's no legitimate reason to leave
    // this screen while a real payment attempt is in flight.
    return PopScope(
      canPop: _stage != _PaymentStage.processing,
      child: Scaffold(
        backgroundColor: AppColors.background,
        body: SafeArea(
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: context.pagePadding),
            child: Center(
              child: switch (_stage) {
                _PaymentStage.processing => const _StatusView(
                    title: 'Processing your payment…',
                    subtitle: "Please don't close or go back.",
                  ),
                _PaymentStage.success => const _StatusView(
                    icon: Icons.check_circle,
                    iconColor: AppColors.primary,
                    title: 'Payment Successful!',
                    subtitle: "You're enrolled — taking you home…",
                  ),
                _PaymentStage.failure => _StatusView(
                    icon: Icons.error_outline,
                    iconColor: AppColors.error,
                    title: 'Payment Failed',
                    subtitle: _failureMessage,
                    actions: [
                      ElevatedButton(onPressed: _runPayment, child: const Text('Try Again')),
                      SizedBox(height: context.scale(12)),
                      OutlinedButton(
                        onPressed: () => Navigator.of(context).pop(),
                        child: const Text('Back'),
                      ),
                    ],
                  ),
              },
            ),
          ),
        ),
      ),
    );
  }
}

class _StatusView extends StatelessWidget {
  const _StatusView({
    this.icon,
    this.iconColor = AppColors.primary,
    required this.title,
    required this.subtitle,
    this.actions,
  });

  final IconData? icon;
  final Color iconColor;
  final String title;
  final String subtitle;
  final List<Widget>? actions;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (icon == null)
          SizedBox(
            width: context.scale(64),
            height: context.scale(64),
            child: const CircularProgressIndicator(strokeWidth: 3),
          )
        else
          Icon(icon, size: context.scale(72), color: iconColor),
        SizedBox(height: context.scale(24)),
        Text(title, style: AppTextStyles.h1, textAlign: TextAlign.center),
        SizedBox(height: context.scale(10)),
        Text(subtitle, style: AppTextStyles.bodyMuted, textAlign: TextAlign.center),
        if (actions != null) ...[
          SizedBox(height: context.scale(28)),
          ...actions!,
        ],
      ],
    );
  }
}
