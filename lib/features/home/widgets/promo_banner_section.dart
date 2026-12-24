import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/utils/responsive.dart';
import '../../../core/widgets/app_image.dart';
import '../../course_detail/course_detail_screen.dart';
import '../provider/promotional_campaign_provider.dart';

/// Live promotional campaigns, fetched from the backend and matched to a
/// real course from the catalog — a horizontally scrollable strip, same
/// pattern as [CourseSection]. Shows nothing while loading or on error
/// (and once there are no live campaigns) rather than reserving space for
/// content that may never apply.
class PromoBannerSection extends ConsumerWidget {
  const PromoBannerSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final banners = ref.watch(activePromoBannersProvider);
    return banners.maybeWhen(
      data: (data) {
        if (data.isEmpty) return const SizedBox.shrink();
        return IntrinsicHeight(
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (int i = 0; i < data.length; i++) ...[
                  if (i != 0) SizedBox(width: context.scale(14)),
                  _PromoCard(banner: data[i]),
                ],
              ],
            ),
          ),
        );
      },
      orElse: () => const SizedBox.shrink(),
    );
  }
}

class _PromoCard extends StatelessWidget {
  const _PromoCard({required this.banner});

  final PromoBanner banner;

  void _openCourse(BuildContext context) {
    final campaign = banner.campaign;
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => CourseDetailScreen(
          course: banner.course,
          promoCode: campaign.discountCode,
          promoDiscountPercent: campaign.discountPercent,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final campaign = banner.campaign;
    final hasImage = campaign.bannerImage.isNotEmpty;

    return GestureDetector(
      onTap: () => _openCourse(context),
      child: Container(
        width: context.scale(280),
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: AppColors.accentSurface,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Stack(
          children: [
            if (hasImage) Positioned.fill(child: AppImage(campaign.bannerImage, fit: BoxFit.cover)),
            if (hasImage)
              Positioned.fill(
                child: DecoratedBox(
                  decoration: BoxDecoration(color: AppColors.black.withValues(alpha: 0.35)),
                ),
              ),
            Padding(
              padding: EdgeInsets.all(context.scale(16)),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: context.scale(8),
                      vertical: context.scale(3),
                    ),
                    decoration: BoxDecoration(
                      color: hasImage ? AppColors.white : AppColors.accent,
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text(
                      '${campaign.discountPercent}% OFF',
                      style: AppTextStyles.caption.copyWith(
                        color: hasImage ? AppColors.accent : AppColors.onDark,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  SizedBox(height: context.scale(8)),
                  Text(
                    campaign.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.h3.copyWith(color: hasImage ? AppColors.white : null),
                  ),
                  SizedBox(height: context.scale(4)),
                  Text(
                    campaign.description,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.caption.copyWith(
                      color: hasImage ? AppColors.white : AppColors.textSecondary,
                    ),
                  ),
                  SizedBox(height: context.scale(8)),
                  Text(
                    'Code: ${campaign.discountCode}',
                    style: AppTextStyles.bodyText3.copyWith(
                      color: hasImage ? AppColors.white : AppColors.textPrimary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  // SizedBox(height: context.scale(10)),
                  // SizedBox(
                  //   width: double.infinity,
                  //   child: ElevatedButton(
                  //     onPressed: () => _openCourse(context),
                  //     style: ElevatedButton.styleFrom(
                  //       backgroundColor: hasImage ? AppColors.white : AppColors.accent,
                  //       foregroundColor: hasImage ? AppColors.accent : AppColors.onDark,
                  //       padding: EdgeInsets.symmetric(vertical: context.scale(8)),
                  //     ),
                  //     child: const Text('Grab Offer'),
                  //   ),
                  // ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
