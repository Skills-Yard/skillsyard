import 'package:flutter/material.dart';

import '../../../../core/theme/design_text.dart';
import '../../../../core/utils/responsive.dart';
import 'course_assets.dart';
import 'course_calls.dart';

/// The bar fixed to the bottom of the page.
class CourseBottomBar extends StatelessWidget {
  const CourseBottomBar({super.key, required this.onApply, required this.onScheduleCall});

  final VoidCallback onApply;
  final VoidCallback onScheduleCall;

  @override
  Widget build(BuildContext context) {
    final s = context.scale;
    return DecoratedBox(
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: DesignColors.faint)),
      ),
      child: SafeArea(
        top: false,
        minimum: EdgeInsets.only(bottom: s(20)),
        child: Padding(
          padding: EdgeInsets.fromLTRB(s(16), s(20), s(16), 0),
          child: Row(
            children: [
              Expanded(
                child: CourseButton(
                  label: 'Schedule a Call',
                  icon: CourseAssets.calendar,
                  onTap: onScheduleCall,
                  height: 50,
                  background: Colors.white,
                  foreground: DesignColors.ink,
                  border: DesignColors.faint,
                ),
              ),
              SizedBox(width: s(12)),
              Expanded(
                child: CourseButton(
                  label: 'Apply Now',
                  onTap: onApply,
                  height: 50,
                  background: DesignColors.green,
                  foreground: Colors.white,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
