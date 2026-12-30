import 'package:flutter/material.dart';

import '../../../../core/theme/design_text.dart';
import '../../../../core/utils/responsive.dart';
import '../../../../core/widgets/tappable.dart';
import 'course_assets.dart';
import 'section_parts.dart';

/// The last day to apply. Change it here for a new batch; once it has passed,
/// the card stops counting down and says that applications are open.
final applicationDeadline = DateTime(2026, 6, 20);

/// "Take The Next Step Now!": the green card with both ways forward.
class NextStepCard extends StatelessWidget {
  const NextStepCard({
    super.key,
    required this.onApply,
    required this.onScheduleCall,
    this.months = 0,
    this.today,
  });

  final VoidCallback onApply;
  final VoidCallback onScheduleCall;

  /// The course's length, shown when there is no date to count down to.
  final int months;

  /// For tests; the current date otherwise.
  final DateTime? today;

  static const _months = [
    'January', 'February', 'March', 'April', 'May', 'June', //
    'July', 'August', 'September', 'October', 'November', 'December',
  ];

  static String _date(DateTime d) {
    final suffix = switch (d.day) {
      1 || 21 || 31 => 'st',
      2 || 22 => 'nd',
      3 || 23 => 'rd',
      _ => 'th',
    };
    return '${d.day}$suffix ${_months[d.month - 1]} ${d.year}';
  }

