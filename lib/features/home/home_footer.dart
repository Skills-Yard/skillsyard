part of 'home_screen.dart';

// -- career cards (design frames 264 / 265: 179 x 154 each) ----------------------

/// Two career cards side by side, split by a slanted gap.
class _CareerCards extends StatelessWidget {
  const _CareerCards({this.onExplore});

  final VoidCallback? onExplore;

  @override
  Widget build(BuildContext context) {
    final s = context.scale;
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: s(16)),
      child: SizedBox(
        height: s(154),
        child: LayoutBuilder(
          builder: (context, box) {
            final w = box.maxWidth;
            final half = w / 2;
            final slant = s(8); // half of the gap's lean, top to bottom
            final gap = s(5); // half of the gap's width
            final leftW = half + slant - gap;
            final rightLeft = half - slant + gap;
            return Stack(
              children: [
                Positioned(
                  left: 0,
                  top: 0,
                  bottom: 0,
                  width: leftW,
                  child: _Reveal(
                    child: _CareerCard(
                      // Right edge leans in toward the bottom.
                      clipper: _SlantClipper(topRight: leftW, bottomRight: leftW - 2 * slant),
                      colors: const [Color(0xFFBB9BF9), Color(0xFFDDCFF9)],
                      picture: HomeImages.careerDesign,
                      pictureFallback: Icons.draw_rounded,
                      onExplore: onExplore,
                    ),
                  ),
                ),
                Positioned(
                  left: rightLeft,
                  top: 0,
                  bottom: 0,
                  right: 0,
                  child: _Reveal(
                    order: 1,
                    child: _CareerCard(
                      // Left edge leans in toward the top.
                      clipper: _SlantClipper(topLeft: 2 * slant, bottomLeft: 0),
                      colors: const [Color(0xFF22CBEA), Color(0xFF90F0F6)],
                      picture: HomeImages.careerGame,
                      pictureFallback: Icons.sports_esports_rounded,
                      contentLeft: 2 * slant + s(6),
                      onExplore: onExplore,
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _CareerCard extends StatelessWidget {
  const _CareerCard({
    required this.clipper,
    required this.colors,
    required this.picture,
    required this.pictureFallback,
    this.contentLeft,
    this.onExplore,
  });

  final CustomClipper<Path> clipper;

  /// Top to bottom.
  final List<Color> colors;
  final String picture;
  final IconData pictureFallback;

  /// Where the text starts, past a slanted left edge.
  final double? contentLeft;
  final VoidCallback? onExplore;

  @override
  Widget build(BuildContext context) {
    final s = context.scale;
    final left = contentLeft ?? s(14);
    return _Pressable(
      onTap: onExplore,
      child: ClipPath(
        clipper: clipper,
        child: Stack(
          fit: StackFit.expand,
          children: [
            DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: colors,
                ),
              ),
            ),
            // The soft wave texture (the file itself is already blurred).
            _Img(HomeImages.careerTexture, fit: BoxFit.cover, opacity: 0.45),
            Positioned(
              right: s(4),
              top: s(19),
              child: _Img(
                picture,
                width: s(100),
                height: s(94),
                fallback: SizedBox(
                  width: s(100),
                  height: s(94),
                  child: Icon(pictureFallback, size: s(56), color: Colors.white70),
                ),
              ),
            ),
            Positioned(
              left: left,
              top: s(14),
              width: s(70),
              child: Text(
                'Career\nTitle',
                style: _spartan(context, 20, FontWeight.w600, lineHeight: 20),
              ),
            ),
            Positioned(
              left: left,
              top: s(58),
              width: s(84),
              child: Text(
                'Career short description.',
                style: _spartan(context, 12, FontWeight.w500, lineHeight: 12),
              ),
            ),
            Positioned(
              left: left,
              top: s(110),
              child: Container(
                width: s(87),
                height: s(30),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(262),
                ),
                child: Text('Explore', style: _spartan(context, 18, FontWeight.w600)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// A rounded quadrilateral: the box with its left or right edge slanted.
/// Each value is where that corner sits across the box; omitted corners
/// keep the box's own edges.
class _SlantClipper extends CustomClipper<Path> {
  const _SlantClipper({this.topLeft, this.bottomLeft, this.topRight, this.bottomRight});

  final double? topLeft;
  final double? bottomLeft;
  final double? topRight;
  final double? bottomRight;

  static const _radius = 12.0;

  @override
  Path getClip(Size size) {
    final points = [
      Offset(topLeft ?? 0, 0),
      Offset(topRight ?? size.width, 0),
      Offset(bottomRight ?? size.width, size.height),
      Offset(bottomLeft ?? 0, size.height),
    ];
    // Round each corner with a quadratic curve through the corner point.
    final path = Path();
    for (var i = 0; i < points.length; i++) {
      final prev = points[(i - 1 + points.length) % points.length];
      final p = points[i];
      final next = points[(i + 1) % points.length];
      final a = p + _toward(p, prev, _radius);
      final b = p + _toward(p, next, _radius);
      if (i == 0) {
        path.moveTo(a.dx, a.dy);
      } else {
        path.lineTo(a.dx, a.dy);
      }
      path.quadraticBezierTo(p.dx, p.dy, b.dx, b.dy);
    }
    return path..close();
  }

  static Offset _toward(Offset from, Offset to, double length) {
    final d = to - from;
    final distance = d.distance;
    return distance == 0 ? Offset.zero : d / distance * math.min(length, distance / 2);
  }

  @override
  bool shouldReclip(covariant _SlantClipper old) =>
      old.topLeft != topLeft ||
      old.bottomLeft != bottomLeft ||
      old.topRight != topRight ||
      old.bottomRight != bottomRight;
}

// -- footer (design frame 267: 390 x 387) ---------------------------------------------

/// "YOUR NEXT ERA / STARTS HERE.", the SkillsYard name and the campus
/// picture, on a pale grey band under a dashed line. The nav bar floats
/// over its bottom.
class _Footer extends StatelessWidget {
  const _Footer();

  @override
  Widget build(BuildContext context) {
    final s = context.scale;
    const grey = Color(0xFFA8A8A8);
    const mint = Color(0xFFB8E6D2);
    final big = _spartan(context, 38, FontWeight.w700, color: grey, lineHeight: 38);

    return Container(
      // Ends inside the picture, so it always reaches the page's bottom edge;
      // the nav bar floats over it.
      height: s(387),
      color: const Color(0xFFF9FBFC),
      child: Stack(
        clipBehavior: Clip.hardEdge,
        children: [
          const Positioned(left: 0, right: 0, top: 0, child: _DashedLine()),
          // The campus picture, to the right and running off the bottom.
          Positioned(
            left: s(51),
            top: s(163),
            width: s(389),
            height: s(265),
            child: _Reveal(
              child: _Img(
                HomeImages.footerCampus,
                fit: BoxFit.cover,
                alignment: Alignment.topLeft,
                opacity: 0.4,
              ),
            ),
          ),
          Positioned(
            left: s(16.5),
            top: s(57),
            right: s(16),
            child: Text.rich(
              TextSpan(
                style: big,
                children: [
                  const TextSpan(text: 'YOUR NEXT ERA\n'),
                  TextSpan(
                    text: 'STARTS HERE.',
                    style: big.copyWith(color: mint),
                  ),
                ],
              ),
            ),
          ),
          Positioned(
            left: s(16),
            top: s(143),
            child: Text.rich(
              TextSpan(
                style: _spartan(context, 30, FontWeight.w700, color: grey, lineHeight: 28),
                children: [
                  const TextSpan(text: 'Skills'),
                  TextSpan(
                    text: 'Yard',
                    style: _spartan(context, 30, FontWeight.w700, color: mint, lineHeight: 28),
                  ),
                  WidgetSpan(
                    alignment: PlaceholderAlignment.top,
                    child: Text('®', style: _spartan(context, 9, FontWeight.w600, color: grey)),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
