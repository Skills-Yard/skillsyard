import 'package:flutter/material.dart';

import '../../../core/theme/app_text_styles.dart';
import '../../../core/utils/responsive.dart';

class CourseDescriptionSection extends StatefulWidget {
  const CourseDescriptionSection({super.key, required this.description});

  final String description;

  @override
  State<CourseDescriptionSection> createState() => _CourseDescriptionSectionState();
}

class _CourseDescriptionSectionState extends State<CourseDescriptionSection> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Description', style: AppTextStyles.h2),
        SizedBox(height: context.scale(12)),
        Text(
          widget.description,
          style: AppTextStyles.body,
          maxLines: _expanded ? null : 3,
          overflow: _expanded ? TextOverflow.visible : TextOverflow.ellipsis,
        ),
        TextButton(
          onPressed: () => setState(() => _expanded = !_expanded),
          child: Text(_expanded ? 'Show less' : 'Show more'),
        ),
      ],
    );
  }
}
