part of 'home_screen.dart';

// The design's frame puts the status bar in its top 48 px, so every
// header position here is its design top less 48, plus the real safe area.

class _Header extends StatelessWidget {
  const _Header({required this.userName, this.onSearchTap, this.onExploreTap});

  final String userName;
  final VoidCallback? onSearchTap;
  final VoidCallback? onExploreTap;

  @override
  Widget build(BuildContext context) {
    final top = MediaQuery.paddingOf(context).top;
    final s = context.scale;
    // To where the category tiles start (design 363).
    final height = top + s(315);

    return SizedBox(
      height: height,
      child: Stack(
        clipBehavior: Clip.hardEdge,
        children: [
          // Background picture with the TV (design: 390 x 393 at top -24,
          // 90 %). Until it exists: the wash and a drawn TV.
          Positioned(
            left: 0,
            right: 0,
            top: -s(24),
            height: top + s(345),
            child: _Img(
              HomeImages.headerBg,
              fit: BoxFit.cover,
              alignment: Alignment.bottomCenter,
              opacity: 0.9,
              fallback: _HeaderFallback(top: top),
            ),
          ),
          // Grid lines across the top right.
          Positioned(
            right: 0,
            top: -s(2),
            width: s(345),
            height: s(91),
            child: _Img(HomeImages.headerGrid, fit: BoxFit.fill, opacity: 0.6),
          ),
          // The white curve the tiles sit on (design top 321).
          Positioned(
            left: (context.screenWidth - s(561)) / 2 + s(4.5),
            top: top + s(273),
            width: s(561),
            height: s(127),
            child: const DecoratedBox(
              decoration: ShapeDecoration(color: Colors.white, shape: OvalBorder()),
            ),
          ),
          Positioned.fill(
            child: Padding(
              padding: EdgeInsets.fromLTRB(s(16), top + s(4), s(16), 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _GreetingRow(userName: userName),
                  SizedBox(height: s(8)),
                  _SearchRow(onTap: onSearchTap),
                  SizedBox(height: s(16)),
                  _HeroText(onExploreTap: onExploreTap),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Stands in for [HomeImages.headerBg] until it's added.
class _HeaderFallback extends StatelessWidget {
  const _HeaderFallback({required this.top});

  final double top;

  @override
  Widget build(BuildContext context) {
    final s = context.scale;
    return Stack(
      children: [
        const Positioned.fill(
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.bottomLeft,
                end: Alignment.topRight,
                colors: [Color(0xFFD5F7FD), Color(0xFFDDF8F9), Color(0xFFE6FBF3)],
                stops: [0.2, 0.7, 0.94],
              ),
            ),
          ),
        ),
        Positioned(right: s(6), top: top + s(158), child: const _HeroIllustration()),
      ],
    );
  }
}

class _GreetingRow extends StatelessWidget {
  const _GreetingRow({
    required this.userName,
    this.color = _ink,
    this.shadow = const Color(0x6E7EDDA6),
  });

  final String userName;
  final Color color;

  /// Under the bell button.
  final Color shadow;

  @override
  Widget build(BuildContext context) {
    final s = context.scale;
    return SizedBox(
      height: s(48),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(s(39)),
            child: _Img(
              HomeImages.avatar,
              width: s(44),
              height: s(46),
              fit: BoxFit.cover,
              fallback: Container(
                width: s(44),
                height: s(46),
                decoration: const BoxDecoration(
                  gradient: LinearGradient(colors: [Color(0xFF6C8BFF), Color(0xFF3A57E8)]),
                ),
                child: Icon(Icons.face_rounded, color: Colors.white, size: s(28)),
              ),
            ),
          ),
          SizedBox(width: s(13)),
          Expanded(
            child: Text(
              'Hey $userName!',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: _spartan(context, 20, FontWeight.w700, color: color, lineHeight: 18),
            ),
          ),
          Align(
            alignment: Alignment.topCenter,
            widthFactor: 1,
            child: _RoundButton(
              onTap: () {},
              shadow: shadow,
              child: const _Glyph(HomeImages.iconBell, color: _ink),
            ),
          ),
        ],
      ),
    );
  }
}

class _SearchRow extends StatelessWidget {
  const _SearchRow({this.onTap, this.flat = false, this.style = const _SearchStyle()});

  final VoidCallback? onTap;
  final _SearchStyle style;

  /// Without shadows, for the pinned bar: it is redrawn on every frame of a
  /// scroll, and blurred shadows are the costly part of it.
  final bool flat;

  @override
  Widget build(BuildContext context) {
    final s = context.scale;
    return Row(
      children: [
        Expanded(
          child: GestureDetector(
            onTap: onTap,
            child: Container(
              height: s(43),
              padding: EdgeInsets.symmetric(horizontal: s(12)),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(s(46)),
                boxShadow: flat
                    ? null
                    : [
                        BoxShadow(
                          color: style.barShadow,
                          offset: const Offset(0, 4),
                          blurRadius: 4,
                        ),
                      ],
              ),
              child: Row(
                children: [
                  _Glyph(HomeImages.iconSearch, gradient: style.colors),
                  SizedBox(width: s(2)),
                  Expanded(
                    child: Text(
                      'Search for courses, programs...',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: _spartan(
                        context,
                        18,
                        FontWeight.w500,
                        color: const Color(0xFFCCCCCC),
                        lineHeight: 17,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        SizedBox(width: s(12)),
        _RoundButton(
          onTap: onTap,
          flat: flat,
          shadow: style.buttonShadow,
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: style.colors,
          ),
          child: const _Glyph(HomeImages.iconFilter),
        ),
      ],
    );
  }
}

/// A 40 px round button with the design's soft shadow.
class _RoundButton extends StatelessWidget {
  const _RoundButton({
    required this.child,
    required this.shadow,
    this.onTap,
    this.gradient,
    this.flat = false,
  });

  final Widget child;
  final VoidCallback? onTap;
  final Gradient? gradient;
  final Color shadow;
  final bool flat;

  @override
  Widget build(BuildContext context) {
    final side = context.scale(40);
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: side,
        height: side,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: gradient == null ? Colors.white : null,
          gradient: gradient,
          boxShadow: flat
              ? null
              : [BoxShadow(color: shadow, offset: const Offset(1, 1), blurRadius: 4)],
        ),
        child: child,
      ),
    );
  }
}

class _HeroText extends StatelessWidget {
  const _HeroText({this.onExploreTap});

  final VoidCallback? onExploreTap;

  @override
  Widget build(BuildContext context) {
    final s = context.scale;
    final heading = _spartan(
      context,
      24,
      FontWeight.w800,
      fontStyle: FontStyle.italic,
      lineHeight: 31,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('BUILD YOUR', style: heading),
        // "CREATIVE EDGE" over the lime highlight (34 px tall, 8 px in),
        // which hugs the text: no width or alignment on the Container,
        // either would stretch it across the row.
        Transform.translate(
          offset: Offset(-s(8), 0),
          child: Container(
            // Taller when the phone's text size is turned up.
            constraints: BoxConstraints(minHeight: s(34)),
            padding: EdgeInsets.symmetric(horizontal: s(8)),
            decoration: BoxDecoration(color: _lime, borderRadius: BorderRadius.circular(s(7))),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [Text('CREATIVE EDGE', maxLines: 1, softWrap: false, style: heading)],
            ),
          ),
        ),
        SizedBox(height: s(8)),
        Text(
          "Let's level up your coding game.",
          style: _spartan(context, 12, FontWeight.w700, color: _inkSoft),
        ),
        SizedBox(height: s(14)),
        GestureDetector(
          onTap: onExploreTap,
          child: Container(
            width: s(115),
            height: s(36),
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(s(33)),
              boxShadow: const [
                BoxShadow(color: Color(0xFF68D8E2), offset: Offset(1, 1), blurRadius: 4),
              ],
            ),
            child: Text('EXPLORE', style: _spartan(context, 16, FontWeight.w700)),
          ),
        ),
      ],
    );
  }
}

/// A drawn lime TV — only until [HomeImages.headerBg] is added.
class _HeroIllustration extends StatelessWidget {
  const _HeroIllustration();

  @override
  Widget build(BuildContext context) {
    final s = context.scale;
    return Transform.rotate(
      angle: -6 * math.pi / 180,
      child: Container(
        width: s(138),
        height: s(112),
        padding: EdgeInsets.all(s(10)),
        decoration: BoxDecoration(
          gradient: const LinearGradient(colors: [Color(0xFFF1FF8E), Color(0xFFC6E83A)]),
          borderRadius: BorderRadius.circular(s(24)),
          boxShadow: const [
            BoxShadow(color: Color(0x33000000), offset: Offset(0, 6), blurRadius: 10),
          ],
        ),
        child: Container(
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: const Color(0xFF1C5A4A),
            borderRadius: BorderRadius.circular(s(16)),
          ),
          child: Text('</>', style: _spartan(context, 22, FontWeight.w800, color: _lime)),
        ),
      ),
    );
  }
}

// -- category tiles -----------------------------------------------------------

/// The four categories, each opening its page, and the sale.
class _CategoryTiles extends StatelessWidget {
  const _CategoryTiles({required this.onSelect});

