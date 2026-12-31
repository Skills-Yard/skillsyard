import 'package:flutter/material.dart';

import '../../../core/theme/design_text.dart';
import '../../../core/utils/responsive.dart';
import '../../../core/widgets/app_image.dart';
import '../../../core/widgets/tappable.dart';
import '../models/enrolled_course.dart';

/// A course in "My Course Library".
class LibraryTile extends StatelessWidget {
  const LibraryTile({
    super.key,
    required this.enrolled,
    required this.onTap,
    required this.trailing,
    this.certificate = false,
  });

  final EnrolledCourse enrolled;
  final VoidCallback onTap;
  final Widget trailing;

  /// Shows the course's certificate in place of how far the user has come.
  final bool certificate;

  @override
  Widget build(BuildContext context) {
    final s = context.scale;
    final percent = enrolled.completionPercentage.clamp(0, 100).round();
    return Tappable(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: s(6), vertical: s(12)),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(s(8)),
          border: Border.all(color: DesignColors.line),
        ),
        child: Row(
          children: [
            AppImage(
              enrolled.course.image,
              width: s(96),
              height: s(60),
              cacheWidth: (s(96) * MediaQuery.devicePixelRatioOf(context) * 1.5).round(),
              borderRadius: BorderRadius.circular(s(8)),
            ),
            SizedBox(width: s(8)),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    enrolled.course.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: spartan(context, 20, FontWeight.w600),
                  ),
                  SizedBox(height: s(5)),
                  Text(
                    certificate
                        ? 'Certificate of completion'
                        : '${enrolled.lessonsCompleted} of ${enrolled.totalLessons} lessons',
                    style: spartan(context, 14, FontWeight.w500, color: DesignColors.muted),
                  ),
                  if (!certificate) ...[
                    SizedBox(height: s(5)),
                    Text('$percent% Completed', style: spartan(context, 14, FontWeight.w500)),
                  ],
                ],
              ),
            ),
            SizedBox(width: s(8)),
            trailing,
          ],
        ),
      ),
    );
  }
}
