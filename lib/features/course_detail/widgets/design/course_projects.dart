import 'package:flutter/material.dart';

import '../../../../core/theme/design_text.dart';
import '../../../../core/utils/responsive.dart';
import '../../../../core/widgets/equal_height.dart';
import 'course_assets.dart';
import 'section_parts.dart';

/// "Real World Projects": the coloured cards with a book on top, three to a row.
class CourseProjects extends StatelessWidget {
  const CourseProjects({super.key, required this.projects});

  final List<String> projects;

  /// Card, then wave and ring.
  static const _colors = [
    (Color(0xFFD4E3FB), Color(0xFFBAD8FC)),
    (Color(0xFFFFF5C6), Color(0xFFFFECA3)),
    (Color(0xFFE7F9F5), Color(0xFFCAF3E4)),
    (Color(0xFFEAD8FF), Color(0xFFDCBDFF)),
    (Color(0xFFF9FCC5), Color(0xFFE8EBB1)),
    (Color(0xFFFCEBE2), Color(0xFFFDDECA)),
  ];

  @override
  Widget build(BuildContext context) {
    final s = context.scale;
    return CourseSection(
      title: 'Real World Projects',
      gap: 20,
      child: LayoutBuilder(
        builder: (context, constraints) => _cards(context, (constraints.maxWidth - s(5) * 2) / 3),
      ),
    );
  }

  Widget _cards(BuildContext context, double cardWidth) {
    final s = context.scale;
    return Column(
      children: [
        for (var start = 0; start < projects.length; start += 3)
          Padding(
            padding: EdgeInsets.only(top: start == 0 ? 0 : s(16)),
            child: EqualHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (var i = start; i < start + 3; i++) ...[
                    if (i > start) SizedBox(width: s(5)),
                    Expanded(
                      child: i < projects.length
                          ? _ProjectCard(projects[i], _colors[i % _colors.length], cardWidth)
                          : const SizedBox(),
                    ),
                  ],
                ],
              ),
            ),
          ),
      ],
    );
  }
}

class _ProjectCard extends StatelessWidget {
  const _ProjectCard(this.name, this.colors, this.width);

  final String name;
  final (Color, Color) colors;
  final double width;

  /// The name's text style, made smaller if its longest word is wider than
  /// [room], so that no word is broken in two.
  TextStyle _style(BuildContext context, double room) {
    final style = spartan(context, 16, FontWeight.w600);
    final painter = TextPainter(
      text: TextSpan(text: name, style: style),
      textDirection: TextDirection.ltr,
      textScaler: MediaQuery.textScalerOf(context),
    )..layout();
    final word = painter.minIntrinsicWidth;
    painter.dispose();
    return word <= room ? style : style.copyWith(fontSize: style.fontSize! * room / word * 0.99);
  }

  @override
  Widget build(BuildContext context) {
    final s = context.scale;
    final (card, accent) = colors;
    return Stack(
      clipBehavior: Clip.none,
      alignment: Alignment.topCenter,
      children: [
        Container(
          width: double.infinity,
          constraints: BoxConstraints(minHeight: s(118)),
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(color: card, borderRadius: BorderRadius.circular(s(14))),
          child: Stack(
            children: [
              Positioned(
                right: 0,
                bottom: 0,
                child: DesignIcon(CourseAssets.wave, width: 112, height: 80.4, color: accent),
              ),
              Padding(
                padding: EdgeInsets.fromLTRB(s(8), s(44), s(8), s(10)),
                child: Center(
                  heightFactor: 1,
                  child: Text(
                    name,
                    textAlign: TextAlign.center,
                    style: _style(context, width - s(8) * 2),
                  ),
                ),
              ),
            ],
          ),
        ),
        Positioned(
          top: -s(11),
          child: Container(
            width: s(42),
            height: s(42),
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
              border: Border.all(color: accent),
            ),
            child: const DesignIcon(CourseAssets.book, width: 25, height: 21.4),
          ),
        ),
      ],
    );
  }
}
