import 'package:flutter/material.dart';

import '../../../../core/theme/design_text.dart';
import '../../../../core/utils/responsive.dart';
import 'course_assets.dart';

/// Title, description and the three coloured highlight tiles.
class CourseIntro extends StatelessWidget {
  const CourseIntro({super.key, required this.title, required this.description});

  final String title;
  final String description;

  @override
  Widget build(BuildContext context) {
    final s = context.scale;
    final fullStack = title.toLowerCase().contains('full stack');
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: s(16)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(header: true, child: Text(title, style: spartan(context, 26, FontWeight.w700))),
          SizedBox(height: s(7)),
          Text(
            description,
            style: spartan(context, 16, FontWeight.w500, color: DesignColors.muted, height: 1.1),
          ),
          SizedBox(height: s(13)),
          Row(
            children: [
              Expanded(
                child: _HighlightTile(
                  label: fullStack ? 'Full-Stack\nMastery' : 'Skill\nMastery',
                  image: CourseAssets.topMastery,
                  imageWidth: 50,
                  colors: const [Color(0xFFBAD8FC), Color(0xFFD4E3FB)],
                ),
              ),
              SizedBox(width: s(17)),
              const Expanded(
                child: _HighlightTile(
                  label: 'Real-World\nProjects',
                  image: CourseAssets.topProjects,
                  colors: [Color(0xFFFDDECA), Color(0xFFFCEBE2)],
                ),
              ),
              SizedBox(width: s(17)),
              const Expanded(
                child: _HighlightTile(
                  label: 'Career\nReadiness',
                  image: CourseAssets.topCareer,
                  colors: [Color(0xFFE3CCFF), Color(0xFFEEDFFF)],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _HighlightTile extends StatelessWidget {
  const _HighlightTile({
    required this.label,
    required this.image,
    required this.colors,
    this.imageWidth = 47,
  });

  final String label;
  final String image;
  final double imageWidth;
  final List<Color> colors;

  @override
  Widget build(BuildContext context) {
    final s = context.scale;
    return Container(
      constraints: BoxConstraints(minHeight: s(95)),
      padding: EdgeInsets.only(top: s(14), bottom: s(2)),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(s(14)),
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: colors,
        ),
      ),
      child: Column(
        children: [
          Text(label, textAlign: TextAlign.center, style: spartan(context, 16, FontWeight.w600)),
          SizedBox(height: s(4)),
          Image.asset(image, width: s(imageWidth), height: s(42), excludeFromSemantics: true),
        ],
      ),
    );
  }
}
