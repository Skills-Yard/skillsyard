import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';
import '../utils/responsive.dart';
import 'category_list.dart';

/// Shared "nothing saved yet" layout used by the Wishlist and My Learning
/// tabs — a doodle illustration, a headline/subtitle pair, and the browse
/// categories list underneath.
class EmptyStateBrowseScreen extends StatelessWidget {
  const EmptyStateBrowseScreen({
    super.key,
    required this.appBarTitle,
    required this.headline,
    required this.subtitle,
    this.actions,
  });

  final String appBarTitle;
  final String headline;
  final String subtitle;

  /// App bar actions; defaults to the cast button.
  final List<Widget>? actions;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(appBarTitle, style: AppTextStyles.h2),
        actions: actions ??
            [
              IconButton(
                onPressed: () {},
                icon: const Icon(Icons.cast, color: AppColors.textPrimary),
              ),
            ],
      ),
      body: SafeArea(
        child: ResponsiveCenter(
          child: ListView(
            children: [
              SizedBox(height: context.scale(40)),
              const _DoodleIllustration(),
              SizedBox(height: context.scale(40)),
              Text(headline, textAlign: TextAlign.center, style: AppTextStyles.h1),
              SizedBox(height: context.scale(8)),
              Text(subtitle, textAlign: TextAlign.center, style: AppTextStyles.bodyMuted),
              SizedBox(height: context.scale(56)),
              Text('Browse categories', style: AppTextStyles.h2),
              const CategoryList(),
              SizedBox(height: context.scale(32)),
            ],
          ),
        ),
      ),
    );
  }
}

class _DoodleIllustration extends StatelessWidget {
  const _DoodleIllustration();

  @override
  Widget build(BuildContext context) {
    final double size = context.scale(140);
    return SizedBox(
      height: size,
      width: size,
      child: Stack(
        children: [
          Positioned(
            top: 0,
            right: context.scale(10),
            child: Transform.rotate(
              angle: -0.25,
              child: Icon(Icons.menu_book_outlined, size: context.scale(56), color: AppColors.textPrimary),
            ),
          ),
          Positioned(
            bottom: context.scale(10),
            left: 0,
            child: Transform.rotate(
              angle: 0.15,
              child: Icon(Icons.smart_display_outlined, size: context.scale(52), color: AppColors.textPrimary),
            ),
          ),
          Positioned(
            bottom: 0,
            right: 0,
            child: Transform.rotate(
              angle: -0.08,
              child: Icon(Icons.image_outlined, size: context.scale(58), color: AppColors.textPrimary),
            ),
          ),
        ],
      ),
    );
  }
}
