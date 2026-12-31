import 'package:flutter/material.dart';

import '../../../../core/utils/responsive.dart';
import '../../../../core/widgets/tappable.dart';
import '../../../wishlist/widgets/wishlist_heart_button.dart';
import 'course_assets.dart';
import 'section_parts.dart';

/// Saves a course to the wishlist. The sample course has no id, and can't be.
class SaveCourseButton extends StatelessWidget {
  const SaveCourseButton({super.key, required this.courseId});

  final String? courseId;

  @override
  Widget build(BuildContext context) {
    final id = courseId;
    if (id != null) {
      return WishlistHeartButton(
        courseId: id,
        builder: (context, saved) => BookmarkButton(saved: saved),
      );
    }
    return Tappable(
      onTap: () => ScaffoldMessenger.of(context)
        ..clearSnackBars()
        ..showSnackBar(const SnackBar(content: Text("This course can't be saved yet."))),
      label: 'Save course',
      child: const BookmarkButton(),
    );
  }
}

/// The bookmark, filled in once [saved].
class BookmarkButton extends StatelessWidget {
  const BookmarkButton({super.key, this.saved = false});

  final bool saved;

  @override
  Widget build(BuildContext context) {
    final s = context.scale;
    return RoundButton(
      // Drawn with the round button in the design: its middle is the icon.
      child: OverflowBox(
        maxWidth: s(51.2),
        maxHeight: s(51.2),
        child: DesignIcon(saved ? CourseAssets.bookmarkFilled : CourseAssets.bookmark, width: 51.2),
      ),
    );
  }
}

/// A white 40 px circle with a soft shadow.
class RoundButton extends StatelessWidget {
  const RoundButton({super.key, required this.child});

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
