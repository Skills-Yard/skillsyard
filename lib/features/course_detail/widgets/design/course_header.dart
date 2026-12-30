import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../../core/theme/design_text.dart';
import '../../../../core/utils/responsive.dart';
import '../../../../core/widgets/tappable.dart';
import '../../../wishlist/widgets/wishlist_heart_button.dart';
import 'course_assets.dart';
import 'section_parts.dart';

/// The photo at the top of the page, with the play button and rating, and
/// the rounded top edge of the white page over it.
class CourseHeaderPhoto extends StatelessWidget {
  const CourseHeaderPhoto({
    super.key,
    required this.rating,
    required this.reviewCount,
    this.onPlay,
  });

  final double rating;
  final int reviewCount;

  /// Null hides the play button, for a course without a preview video.
  final VoidCallback? onPlay;

  static const height = 355.0;

  @override
  Widget build(BuildContext context) {
    final s = context.scale;
    return SizedBox(
      height: s(height),
      child: Stack(
        children: [
          Positioned.fill(
            child: Image.asset(
              CourseAssets.hero,
              fit: BoxFit.cover,
              alignment: Alignment.topCenter,
            ),
          ),
          if (onPlay != null)
            Positioned(
              top: s(164),
              left: 0,
              right: 0,
              child: Center(
                child: Tappable(
                  onTap: onPlay,
                  label: 'Play the course preview',
                  child: const DesignIcon(CourseAssets.play, width: 62),
                ),
              ),
            ),
          Positioned(top: s(290), right: s(16), child: _RatingPill(rating, reviewCount)),
          Positioned(
            left: -s(5),
            right: -s(5),
            top: s(336),
            bottom: -1,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(s(38))),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _RatingPill extends StatelessWidget {
  const _RatingPill(this.rating, this.reviewCount);

  final double rating;
  final int reviewCount;

  String get _count =>
      reviewCount >= 1000 ? '${(reviewCount / 1000).toStringAsFixed(1)}k' : '$reviewCount';

  @override
  Widget build(BuildContext context) {
    final s = context.scale;
    return Container(
      height: s(32),
      constraints: BoxConstraints(minWidth: s(98)),
      padding: EdgeInsets.symmetric(horizontal: s(10)),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(s(200)),
        gradient: const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF4CD79A), Color(0xFF0D643E)],
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const DesignIcon(CourseAssets.star, width: 18),
          SizedBox(width: s(2)),
          Text(
            rating.toStringAsFixed(1),
            style: spartan(context, 18, FontWeight.w600, color: Colors.white),
          ),
          SizedBox(width: s(4)),
          Text(
            '($_count)',
            style: spartan(context, 12, FontWeight.w600, color: DesignColors.faint),
          ),
        ],
      ),
    );
  }
}

/// Back, share and save, staying at the top while the page scrolls. Once the
/// photo has gone ([solid]) they sit on a white strip, so that the page's
/// text doesn't run into them.
class CourseTopBar extends StatelessWidget {
  const CourseTopBar({super.key, this.courseId, this.onShare, this.solid = false});

  final String? courseId;
  final VoidCallback? onShare;
  final bool solid;

  @override
  Widget build(BuildContext context) {
    final s = context.scale;
    final top = math.max(MediaQuery.paddingOf(context).top + s(4), s(52));
    return AnimatedContainer(
      duration: const Duration(milliseconds: 180),
      padding: EdgeInsets.fromLTRB(s(16), top, s(16), s(8)),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: solid ? 1 : 0),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: solid ? 0.08 : 0),
            blurRadius: s(8),
            offset: Offset(0, s(2)),
          ),
        ],
      ),
      child: Row(
        children: [
          Tappable(
            onTap: () => Navigator.of(context).maybePop(),
            label: 'Back',
            child: const _RoundButton(child: DesignIcon(CourseAssets.back, width: 20, height: 18)),
          ),
          const Spacer(),
          if (onShare != null) ...[
            Tappable(
              onTap: onShare,
              label: 'Share',
              child: const _RoundButton(
                child: DesignIcon(CourseAssets.share, width: 20.5, height: 22.5),
              ),
            ),
            SizedBox(width: s(12)),
          ],
          if (courseId != null)
            WishlistHeartButton(
              courseId: courseId!,
              builder: (context, saved) => _RoundButton(
                // Drawn with the round button in the design: its middle is the icon.
                child: OverflowBox(
                  maxWidth: s(51.2),
                  maxHeight: s(51.2),
                  child: DesignIcon(
                    saved ? CourseAssets.bookmarkFilled : CourseAssets.bookmark,
                    width: 51.2,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _RoundButton extends StatelessWidget {
  const _RoundButton({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final s = context.scale;
    return Container(
      width: s(40),
      height: s(40),
      alignment: Alignment.center,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: Colors.white,
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(color: const Color(0x24000000), blurRadius: s(5.6), offset: Offset(0, s(1))),
        ],
      ),
      child: child,
    );
  }
}