  final ValueChanged<HomeCategory> onSelect;

  @override
  Widget build(BuildContext context) {
    final s = context.scale;
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: s(16)),
      child: Column(
        children: [
          SizedBox(
            height: s(118),
            child: Row(
              children: [
                Expanded(
                  child: _Reveal(
                    order: 0,
                    child: _Tile(
                      title: 'Code &\nDevelopment',
                      background: HomeImages.tileCodeBg,
                      picture: HomeImages.tileCode,
                      pictureSize: const Size(56, 62),
                      colors: const [Color(0xFFD5E1FC), Color(0xFFB9D7FD)],
                      onTap: () => onSelect(HomeCategory.code),
                    ),
                  ),
                ),
                SizedBox(width: s(6)),
                Expanded(
                  child: _Reveal(
                    order: 1,
                    child: _Tile(
                      title: 'Data &\nAI',
                      background: HomeImages.tileDataBg,
                      picture: HomeImages.tileData,
                      pictureSize: const Size(71, 65),
                      colors: const [Color(0xFFFFF5CD), Color(0xFFFFEBA0)],
                      onTap: () => onSelect(HomeCategory.data),
                    ),
                  ),
                ),
                SizedBox(width: s(6)),
                Expanded(
                  child: _Reveal(
                    order: 2,
                    child: _Tile(
                      title: 'Digital\nMarketing',
                      background: HomeImages.tileMarketingBg,
                      picture: HomeImages.tileMarketing,
                      pictureSize: const Size(57, 60),
                      colors: const [Color(0xFFE6F9F4), Color(0xFFCAF3E3)],
                      onTap: () => onSelect(HomeCategory.marketing),
                    ),
                  ),
                ),
              ],
            ),
          ),
          SizedBox(height: s(6)),
          SizedBox(
            height: s(86),
            child: Row(
              children: [
                Expanded(
                  child: _Reveal(
                    order: 1,
                    child: _Tile(
                      title: 'Design &\nCreative',
                      background: HomeImages.tileDesignBg,
                      picture: HomeImages.tileDesign,
                      pictureSize: const Size(84, 50),
                      colors: const [Color(0xFFFCEBE3), Color(0xFFFEDDCA)],
                      wide: true,
                      onTap: () => onSelect(HomeCategory.design),
                    ),
                  ),
                ),
                SizedBox(width: s(6)),
                const Expanded(child: _Reveal(order: 2, child: _SaleTile())),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// A category tile: its background picture (a soft gradient until then),
/// the title top-left and its picture bottom-right.
class _Tile extends StatelessWidget {
  const _Tile({
    required this.title,
    required this.background,
    required this.picture,
    required this.pictureSize,
    required this.colors,
    required this.onTap,
    this.wide = false,
  });

  final String title;
  final String background;
  final String picture;
  final Size pictureSize;
  final List<Color> colors;
  final VoidCallback onTap;

  /// The low, wide tile, whose picture stands on the bottom edge.
  final bool wide;

  @override
  Widget build(BuildContext context) {
    final s = context.scale;
    return Semantics(
      button: true,
      child: _Pressable(
        onTap: onTap,
        child: _TileFrame(
          background: background,
          colors: colors,
          child: Stack(
            children: [
              Positioned(
                left: s(12),
                top: s(14),
                right: s(8),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.topLeft,
                  child: Text(title, style: _spartan(context, 16, FontWeight.w600, lineHeight: 15)),
                ),
              ),
              Positioned(
                right: s(wide ? 12 : 16),
                bottom: s(wide ? 0 : 6),
                child: _Img(
                  picture,
                  width: s(pictureSize.width),
                  height: s(pictureSize.height),
                  opacity: 0.9,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SaleTile extends StatelessWidget {
  const _SaleTile();

  @override
  Widget build(BuildContext context) {
    final s = context.scale;
    return _TileFrame(
      background: HomeImages.tileSaleBg,
      colors: const [Color(0xFFE6F9EF), Color(0xFFCDF1DE)],
      child: Stack(
        children: [
          Positioned(
            left: s(14),
            top: s(11),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Up to', style: _spartan(context, 16, FontWeight.w600, lineHeight: 15)),
                Text.rich(
                  TextSpan(
                    children: [
                      TextSpan(
                        text: '40% ',
                        style: _spartan(
                          context,
                          28,
                          FontWeight.w700,
                          fontStyle: FontStyle.italic,
                          color: const Color(0xFF16A06A),
                          lineHeight: 26,
                        ),
                      ),
                      TextSpan(text: 'OFF', style: _spartan(context, 16, FontWeight.w600)),
                    ],
                  ),
                ),
                SizedBox(height: s(4)),
                Container(
                  width: s(87),
                  height: s(22),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [Color(0xFF4CD79A), Color(0xFF0D643E)],
                    ),
                    borderRadius: BorderRadius.circular(200),
                  ),
                  child: Text(
                    'Super Sale',
                    style: _spartan(context, 12, FontWeight.w600, color: Colors.white),
                  ),
                ),
              ],
            ),
          ),
          Positioned(
            right: s(13),
            top: s(17),
            child: _Img(HomeImages.tileSale, width: s(53), height: s(61), opacity: 0.9),
          ),
        ],
      ),
    );
  }
}

class _TileFrame extends StatelessWidget {
  const _TileFrame({required this.background, required this.colors, required this.child});

  final String background;
  final List<Color> colors;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(context.scale(14));
    return ClipRRect(
      borderRadius: radius,
      child: Stack(
        fit: StackFit.expand,
        children: [
          _Img(
            background,
            fit: BoxFit.fill,
            fallback: DecoratedBox(
              decoration: BoxDecoration(
                borderRadius: radius,
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: colors,
                ),
                border: Border.all(color: Colors.white, width: 2),
              ),
            ),
          ),
          child,
        ],
      ),
    );
  }
}
