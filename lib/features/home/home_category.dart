part of 'home_screen.dart';

// The four category pages (design frames "code", "data", "marketing" and
// "design"). They share one layout; everything that differs between them is
// in their [_CategoryTheme].

// -- themes --------------------------------------------------------------------

/// The colours of the search row, which every header has.
class _SearchStyle {
  const _SearchStyle({
    this.colors = const [Color(0xFF084F32), Color(0xFF19B369)],
    this.barShadow = const Color(0x528AD5DE),
    this.buttonShadow = const Color(0x6E7EDDA6),
  });

  /// Of the search icon and the filter button, top to bottom.
  final List<Color> colors;
  final Color barShadow;
  final Color buttonShadow;
}

/// A course section's heading and banner.
class _SectionStyle {
  const _SectionStyle({
    required this.label,
    required this.labelColor,
    required this.banner,
    required this.gradient,
    required this.badge,
    this.cutout = false,
  });

  final String label;
  final Color labelColor;
  final String banner;

  /// The banner's colours at [stops].
  final List<Color> gradient;

  /// The tech badges' fill.
  final Color badge;

  /// [banner] is a bare cut-out of the person rather than the banner's
  /// whole right-hand side.
  final bool cutout;

  static const stops = [0.02, 0.06, 0.35, 0.45, 0.57, 0.68, 0.78, 0.89, 0.96];
}

class _CategoryTheme {
  const _CategoryTheme({
    required this.title,
    required this.background,
    required this.height,
    required this.search,
    required this.tint,
    required this.tabInk,
    required this.accent,
    required this.tabFill,
    required this.sections,
    this.radius = 0,
    this.dark = false,
    this.star,
  });

  /// The words drawn in [background], for screen readers.
  final String title;

  /// The header's picture, with its title lettering.
  final String background;

  /// The header's height in the design, status bar included.
  final double height;

  /// Of the header's bottom corners.
  final double radius;
  final _SearchStyle search;

  /// Shown for the moment before [background] has loaded.
  final Color tint;

  /// Unselected tabs.
  final Color tabInk;

  /// The selected tab's icon, label and top bar.
  final Color accent;

  /// Behind the selected tab, top to bottom.
  final List<Color> tabFill;

  /// White text on a dark header.
  final bool dark;

  /// A picture behind the avatar and name, leaving the screen with them.
  final String? star;

  /// Top to bottom: three of them.
  final List<_SectionStyle> sections;

  static _CategoryTheme? of(HomeCategory category) => switch (category) {
    HomeCategory.all => null,
    HomeCategory.code => _code,
    HomeCategory.data => _data,
    HomeCategory.marketing => _marketing,
    HomeCategory.design => _design,
  };

  static const _navy = Color(0xFF062346);
  static const _navyLight = Color(0xFF133354);
  static const _teal = Color(0xFF205A63);

  static const _violetGradient = [
    Color(0xFF7E35D2),
    Color(0xFF5F289F),
    Color(0xFF3A1860),
    Color(0xFF311552),
    Color(0xFF261041),
    Color(0xFF1E0C32),
    Color(0xFF150923),
    Color(0xFF0B0413),
    Color(0xFF020104),
  ];

  static const _code = _CategoryTheme(
    title: 'Coding Zone',
    background: HomeImages.headerCode,
    height: 573,
    tint: Color(0xFFD3DEF6),
    search: _SearchStyle(
      colors: [Color(0xFF5595FC), Color(0xFF356CD5)],
      barShadow: Color(0x665E9BEB),
      buttonShadow: Color(0x665E9BEB),
    ),
    tabInk: _muted,
    accent: Color(0xFF0045B3),
    tabFill: [Color(0xFFDFE3F1), Color(0xFF9DB6E4)],
    sections: [
      _SectionStyle(
        label: 'Unleash the Dev Mode',
        labelColor: Color(0xFFCCE2FC),
        banner: HomeImages.bannerCode1,
        badge: _navy,
        gradient: [
          Color(0xFF156CD6),
          Color(0xFF125EBA),
          Color(0xFF0A376D),
          Color(0xFF07254A),
          Color(0xFF041932),
          Color(0xFF030E1D),
          Color(0xFF010811),
          Color(0xFF000306),
          Color(0xFF000000),
        ],
      ),
      _SectionStyle(
        label: 'Time to Build',
        labelColor: Color(0xFFD9EAFE),
        banner: HomeImages.bannerFresh,
        cutout: true,
        badge: _navyLight,
        gradient: [
          Color(0xFF36A7F4),
          Color(0xFF2F8FD5),
          Color(0xFF1F578A),
          Color(0xFF174068),
          Color(0xFF102A47),
          Color(0xFF0A172C),
          Color(0xFF050916),
          Color(0xFF03050B),
          Color(0xFF000102),
        ],
      ),
      _SectionStyle(
        label: 'Beyond the Pixels',
        labelColor: Color(0xFFD2F3F8),
        banner: HomeImages.bannerCode3,
        badge: _teal,
        gradient: [
          Color(0xFF24BFDC),
          Color(0xFF23A2B9),
          Color(0xFF20606A),
          Color(0xFF1F484F),
          Color(0xFF1D2E2F),
          Color(0xFF1D1612),
          Color(0xFF160B07),
          Color(0xFF0C0603),
          Color(0xFF030101),
        ],
      ),
    ],
  );