  @override
  Widget build(BuildContext context) {
    final s = context.scale;
    final now = today ?? DateTime.now();
    final daysLeft = DateTime.utc(
      applicationDeadline.year,
      applicationDeadline.month,
      applicationDeadline.day,
    ).difference(DateTime.utc(now.year, now.month, now.day)).inDays;
    final open = daysLeft >= 0;
    final right = switch (daysLeft) {
      0 => 'Last day',
      1 => '1 day left',
      > 1 => '$daysLeft days left',
      _ => months > 0 ? '$months month${months == 1 ? '' : 's'}' : null,
    };

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: s(16)),
      child: Container(
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(s(16)),
          gradient: const LinearGradient(
            begin: Alignment.bottomCenter,
            end: Alignment.topCenter,
            stops: [0, 0.5],
            colors: [Color(0xFF035231), Color(0xFF31AA59)],
          ),
        ),
        foregroundDecoration: BoxDecoration(
          borderRadius: BorderRadius.circular(s(16)),
          border: Border.all(color: const Color(0x1F000000)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              clipBehavior: Clip.antiAlias,
              constraints: BoxConstraints(minHeight: s(80)),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(s(16)),
              ),
              child: Stack(
                children: [
                  Positioned(
                    right: 0,
                    top: 0,
                    child: Opacity(
                      opacity: 0.24,
                      child: Image.asset(
                        CourseAssets.leaf,
                        width: s(249),
                        height: s(80),
                        fit: BoxFit.fill,
                        excludeFromSemantics: true,
                      ),
                    ),
                  ),
                  Padding(
                    padding: EdgeInsets.fromLTRB(s(18), s(18), s(12), s(10)),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            'Take The Next Step Now!',
                            style: spartan(context, 26, FontWeight.w700),
                          ),
                        ),
                        SizedBox(height: s(6)),
                        Text(
                          'Apply to the program or schedule a call.',
                          style: spartan(context, 14, FontWeight.w500, color: DesignColors.muted),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: EdgeInsets.fromLTRB(s(15), s(12), s(16), s(12)),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Flexible(
                    child: _Fact(
                      icon: CourseAssets.calendar,
                      text: open ? _date(applicationDeadline) : 'Applications open',
                    ),
                  ),
                  if (right != null) ...[
                    SizedBox(width: s(8)),
                    Flexible(
                      child: _Fact(icon: CourseAssets.clock, text: right),
                    ),
                  ],
                ],
              ),
            ),
            Padding(
              padding: EdgeInsets.fromLTRB(s(15), 0, s(16), s(16)),
              child: Row(
                children: [
                  Expanded(
                    child: CourseButton(
                      label: 'Apply Now',
                      onTap: onApply,
                      height: 42,
                      foreground: Colors.white,
                      border: Colors.white,
                    ),
                  ),
                  SizedBox(width: s(6)),
                  Expanded(
                    child: CourseButton(
                      label: 'Schedule a Call',
                      icon: CourseAssets.calendar,
                      onTap: onScheduleCall,
                      height: 42,
                      background: Colors.white,
                      foreground: DesignColors.green,
                    ),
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

class _Fact extends StatelessWidget {
  const _Fact({required this.icon, required this.text});

  final String icon;
  final String text;

  @override
  Widget build(BuildContext context) => FittedBox(
    fit: BoxFit.scaleDown,
    child: Row(
      children: [
        DesignIcon(icon, width: 15.7, color: Colors.white),
        SizedBox(width: context.scale(5)),
        Text(text, style: spartan(context, 14, FontWeight.w500, color: Colors.white)),
      ],
    ),
  );
}

/// The page's rounded button, with an optional icon.
class CourseButton extends StatelessWidget {
  const CourseButton({
    super.key,
    required this.label,
    required this.onTap,
    required this.height,
    required this.foreground,
    this.icon,
    this.background,
    this.border,
  });

  final String label;
  final VoidCallback onTap;
  final double height;
  final Color foreground;
  final String? icon;
  final Color? background;
  final Color? border;

  @override
  Widget build(BuildContext context) {
    final s = context.scale;
    return Tappable(
      onTap: onTap,
      child: Container(
        height: s(height),
        padding: EdgeInsets.symmetric(horizontal: s(8)),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: background,
          borderRadius: BorderRadius.circular(s(12)),
          border: border == null ? null : Border.all(color: border!),
        ),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Row(
            children: [
              if (icon != null) ...[
                DesignIcon(icon!, width: 15.7, color: foreground),
                SizedBox(width: s(10)),
              ],
              Text(label, style: spartan(context, 16, FontWeight.w600, color: foreground)),
            ],
          ),
        ),
      ),
    );
  }
}

/// "Talk to our adviser": the blue banner with the adviser standing out of it.
class AdviserBanner extends StatelessWidget {
  const AdviserBanner({super.key, required this.onScheduleCall});

  final VoidCallback onScheduleCall;

  @override
  Widget build(BuildContext context) {
    final s = context.scale;
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: s(16)),
      child: Tappable(
        onTap: onScheduleCall,
        child: SizedBox(
          height: s(119),
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Positioned.fill(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(s(18)),
                  child: Image.asset(CourseAssets.adviserBackground, fit: BoxFit.cover),
                ),
              ),
              Positioned(
                right: 0,
                bottom: 0,
                child: ClipRRect(
                  borderRadius: BorderRadius.only(bottomRight: Radius.circular(s(18))),
                  child: Image.asset(
                    CourseAssets.adviser,
                    width: s(165),
                    height: s(150),
                    excludeFromSemantics: true,
                  ),
                ),
              ),
              Positioned(
                left: s(20),
                top: s(18),
                width: s(182),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Talk to our adviser',
                        style: spartan(context, 20, FontWeight.w700, color: Colors.white),
                      ),
                      SizedBox(height: s(5)),
                      Text(
                        'for offers and course details.',
                        style: spartan(context, 14, FontWeight.w500, color: DesignColors.faint),
                      ),
                    ],
                  ),
                ),
              ),
              Positioned(
                left: s(16),
                top: s(71),
                child: Container(
                  width: s(133),
                  height: s(30),
                  alignment: Alignment.center,
                  padding: EdgeInsets.symmetric(horizontal: s(10)),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(s(72)),
                  ),
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text('Schedule a Call', style: spartan(context, 16, FontWeight.w600)),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
