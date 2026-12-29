part of 'home_screen.dart';

/// A course section: heading, banner, four picture tiles, four cards and
/// View All.
class _CourseSection extends StatelessWidget {
  const _CourseSection({
    required this.label,
    required this.labelColor,
    required this.bannerImage,
    required this.gradient,
    required this.stops,
    required this.courses,
    this.labelSize = 20,
    this.onViewAll,
  }) : badge = _inkSoft,
       bannerFit = _BannerFit.person;

  _CourseSection.styled(_SectionStyle style, {required this.courses, this.onViewAll})
    : label = style.label,
      labelColor = style.labelColor,
      labelSize = 22,
      bannerImage = style.banner,
      bannerFit = style.cutout ? _BannerFit.cutout : _BannerFit.side,
      gradient = style.gradient,
      stops = _SectionStyle.stops,
      badge = style.badge;

  /// Courses a section shows: one banner, four tiles, four cards.
  static const count = 9;

  final String label;
  final Color labelColor;
  final double labelSize;
  final String bannerImage;
  final List<Color> gradient;
  final List<double> stops;
  final _BannerFit bannerFit;

  /// The tech badges' fill.
  final Color badge;

  /// [count] courses, in the order above.
  final List<_HomeCourse> courses;
  final VoidCallback? onViewAll;

  @override
  Widget build(BuildContext context) {
    final s = context.scale;
    const pad = _HorizontalList.vPad;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: EdgeInsets.only(left: s(16)),
          child: _Reveal(
            child: _SectionLabel(label, color: labelColor, size: labelSize),
          ),
        ),
        SizedBox(height: s(14)),
        Padding(
          padding: EdgeInsets.symmetric(horizontal: s(16)),
          child: _Reveal(
            child: _FeatureBanner(
              course: courses[0],
              colors: gradient,
              stops: stops,
              image: bannerImage,
              fit: bannerFit,
              badge: badge,
            ),
          ),
        ),
        SizedBox(height: s(28 - pad)),
        _HorizontalList(
          children: [
            for (var i = 1; i <= 4; i++) _PictureTile(course: courses[i], justDropped: i == 2),
          ],
        ),
        SizedBox(height: s(28 - pad * 2)),
        _HorizontalList(
          children: [
            for (var i = 5; i <= 8; i++)
              // "Piping Hot" on the first and last card, as in the design.
              _CourseCard(course: courses[i], hot: i == 5 || i == 8),
          ],
        ),
        SizedBox(height: s(28 - pad)),
        _Reveal(child: _ViewAllButton(onTap: onViewAll)),
      ],
    );
  }
}

/// What a banner's picture is, which decides where it goes.
enum _BannerFit {
  /// A person cut-out filling a 185 x 216 box (the home page's).
  person,

  /// The same, 187 wide on the design's own gradient angle.
  cutout,

  /// The banner's whole right side (198 x 218), background included.
  side,
}

/// The big gradient card at the top of a section, with the person on the
/// right rising out of its top edge.
class _FeatureBanner extends StatelessWidget {
  const _FeatureBanner({
    required this.course,
    required this.colors,
    required this.stops,
    required this.image,
    required this.fit,
    required this.badge,
  });

  final _HomeCourse course;
  final List<Color> colors;
  final List<double> stops;
  final String image;
  final _BannerFit fit;
  final Color badge;