  static const _data = _CategoryTheme(
    title: 'Data and AI Lab',
    background: HomeImages.headerData,
    star: HomeImages.headerDataStar,
    height: 579,
    tint: Color(0xFFE4D3FB),
    search: _SearchStyle(
      colors: [Color(0xFFA756F8), Color(0xFF6F3FA6)],
      barShadow: Color(0x668F62C9),
      buttonShadow: Color(0x668F62C9),
    ),
    tabInk: _muted,
    accent: Color(0xFF6413C4),
    tabFill: [Color(0xFFF0DDF3), Color(0xFFCBB1ED)],
    sections: [
      _SectionStyle(
        label: 'Power Up With AI',
        labelColor: Color(0xFFFFFBC4),
        banner: HomeImages.bannerData1,
        badge: _navy,
        gradient: [
          Color(0xFFE0B50C),
          Color(0xFFB28F0A),
          Color(0xFF735D06),
          Color(0xFF614E05),
          Color(0xFF453703),
          Color(0xFF251E02),
          Color(0xFF181301),
          Color(0xFF090800),
          Color(0xFF000000),
        ],
      ),
      _SectionStyle(
        label: 'Crack the Data Code',
        labelColor: Color(0xFFE9F0C6),
        banner: HomeImages.bannerData2,
        badge: _navyLight,
        gradient: [
          Color(0xFFB2C937),
          Color(0xFF7F9027),
          Color(0xFF414914),
          Color(0xFF30360E),
          Color(0xFF1F2309),
          Color(0xFF111305),
          Color(0xFF070802),
          Color(0xFF040401),
          Color(0xFF000100),
        ],
      ),
      _SectionStyle(
        label: 'AI is the New Cool',
        labelColor: Color(0xFFCEC7D7),
        banner: HomeImages.bannerFresh,
        cutout: true,
        badge: _teal,
        gradient: _violetGradient,
      ),
    ],
  );

  static const _marketing = _CategoryTheme(
    title: 'Master the Art of Influence',
    background: HomeImages.headerMarketing,
    height: 573,
    radius: 26,
    dark: true,
    tint: Color(0xFF1B1C1C),
    search: _SearchStyle(
      colors: [Color(0xFF24CF84), Color(0xFF106A43)],
      barShadow: Color(0x00000000),
      buttonShadow: Color(0x00000000),
    ),
    tabInk: Color(0xFFCCCCCC),
    accent: Color(0xFF57F4AF),
    tabFill: [Color(0xFF433F3B), Color(0xFF329A6E)],
    // The Figma file's current headings; its older exports still repeat the
    // Data & AI page's for the second and third.
    sections: [
      _SectionStyle(
        label: 'Own the Spotlight',
        labelColor: Color(0xFFC1FBE2),
        banner: HomeImages.bannerMarketing1,
        badge: _navy,
        gradient: [
          Color(0xFF4FDFA0),
          Color(0xFF3FB17F),
          Color(0xFF226246),
          Color(0xFF184431),
          Color(0xFF0F2A1E),
          Color(0xFF0A1D15),
          Color(0xFF06130D),
          Color(0xFF020705),
          Color(0xFF000000),
        ],
      ),
      _SectionStyle(
        label: 'Make It Go Viral',
        labelColor: Color(0xFFABC0B7),
        banner: HomeImages.bannerMarketing2,
        badge: _navyLight,
        gradient: [
          Color(0xFF009654),
          Color(0xFF007B45),
          Color(0xFF003D22),
          Color(0xFF002E1A),
          Color(0xFF001D10),
          Color(0xFF00130B),
          Color(0xFF000D07),
          Color(0xFF000704),
          Color(0xFF000100),
        ],
      ),
      _SectionStyle(
        label: 'The Growth Playbook',
        labelColor: Color(0xFFCEC7D7),
        banner: HomeImages.bannerFresh,
        cutout: true,
        badge: _teal,
        gradient: _violetGradient,
      ),
    ],
  );

