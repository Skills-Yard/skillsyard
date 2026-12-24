import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/utils/responsive.dart';

/// Asks whether the user has a discount code before starting checkout.
/// Pops with the entered code (trimmed, possibly empty) on "Continue", or
/// `null` if the user closes the dialog without proceeding.
class DiscountCodeDialog extends StatefulWidget {
  const DiscountCodeDialog({super.key});

  @override
  State<DiscountCodeDialog> createState() => _DiscountCodeDialogState();
}

class _DiscountCodeDialogState extends State<DiscountCodeDialog> {
  final _codeController = TextEditingController();

  @override
  void dispose() {
    _codeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Padding(
        padding: EdgeInsets.all(context.scale(20)),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(child: Text('Do you have a discount code?', style: AppTextStyles.h2)),
                IconButton(
                  onPressed: () => Navigator.of(context).pop(),
                  icon: const Icon(Icons.close, color: AppColors.textPrimary),
                ),
              ],
            ),
            Text(
              "Enter it below if you have one — otherwise just continue.",
              style: AppTextStyles.bodyMuted,
            ),
            SizedBox(height: context.scale(20)),
            TextField(
              controller: _codeController,
              textCapitalization: TextCapitalization.characters,
              decoration: const InputDecoration(hintText: 'Discount code (optional)'),
            ),
            SizedBox(height: context.scale(20)),
            ElevatedButton(
              onPressed: () => Navigator.of(context).pop(_codeController.text.trim()),
              child: const Text('Continue to Payment'),
            ),
          ],
        ),
      ),
    );
  }
}