  @override
  Widget build(BuildContext context) {
    final s = context.scale;
    final radius = s(16);
    final home = fit == _BannerFit.person;
    final side = fit == _BannerFit.side;
    return _Pressable(
      onTap: () => course.open(context),
      child: SizedBox(
        width: double.infinity,
        height: s(198),
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(radius),
                  // CSS 252.81deg: from the top-right corner toward the
                  // bottom-left.
                  gradient: LinearGradient(
                    begin: home ? const Alignment(1, -0.35) : const Alignment(1.068, -0.598),
                    end: home ? const Alignment(-1, 0.35) : const Alignment(-1.068, 0.598),
                    colors: colors,
                    stops: stops,
                  ),
                ),
              ),
            ),
            // Design: 185 x 216 at left 173, top -18 — on the card's bottom
            // edge, 18 px above its top; only the bottom-right corner rounded.
            Positioned(
              top: -s(side ? 20 : 18),
              right: 0,
              bottom: 0,
              width: s(switch (fit) {
                _BannerFit.person => 185,
                _BannerFit.cutout => 187,
                _BannerFit.side => 198,
              }),
              child: ClipRRect(
                borderRadius: BorderRadius.only(bottomRight: Radius.circular(radius)),
                child: _Img(image, fit: BoxFit.cover, alignment: Alignment.bottomCenter),
              ),
            ),
            // The card's height is fixed, so its text doesn't grow with the
            // phone's text size: it would be cut off.
            MediaQuery.withClampedTextScaling(
              maxScaleFactor: 1,
              child: Padding(
                padding: EdgeInsets.fromLTRB(s(20), s(14), s(20), s(14)),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Featured Course',
                      style: _spartan(
                        context,
                        14,
                        FontWeight.w500,
                        color: _placeholder,
                        lineHeight: 13,
                      ),
                    ),
                    SizedBox(height: s(8)),
                    SizedBox(
                      width: s(160),
                      height: s(46),
                      child: Text(
                        course.title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: _spartan(
                          context,
                          26,
                          FontWeight.w700,
                          color: Colors.white,
                          lineHeight: 23,
                        ),
                      ),
                    ),
                    SizedBox(height: s(3)),
                    SizedBox(
                      width: s(160),
                      height: s(26),
                      child: Text(
                        course.description,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: _spartan(
                          context,
                          14,
                          FontWeight.w500,
                          color: _placeholder,
                          lineHeight: 13,
                        ),
                      ),
                    ),
                    const Spacer(),
                    _TechBadges(color: badge),
                    SizedBox(height: s(8)),
                    Container(
                      width: s(87),
                      height: s(30),
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(262),
                      ),
                      child: Text('Details', style: _spartan(context, 18, FontWeight.w600)),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// HTML · CSS · JS · Tailwind: 28 px boxes, 4 px apart, each holding its
/// logo (a drawn stand-in until the logo file exists).
class _TechBadges extends StatelessWidget {
  const _TechBadges({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) {
    final s = context.scale;
    TextStyle mark(Color color) =>
        _spartan(context, 10, FontWeight.w800, color: color, lineHeight: 10);

    Widget drawn(Color bg, Widget child) => Container(
      width: s(16),
      height: s(17.5),
      alignment: Alignment.center,
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(s(3))),
      child: child,
    );

    Widget badge(String image, Widget fallback) => Container(
      width: s(28),
      height: s(28),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(s(6)),
        border: Border.all(color: const Color(0x99CCCCCC), width: 0.5),
      ),
      child: _Img(image, width: s(18), height: s(18), fallback: fallback),
    );

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        badge(
          HomeImages.techHtml,
          drawn(const Color(0xFFE44D26), Text('5', style: mark(Colors.white))),
        ),
        SizedBox(width: s(4)),
        badge(
          HomeImages.techCss,
          drawn(const Color(0xFF1572B6), Text('3', style: mark(Colors.white))),
        ),
        SizedBox(width: s(4)),
        badge(
          HomeImages.techJs,
          drawn(const Color(0xFFF7DF1E), Text('JS', style: mark(Colors.black))),
        ),
        SizedBox(width: s(4)),
        badge(
          HomeImages.techTailwind,
          Icon(Icons.waves_rounded, color: const Color(0xFF38BDF8), size: s(17)),
        ),
      ],
    );
  }
}

/// A 206 x 256 course card: picture, title, duration and level, then the
/// rating and prices.
class _CourseCard extends StatelessWidget {
  const _CourseCard({required this.course, this.hot = false});

  final _HomeCourse course;

  /// Shows the "Piping Hot" tag.
  final bool hot;