  static const _design = _CategoryTheme(
    title: 'Designverse',
    background: HomeImages.headerDesign,
    height: 576,
    radius: 30,
    tint: Color(0xFFFDDEC5),
    search: _SearchStyle(
      colors: [Color(0xFFF9933B), Color(0xFFF87D4E)],
      barShadow: Color(0x40F4A07A),
      buttonShadow: Color(0x40F4A07A),
    ),
    tabInk: _muted,
    accent: Color(0xFFFD783A),
    tabFill: [Color(0xFFFDE8D6), Color(0xFFFBB574)],
    sections: [
      _SectionStyle(
        label: 'The Creative Crowd',
        labelColor: Color(0xFFFED1AE),
        banner: HomeImages.bannerDesign1,
        badge: Color(0xFF6A3A2A),
        gradient: [
          Color(0xFFF57F4B),
          Color(0xFFC4663F),
          Color(0xFF6A3A29),
          Color(0xFF492A23),
          Color(0xFF27191B),
          Color(0xFF1C1315),
          Color(0xFF150E0F),
          Color(0xFF0D0809),
          Color(0xFF050304),
        ],
      ),
      _SectionStyle(
        label: 'Fresh on the Canvas',
        labelColor: Color(0xFFFBD5C6),
        banner: HomeImages.bannerDesign2,
        badge: Color(0xFF945622),
        gradient: [
          Color(0xFFE88837),
          Color(0xFFCC7830),
          Color(0xFF985924),
          Color(0xFF7A471D),
          Color(0xFF5B3515),
          Color(0xFF3F250F),
          Color(0xFF2B190A),
          Color(0xFF180E05),
          Color(0xFF070401),
        ],
      ),
      _SectionStyle(
        label: 'Beyond the Pixels',
        labelColor: Color(0xFFFBD5C6),
        banner: HomeImages.bannerDesign3,
        badge: Color(0xFF7C412A),
        gradient: [
          Color(0xFFF1794C),
          Color(0xFFDB6E45),
          Color(0xFFA15133),
          Color(0xFF773C26),
          Color(0xFF532A1A),
          Color(0xFF351B11),
          Color(0xFF1A0D08),
          Color(0xFF0E0704),
          Color(0xFF030101),
        ],
      ),
    ],
  );
}

// -- header --------------------------------------------------------------------

/// A category page's header: greeting, search, the category tabs, the page's
/// title and its topics. Positions are the design's less its 48 px status
/// bar, as in [_Header].
class _CategoryHeader extends StatelessWidget {
  const _CategoryHeader({
    required this.category,
    required this.theme,
    required this.userName,
    required this.onSelect,
    this.onSearchTap,
    this.onExploreTap,
  });

  final HomeCategory category;
  final _CategoryTheme theme;
  final String userName;
  final ValueChanged<HomeCategory> onSelect;
  final VoidCallback? onSearchTap;
  final VoidCallback? onExploreTap;

