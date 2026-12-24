import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/utils/responsive.dart';

class CourseLearnSection extends StatefulWidget {
  const CourseLearnSection({super.key, required this.outcomes});

  final List<String> outcomes;

  @override
  State<CourseLearnSection> createState() => _CourseLearnSectionState();
}

class _CourseLearnSectionState extends State<CourseLearnSection> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    final visible = _expanded ? widget.outcomes : widget.outcomes.take(4).toList();
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(context.scale(16)),
      decoration: BoxDecoration(
        border: Border.all(color: AppColors.border),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text("What you'll learn", style: AppTextStyles.h2),
          SizedBox(height: context.scale(14)),
          for (final outcome in visible) ...[
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.check, size: context.scale(18), color: AppColors.primary),
                SizedBox(width: context.scale(10)),
                Expanded(child: Text(outcome, style: AppTextStyles.body)),
              ],
            ),
            SizedBox(height: context.scale(10)),
          ],
          if (widget.outcomes.length > 4)
            TextButton(
              onPressed: () => setState(() => _expanded = !_expanded),
              child: Text(_expanded ? 'Show less' : 'Show more'),
            ),
        ],
      ),
    );
  }
}