  @override
  Widget build(BuildContext context) {
    final s = context.scale;
    final small = _spartan(context, 12, FontWeight.w500, lineHeight: 11);

    return _Pressable(
      onTap: () => course.open(context),
      child: SizedBox(
        width: s(206),
        height: s(256),
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(s(16)),
                boxShadow: const [
                  BoxShadow(color: Color(0x1A000000), offset: Offset(1, 1), blurRadius: 4),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Rounded at the top with the card, square where the text starts.
                  _CoursePicture(
                    url: course.image,
                    height: s(130),
                    radius: BorderRadius.vertical(top: Radius.circular(s(16))),
                  ),
                  Expanded(
                    child: Padding(
                      padding: EdgeInsets.fromLTRB(s(12), s(12), s(12), s(14)),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          SizedBox(
                            height: s(36),
                            child: Text(
                              course.title.replaceFirst(' ', '\n'),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: _spartan(context, 20, FontWeight.w700, lineHeight: 18),
                            ),
                          ),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Flexible(
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(Icons.calendar_today_outlined, size: s(15), color: _ink),
                                    SizedBox(width: s(3)),
                                    Flexible(
                                      child: Text(
                                        course.duration,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: small,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              SizedBox(width: s(8)),
                              Flexible(
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      Icons.signal_cellular_alt_rounded,
                                      size: s(14),
                                      color: const Color(0xFF0A5B38),
                                    ),
                                    SizedBox(width: s(2)),
                                    Flexible(
                                      child: Text(
                                        course.level,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: small,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          const Divider(height: 1, thickness: 1, color: _divider),
                          Row(
                            children: [
                              Icon(Icons.star_rounded, size: s(20), color: const Color(0xFFFFAE0F)),
                              SizedBox(width: s(2)),
                              Text(
                                course.rating.toStringAsFixed(1),
                                style: _spartan(context, 18, FontWeight.w600, lineHeight: 17),
                              ),
                              SizedBox(width: s(8)),
                              // Prices on the right; a long price shrinks
                              // rather than overflowing the card.
                              Expanded(
                                child: Align(
                                  alignment: Alignment.centerRight,
                                  child: FittedBox(
                                    fit: BoxFit.scaleDown,
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        if (course.mrp != null) ...[
                                          Text(
                                            _rupees(course.mrp!),
                                            style: _spartan(
                                              context,
                                              14,
                                              FontWeight.w500,
                                              color: _muted,
                                              lineHeight: 13,
                                              decoration: TextDecoration.lineThrough,
                                            ),
                                          ),
                                          SizedBox(width: s(6)),
                                        ],
                                        if (course.price != null)
                                          Text(
                                            _rupees(course.price!),
                                            style: _spartan(
                                              context,
                                              18,
                                              FontWeight.w600,
                                              lineHeight: 17,
                                            ),
                                          ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Positioned(
              left: s(174),
              top: s(12),
              child: Icon(Icons.bookmark_border_rounded, size: s(22), color: _ink),
            ),
            if (hot) const Positioned(left: -2, top: -4, child: _PipingHotTag()),
          ],
        ),
      ),
    );
  }
}

/// A 206 x 128 picture with the title and prices over its dark bottom, a
/// bookmark and the round arrow sitting in a notch at its corner.
class _PictureTile extends StatelessWidget {
  const _PictureTile({required this.course, this.justDropped = false});

  final _HomeCourse course;
  final bool justDropped;

  @override
  Widget build(BuildContext context) {
    final s = context.scale;
    return _Pressable(
      onTap: () => course.open(context),
      child: SizedBox(
        width: s(206),
        height: s(128),
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Positioned.fill(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(s(16)),
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    _CoursePicture(url: course.image, height: s(128), radius: BorderRadius.zero),
                    const DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            Color(0x00847C76),
                            Color(0xB35E5653),
                            Color(0xCC393131),
                            Color(0xD9322A2B),
                            Color(0xE6292122),
                            Color(0xF220181A),
                          ],
                          stops: [0.4766, 0.6377, 0.7769, 0.8403, 0.9198, 0.9844],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Positioned(
              left: s(175),
              top: s(12),
              child: Icon(Icons.bookmark_border_rounded, size: s(20), color: Colors.white),
            ),
            Positioned(
              left: s(12),
              right: s(40),
              top: s(76),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    course.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: _spartan(
                      context,
                      18,
                      FontWeight.w700,
                      color: Colors.white,
                      lineHeight: 17,
                    ),
                  ),
                  SizedBox(height: s(6)),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (course.price != null)
                          Text(
                            _rupees(course.price!),
                            style: _spartan(
                              context,
                              18,
                              FontWeight.w600,
                              color: Colors.white,
                              lineHeight: 17,
                            ),
                          ),
                        if (course.mrp != null) ...[
                          SizedBox(width: s(6)),
                          Text(
                            _rupees(course.mrp!),
                            style: _spartan(
                              context,
                              14,
                              FontWeight.w500,
                              color: const Color(0xFFCCCCCC),
                              lineHeight: 13,
                              decoration: TextDecoration.lineThrough,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            ),
            // The arrow in its notch: a white ring cuts the corner, the
            // dark circle sits inside it (design: 28 px at left 180, top 100).
            Positioned(
              left: s(174),
              top: s(94),
              child: Container(
                width: s(40),
                height: s(40),
                alignment: Alignment.center,
                decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
                child: Container(
                  width: s(28),
                  height: s(28),
                  decoration: const BoxDecoration(color: _ink, shape: BoxShape.circle),
                  child: Icon(Icons.north_east_rounded, size: s(16), color: Colors.white),
                ),
              ),
            ),
            if (justDropped) const Positioned(left: -2, top: -4, child: _JustDroppedTag()),
          ],
        ),
      ),
    );
  }
}

/// A course picture, or a plain grey block when there is none.
class _CoursePicture extends StatelessWidget {
  const _CoursePicture({required this.url, required this.height, required this.radius});

  final String url;
  final double height;
  final BorderRadius radius;

  @override
  Widget build(BuildContext context) {
    if (url.isEmpty) {
      return Container(
        height: height,
        width: double.infinity,
        decoration: BoxDecoration(color: _placeholder, borderRadius: radius),
      );
    }
    return AppImage(
      url,
      cacheWidth: (context.scale(206) * MediaQuery.devicePixelRatioOf(context)).ceil(),
      height: height,
      width: double.infinity,
      borderRadius: radius,
    );
  }
}

/// 🔥 Piping Hot: 28 px high, orange to pale yellow.
class _PipingHotTag extends StatelessWidget {
  const _PipingHotTag();

  @override
  Widget build(BuildContext context) {
    final s = context.scale;
    return _Tag(
      gradient: const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Color(0xFFFFB04F), Color(0xFFFEF7B4)],
      ),
      icon: Text('🔥', style: TextStyle(fontSize: s(22), height: 1)),
      label: 'Piping Hot',
    );
  }
}

/// ⚡ Just Dropped: 28 px high, violet to lilac.
class _JustDroppedTag extends StatelessWidget {
  const _JustDroppedTag();

  @override
  Widget build(BuildContext context) {
    final s = context.scale;
    return _Tag(
      gradient: const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Color(0xFF9F4EFF), Color(0xFFEDDFFD)],
        stops: [-0.71, 1],
      ),
      icon: Transform.rotate(
        angle: -5 * math.pi / 180,
        child: Icon(Icons.bolt_rounded, size: s(30), color: const Color(0xFF9846FA)),
      ),
      label: 'Just Dropped',
    );
  }
}

class _Tag extends StatelessWidget {
  const _Tag({required this.gradient, required this.icon, required this.label});

  final Gradient gradient;
  final Widget icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    final s = context.scale;
    return Container(
      height: s(28),
      padding: EdgeInsets.only(left: s(4), right: s(14)),
      decoration: BoxDecoration(gradient: gradient, borderRadius: BorderRadius.circular(200)),
      // As wide as its content, so the icon always keeps its gap to the text.
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Transform.translate(offset: Offset(0, -s(1)), child: icon),
          SizedBox(width: s(6)),
          Text(label, maxLines: 1, style: _spartan(context, 16, FontWeight.w600, lineHeight: 16)),
        ],
      ),
    );
  }
}