  @override
  Widget build(BuildContext context) {
    final s = context.scale;
    final top = MediaQuery.paddingOf(context).top;
    final unit = _headerUnit(context);
    double y(double design) => top + unit * (design - 48);
    final marketing = category == HomeCategory.marketing;

    return ClipRRect(
      borderRadius: BorderRadius.vertical(bottom: Radius.circular(s(theme.radius))),
      child: ColoredBox(
        color: theme.tint,
        child: SizedBox(
          height: y(theme.height),
          child: Stack(
            children: [
              Positioned.fill(child: _HeaderBackdrop(theme)),
              Positioned(
                left: s(16),
                right: s(16),
                top: y(52),
                child: Column(
                  children: [
                    _CategoryGreeting(theme: theme, userName: userName),
                    SizedBox(height: s(8)),
                    _SearchRow(onTap: onSearchTap, style: theme.search),
                  ],
                ),
              ),
              Positioned(
                left: 0,
                right: 0,
                top: y(163),
                height: unit * 57,
                child: _CategoryTabs(selected: category, theme: theme, onSelect: onSelect),
              ),
              // The title itself is lettering in the background picture.
              Positioned(
                left: s(16),
                right: s(16),
                top: y(marketing ? 262 : 232),
                height: s(60),
                child: Semantics(header: true, label: theme.title),
              ),
              if (marketing) ..._marketingIntro(context, y),
              Positioned(
                left: 0,
                right: 0,
                top: y(switch (category) {
                  HomeCategory.marketing => 441,
                  HomeCategory.data => 319,
                  _ => 320,
                }),
                child: Center(
                  child: SizedBox(
                    width: unit * 358,
                    child: FittedBox(child: _topics()),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  List<Widget> _marketingIntro(BuildContext context, double Function(double) y) {
    final s = context.scale;
    Widget dot(double width, Color color) => Container(
      width: s(width),
      height: s(10),
      decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(s(5))),
    );
    const grey = Color(0xFF7B7B7B);
    return [
      Positioned(
        left: s(16),
        top: y(331),
        child: Text(
          'Learn to code, automate tasks\nand build cool stuff.',
          style: _spartan(context, 14, FontWeight.w500, color: Colors.white, lineHeight: 13),
        ),
      ),
      Positioned(
        left: s(16),
        top: y(369),
        child: _Pressable(
          onTap: onExploreTap,
          child: Container(
            width: s(86),
            height: s(32),
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: theme.accent,
              borderRadius: BorderRadius.circular(s(33)),
            ),
            child: Text('EXPLORE', style: _spartan(context, 14, FontWeight.w700)),
          ),
        ),
      ),
      Positioned(
        right: s(18),
        top: y(416),
        child: Row(
          children: [
            dot(18, theme.accent),
            SizedBox(width: s(5)),
            dot(11, grey),
            SizedBox(width: s(4)),
            dot(11, grey),
          ],
        ),
      ),
    ];
  }

  Widget _topics() => switch (category) {
    HomeCategory.data => _TopicGrid(
      topics: _DataAiLab._topics,
      gradient: const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Color(0xFFAA64FA), Color(0xFF673B9A)],
      ),
      onTap: onExploreTap,
    ),
    HomeCategory.marketing => _TopicGrid(
      topics: const [
        ('Content\nMarketing', HomeImages.topicContent, 76.5, 75),
        ('Performance\nMarketing', HomeImages.topicPerformance, 63.5, 75),
        ('Brand\nMarketing', HomeImages.topicBrand, 67.5, 72),
      ],
      gradient: const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Color(0xFF0F623D), Color(0xFF54EFAC)],
      ),
      onTap: onExploreTap,
    ),
    HomeCategory.design => _DesignTopics(onTap: onExploreTap),
    _ => _TopicGrid(
      topics: _CodingZone._topics,
      gradient: _CodingZone._tileGradient,
      onTap: onExploreTap,
    ),
  };
}

/// The avatar, name and bell in a category page's colours.
class _CategoryGreeting extends StatelessWidget {
  const _CategoryGreeting({required this.theme, required this.userName});

  final _CategoryTheme theme;
  final String userName;

  @override
  Widget build(BuildContext context) {
    final unit = _headerUnit(context);
    final star = theme.star;
    return Stack(
      clipBehavior: Clip.none,
      children: [
        if (star != null)
          Positioned(
            left: -unit * 2.7,
            top: -unit * 2,
            child: _Img(star, width: unit * 81.7, height: unit * 56),
          ),
        _GreetingRow(
          userName: userName,
          color: theme.dark ? Colors.white : _ink,
          shadow: theme.search.buttonShadow,
        ),
      ],
    );
  }
}

/// One design px of a category header. Its picture spans the screen, so this
/// one follows the screen's width: the tiles fill the space between the page's
/// 16 px margins and land exactly on their places in the picture.
double _headerUnit(BuildContext context) {
  final s = context.scale;
  return math.min((context.screenWidth - s(32)) / 358, s(1.06));
}

/// The header picture, its status bar area under the phone's own. Where that
/// one is taller, a mirrored copy carries the picture on upwards.
class _HeaderBackdrop extends StatelessWidget {
  const _HeaderBackdrop(this.theme);

  final _CategoryTheme theme;

  @override
  Widget build(BuildContext context) {
    final unit = _headerUnit(context);
    final height = unit * theme.height;
    final start = MediaQuery.paddingOf(context).top - unit * 48;
    final picture = _Img(
      theme.background,
      width: context.screenWidth,
      height: height,
      fit: BoxFit.fill,
    );
    return Stack(
      children: [
        if (start > 0)
          Positioned(
            left: 0,
            right: 0,
            top: start - height,
            height: height,
            child: Transform.flip(flipY: true, child: picture),
          ),
        Positioned(left: 0, right: 0, top: start, height: height, child: picture),
      ],
    );
  }
}

/// The search bar and tabs that stay at the top while a category page scrolls.
///
/// They take over the moment the header's own search bar reaches its pinned
/// place, over the same stretch of the header picture, so the header simply
/// seems to stop there and the rest of the page slides under it.
class _PinnedCategoryBar extends StatelessWidget {
  const _PinnedCategoryBar({
    required this.offset,
    required this.category,
    required this.theme,
    required this.userName,
    required this.onSelect,
    this.onSearchTap,
  });

  final ValueListenable<double> offset;
  final HomeCategory category;
  final _CategoryTheme theme;
  final String userName;
  final ValueChanged<HomeCategory> onSelect;
  final VoidCallback? onSearchTap;

  /// Down to the bottom of the tabs, status bar included.
  static double heightOf(BuildContext context) =>
      MediaQuery.paddingOf(context).top +
      _headerUnit(context) * (163 + 57 - 48) -
      context.scale(_searchTop - _pinnedTop);

  @override
  Widget build(BuildContext context) {
    final s = context.scale;
    final top = MediaQuery.paddingOf(context).top;
    final pinAt = s(_searchTop - _pinnedTop);
    final tabsHeight = _headerUnit(context) * 57;

    // Built once; scrolling only changes whether it shows.
    final backdrop = RepaintBoundary(
      child: ColoredBox(color: theme.tint, child: _HeaderBackdrop(theme)),
    );
    final bar = RepaintBoundary(
      child: Stack(
        children: [
          Positioned(
            left: s(16),
            right: s(16),
            top: top + s(_pinnedTop),
            child: _SearchRow(onTap: onSearchTap, style: theme.search),
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            height: tabsHeight,
            child: _CategoryTabs(selected: category, theme: theme, onSelect: onSelect),
          ),
        ],
      ),
    );
    final greeting = ExcludeSemantics(
      child: IgnorePointer(
        child: _CategoryGreeting(theme: theme, userName: userName),
      ),
    );

    return Positioned(
      left: 0,
      right: 0,
      top: 0,
      child: ValueListenableBuilder<double>(
        valueListenable: offset,
        builder: (context, value, _) {
          if (value < pinAt) return const SizedBox.shrink();
          final t = ((value - pinAt) / s(_pinFade)).clamp(0.0, 1.0);
          return SizedBox(
            height: heightOf(context),
            child: Stack(
              children: [
                Positioned(
                  left: 0,
                  right: 0,
                  top: -pinAt,
                  height: top + _headerUnit(context) * (theme.height - 48),
                  child: backdrop,
                ),
                // What is left of the greeting under the status bar moves on
                // up and fades.
                if (t < 1)
                  Positioned(
                    left: s(16),
                    right: s(16),
                    top: top + _headerUnit(context) * 4 - value,
                    child: Opacity(opacity: 1 - t, child: greeting),
                  ),
                Positioned.fill(child: bar),
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: 0,
                  height: 1,
                  child: ColoredBox(color: Colors.black.withValues(alpha: 0.08 * t)),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

/// Designverse's topics: a wide and a square tile, then the other way round.
class _DesignTopics extends StatelessWidget {
  const _DesignTopics({this.onTap});

  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final s = context.scale;
    Widget tile(
      int order,
      double width,
      String label,
      String image,
      String background,
      double pictureWidth,
      double pictureTop,
    ) => _Reveal(
      order: order,
      extra: 380,
      child: SizedBox(
        width: s(width),
        height: s(116),
        child: _TopicTile(
          label: label,
          image: image,
          background: background,
          pictureWidth: pictureWidth,
          pictureTop: pictureTop,
          onTap: onTap,
        ),
      ),
    );
    Widget row(Widget left, Widget right) => Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        left,
        SizedBox(width: s(6)),
        right,
      ],
    );
    return Column(
      children: [
        row(
          tile(
            0,
            236,
            'Graphic\nDesign',
            HomeImages.topicGraphic,
            HomeImages.topicGraphicBg,
            83.75,
            65.75,
          ),
          tile(1, 116, '3d Artist', HomeImages.topic3d, HomeImages.topic3dBg, 76.25, 58),
        ),
        SizedBox(height: s(6)),
        row(
          tile(
            0,
            116,
            'Motion\nDesign',
            HomeImages.topicMotion,
            HomeImages.topicMotionBg,
            57.5,
            68,
          ),
          tile(1, 236, 'UI/UX\nDesign', HomeImages.topicUiUx, HomeImages.topicUiUxBg, 71.75, 66),
        ),
      ],
    );
  }
}

// -- tabs ----------------------------------------------------------------------

/// All · Code · Data & AI · Marketing · Design. The strip behind them is part
/// of the header picture.
class _CategoryTabs extends StatelessWidget {
  const _CategoryTabs({required this.selected, required this.theme, required this.onSelect});

  final HomeCategory selected;
  final _CategoryTheme theme;
  final ValueChanged<HomeCategory> onSelect;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final category in HomeCategory.values)
          Expanded(
            child: _CategoryTab(
              category: category,
              selected: category == selected,
              theme: theme,
              onTap: () => onSelect(category),
            ),
          ),
      ],
    );
  }
}

class _CategoryTab extends StatelessWidget {
  const _CategoryTab({
    required this.category,
    required this.selected,
    required this.theme,
    required this.onTap,
  });

  final HomeCategory category;
  final bool selected;
  final _CategoryTheme theme;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final s = context.scale;
    final color = selected ? theme.accent : theme.tabInk;
    return Semantics(
      button: true,
      selected: selected,
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: Center(
          child: Container(
            width: s(68),
            clipBehavior: selected ? Clip.antiAlias : Clip.none,
            decoration: BoxDecoration(
              gradient: selected
                  ? LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: theme.tabFill,
                    )
                  : null,
              borderRadius: BorderRadius.vertical(bottom: Radius.circular(s(10))),
            ),
            child: Stack(
              alignment: Alignment.topCenter,
              children: [
                if (selected)
                  Container(
                    width: s(67),
                    height: s(5),
                    decoration: BoxDecoration(
                      color: theme.accent,
                      borderRadius: BorderRadius.vertical(bottom: Radius.elliptical(s(17), s(5))),
                    ),
                  ),
                Column(
                  children: [
                    SizedBox(height: s(6)),
                    _Glyph(_icon, color: color),
                    SizedBox(height: s(3)),
                    Text(
                      category.label,
                      maxLines: 1,
                      softWrap: false,
                      overflow: TextOverflow.visible,
                      style: _spartan(context, 12, FontWeight.w500, color: color, lineHeight: 11),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  String get _icon => switch (category) {
    HomeCategory.all => HomeImages.iconAll,
    HomeCategory.code => HomeImages.iconCode,
    HomeCategory.data => HomeImages.iconData,
    HomeCategory.marketing => HomeImages.iconMarketing,
    HomeCategory.design => HomeImages.iconDesign,
  };
}

/// One of the design's line icons, drawn in [color] or [gradient] (top to
/// bottom). The files are white on a transparent 28 px square.
class _Glyph extends StatelessWidget {
  const _Glyph(this.path, {this.color = Colors.white, this.gradient});

  final String path;
  final Color color;
  final List<Color>? gradient;

  @override
  Widget build(BuildContext context) {
    final side = context.scale(28);
    final colors = gradient;
    final icon = Image.asset(
      path,
      width: side,
      height: side,
      color: colors == null ? color : Colors.white,
      filterQuality: FilterQuality.medium,
      excludeFromSemantics: true,
    );
    if (colors == null) return icon;
    return ShaderMask(
      blendMode: BlendMode.srcIn,
      shaderCallback: (bounds) => LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: colors,
      ).createShader(bounds),
      child: icon,
    );
  }
}
