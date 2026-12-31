import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../../core/theme/design_text.dart';
import '../../../../core/utils/responsive.dart';

/// A page section: its heading, then [child], both inside the page margins.
class CourseSection extends StatelessWidget {
  const CourseSection({super.key, required this.title, required this.child, this.gap = 14});

  final String title;
  final Widget child;
  final double gap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: context.scale(16)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(header: true, child: Text(title, style: spartan(context, 24, FontWeight.w700))),
          SizedBox(height: context.scale(gap)),
          child,
        ],
      ),
    );
  }
}

/// The dashed line between groups of sections.
class DashedDivider extends StatelessWidget {
  const DashedDivider({super.key});

  @override
  Widget build(BuildContext context) => CustomPaint(
    size: Size(double.infinity, context.scale(3)),
    painter: _DashPainter(context.scale(1)),
  );
}

class _DashPainter extends CustomPainter {
  const _DashPainter(this.unit);

  final double unit;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = DesignColors.line;
    final dash = 16.8 * unit, step = 27.64 * unit;
    for (var x = -7 * unit; x < size.width; x += step) {
      canvas.drawRect(Rect.fromLTWH(x, 0, dash, size.height), paint);
    }
  }

  @override
  bool shouldRepaint(_DashPainter old) => old.unit != unit;
}

/// An SVG icon sized in design px; [color] repaints a one-colour icon.
///
/// The colour is put in as the file is read. A colour filter would instead cost
/// an extra pass on the GPU in every frame of a scroll.
class DesignIcon extends StatelessWidget {
  const DesignIcon(this.asset, {super.key, required this.width, this.height, this.color});

  final String asset;
  final double width;
  final double? height;
  final Color? color;

  @override
  Widget build(BuildContext context) => SvgPicture.asset(
    asset,
    width: context.scale(width),
    height: context.scale(height ?? width),
    colorMapper: color == null ? null : _OneColor(color!),
    excludeFromSemantics: true,
  );
}

/// Gives every shape of an SVG the same colour, keeping how see-through it is.
class _OneColor extends ColorMapper {
  const _OneColor(this.color);

  final Color color;

  @override
  Color substitute(String? id, String elementName, String attributeName, Color original) =>
      color.withValues(alpha: color.a * original.a);

  // The parsed icon is cached under this.
  @override
  bool operator ==(Object other) => other is _OneColor && other.color == color;

  @override
  int get hashCode => color.hashCode;
}
