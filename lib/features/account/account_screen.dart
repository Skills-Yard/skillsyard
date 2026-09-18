import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';

class AccountScreen extends StatelessWidget {
  const AccountScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: Text('Account', style: AppTextStyles.h2)),
      body: Center(
        child: Text('Account settings coming soon.', style: AppTextStyles.bodyMuted),
      ),
    );
  }
}
