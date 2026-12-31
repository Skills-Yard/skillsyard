import 'package:flutter/material.dart';

import '../../../core/theme/design_text.dart';
import '../../../core/utils/responsive.dart';
import '../../../core/widgets/tappable.dart';
import '../../account/profile_images.dart';
import '../../course_detail/widgets/design/section_parts.dart';
import '../models/enrolled_course.dart';

/// The course being learned now, or a way to find a first one.
class OngoingCard extends StatelessWidget {
  const OngoingCard({super.key, required this.enrolled, required this.onTap});

  final EnrolledCourse? enrolled;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final s = context.scale;
    final course = enrolled;
    final percent = (course?.completionPercentage ?? 0).clamp(0, 100).round();
    return Tappable(
      onTap: onTap,
      child: Container(
        constraints: BoxConstraints(minHeight: s(121)),
        padding: EdgeInsets.fromLTRB(s(13), s(16), s(16), s(16)),
        decoration: BoxDecoration(
          color: const Color(0xFFF5FBF9),
          borderRadius: BorderRadius.circular(s(12)),
          border: Border.all(color: Colors.white, width: s(2)),
          boxShadow: [
            BoxShadow(
              color: const Color(0x33116F46),
              blurRadius: s(8.5),
              offset: Offset(s(1), s(1)),
            ),
          ],
        ),
        child: Row(
          children: [
            Image.asset(
              ProfileImages.ongoing,
              width: s(75),
              height: s(55),
              excludeFromSemantics: true,
            ),
            SizedBox(width: s(15)),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    height: s(22),
                    padding: EdgeInsets.symmetric(horizontal: s(9)),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(s(33)),
                      border: Border.all(color: DesignColors.ink),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const DesignIcon(ProfileImages.play, width: 8.6, height: 9),
                        SizedBox(width: s(4)),
                        Text(
                          course == null ? 'Get started' : 'Ongoing',
                          style: spartan(context, 14, FontWeight.w500),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: s(8)),
                  Text(
                    course?.course.title ?? 'Start your first course',
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: spartan(context, 20, FontWeight.w600),
                  ),
                  SizedBox(height: s(4)),
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Text(
                                course == null ? 'Pick what to learn' : '$percent% Completed',
                                style: spartan(context, 14, FontWeight.w500),
                              ),
                            ),
                            if (course != null) ...[
                              SizedBox(height: s(4)),
                              _ProgressBar(percent / 100),
                            ],
                          ],
                        ),
                      ),
                      SizedBox(width: s(16)),
                      Container(
                        width: s(109),
                        height: s(32),
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(s(200)),
                          gradient: DesignColors.greenGradient,
                        ),
                        child: Text(
                          course == null ? 'Explore' : 'Continue',
                          style: spartan(context, 16, FontWeight.w700, color: Colors.white),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ProgressBar extends StatelessWidget {
  const _ProgressBar(this.value);

  final double value;

  @override
  Widget build(BuildContext context) {
    final s = context.scale;
    return Container(
      height: s(8),
      alignment: Alignment.centerLeft,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: const Color(0xFF494A4F),
        borderRadius: BorderRadius.circular(s(8)),
      ),
      child: FractionallySizedBox(
        widthFactor: value,
        heightFactor: 1,
        child: DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(s(8)),
            gradient: const LinearGradient(colors: [Color(0xFF106C44), Color(0xFF4BD598)]),
          ),
        ),
      ),
    );
  }
}
