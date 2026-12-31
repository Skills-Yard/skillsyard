import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart' show ValueListenable;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart' show ScrollDirection;
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../core/utils/number_format.dart';
import '../../core/utils/responsive.dart';
import '../../core/widgets/app_image.dart';
import '../course_detail/course_detail_screen.dart';
import '../course_detail/data/sample_course.dart';
import 'home_images.dart';
import 'models/course.dart';
import 'models/remote_course_summary.dart';
import 'provider/catalog_provider.dart';
import 'provider/home_category_provider.dart';

part 'home_header.dart';
part 'home_category.dart';
part 'home_courses.dart';
part 'home_zones.dart';
part 'home_footer.dart';

// -- design tokens (home_screen_final, 390 px wide) ---------------------------

const _ink = Color(0xFF2D2D2D);
const _inkSoft = Color(0xFF444444);
const _muted = Color(0xFF666666);
const _placeholder = Color(0xFFD9D9D9);
const _divider = Color(0xFFF4F4F4);
const _lime = Color(0xFFCBFA4F);

/// League Spartan, the home screen's only font. [lineHeight] is in design
/// px, like the CSS.
TextStyle _spartan(
  BuildContext context,
  double size,
  FontWeight weight, {
  Color color = _ink,
  double? lineHeight,
  FontStyle? fontStyle,
  TextDecoration? decoration,
  Color? decorationColor,
}) => GoogleFonts.leagueSpartan(
  fontSize: context.scale(size),
  fontWeight: weight,
  fontStyle: fontStyle,
  color: color,
  height: lineHeight == null ? null : lineHeight / size,
  decoration: decoration,
  decorationColor: decorationColor ?? color,
);

String _rupees(int amount) => '₹${formatThousands(amount)}';

/// One course as the home screen shows it. Built from the catalog when it
/// has loaded; until then (or when it is short) the design's placeholder
/// values stand in.
class _HomeCourse {
  const _HomeCourse({
    required this.title,
    this.image = '',
    this.duration = '3 Months',
    this.level = 'Intermediate',
    this.price,
    this.mrp,
    this.course,
  });

  factory _HomeCourse.fromSummary(RemoteCourseSummary s) {
    final course = Course.fromRemoteSummary(s);
    return _HomeCourse(
      title: s.title,
      image: course.image,
      duration: s.duration > 0 ? '${s.duration} Months' : '3 Months',
      level: s.level.isEmpty ? 'Intermediate' : _titleCase(s.level),
      price: s.priceAmount,
      course: course,
    );
  }

  static const placeholder = _HomeCourse(title: 'Course Title', price: 1899, mrp: 2999);
  static const featuredPlaceholder = _HomeCourse(title: 'Course Title 123 abcd');

  final String title;
  final String image;
  final String duration;
  final String level;

  /// Selling price; null hides the price.
  final int? price;

  /// Struck-through original price; shown only when known.
  final int? mrp;

  /// The real course behind it, to open its details. Null on placeholders,
  /// which open the sample course.
  final Course? course;

  // The catalog has no description or rating yet: the design's values.
  String get description => 'Short Description of the course abc.';
  double get rating => 4.7;

  static String _titleCase(String s) => s[0].toUpperCase() + s.substring(1).toLowerCase();

  void open(BuildContext context) {
    Navigator.of(
      context,
    ).push(MaterialPageRoute(builder: (_) => CourseDetailScreen(course: course ?? sampleCourse)));
  }
}

/// The home tab. A category tile opens that category's page in place, with
/// tabs to move between them; its "All" tab leads back here.
///
/// The home page, top to bottom: greeting and search, hero, category tiles,
/// "The Crowd Favourites", Coding Zone, a promo carousel, "The
/// Must-Learns", Data and AI Lab, "Fresh Outta Class", two career cards and
/// the "Your next era" footer. The floating nav bar belongs to [MainShell].
class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key, this.userName = 'Aria', this.onSearchTap, this.onExploreTap});

  final String userName;
  final VoidCallback? onSearchTap;
  final VoidCallback? onExploreTap;

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

/// The search bar's place in the header, measured from the top of the
/// safe area (design top 108 less the 48 px status bar).
const double _searchTop = 60;

/// Where the pinned search bar sits once it has scrolled up to the top.
const double _pinnedTop = 8;

/// Over how much scrolling the strip behind it fades in.
const double _pinFade = 24;

class _HomeScreenState extends ConsumerState<HomeScreen> {
  final _scroll = ScrollController();

  /// How far the page has scrolled; only the pinned bar listens to it, so
  /// scrolling never rebuilds the page itself.
  final _offset = ValueNotifier<double>(0);

  @override
  void initState() {
    super.initState();
    _scroll.addListener(() {
      // Capped where the bar is fully shown: past it, scrolling rebuilds nothing.
      final end = context.scale(_searchTop - _pinnedTop + _pinFade);
      _offset.value = _scroll.offset.clamp(0.0, end).toDouble();
    });
  }

  /// How much of the screen's top the pinned bar covers: the search bar, and
  /// on a category page its tabs.
  double _pinnedHeight(BuildContext context) => ref.read(homeCategoryProvider) == HomeCategory.all
      ? MediaQuery.paddingOf(context).top + context.scale(_pinnedTop + 43)
      : _PinnedCategoryBar.heightOf(context);

  @override
  void dispose() {
    _scroll.dispose();
    _offset.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = context.scale;
    final courses =
        ref.watch(catalogProvider).valueOrNull?.courses.map(_HomeCourse.fromSummary).toList() ??
        const <_HomeCourse>[];

    // Each section takes its own slice of the catalog (a banner, four
    // picture tiles, four cards); placeholders fill what it doesn't cover.
    List<_HomeCourse> slice(int start) => [
      for (var i = 0; i < _CourseSection.count; i++)
        if (start + i < courses.length)
          courses[start + i]
        else if (i == 0)
          _HomeCourse.featuredPlaceholder
        else
          _HomeCourse.placeholder,
    ];

    final category = ref.watch(homeCategoryProvider);
    final theme = _CategoryTheme.of(category);
    void select(HomeCategory c) => ref.read(homeCategoryProvider.notifier).state = c;
    // Each page opens at its top.
    ref.listen(homeCategoryProvider, (_, _) {
      if (_scroll.hasClients) _scroll.jumpTo(0);
    });

    final onSearch = widget.onSearchTap;
    final onExplore = widget.onExploreTap;

    // Spacing between blocks, from the design: 28 px around each dashed
    // line above it, 48 px below.
    Widget gap(double h) => SizedBox(height: s(h));
    Widget divider({double thickness = 2}) => Column(
      children: [
        gap(28),
        _DashedLine(thickness: thickness),
        gap(48),
      ],
    );

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: (theme?.dark ?? false ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark)
          .copyWith(statusBarColor: Colors.transparent),
      child: Scaffold(
        backgroundColor: Colors.white,
        body: Stack(
          children: [
            RefreshIndicator(
              // Below the pinned bar, not behind it.
              edgeOffset: _pinnedHeight(context),
              onRefresh: () => ref.refresh(catalogProvider.future),
              // No Android stretch at the ends either.
              child: ScrollConfiguration(
                behavior: ScrollConfiguration.of(context).copyWith(overscroll: false),
                child: SingleChildScrollView(
                  controller: _scroll,
                  // Stops at both ends; pull-to-refresh shows only the spinner.
                  physics: const _PinnedEdgesPhysics(parent: AlwaysScrollableScrollPhysics()),
                  // The whole page is built once, up front, so scrolling only moves
                  // finished pictures and never stops to build a section.
                  child: RepaintBoundary(
                    // A new page, not the old one changed: its cards animate in afresh.
                    child: Column(
                      key: ValueKey(category),
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        if (theme != null) ...[
                          _CategoryHeader(
                            category: category,
                            theme: theme,
                            userName: widget.userName,
                            onSelect: select,
                            onSearchTap: onSearch,
                            onExploreTap: onExplore,
                          ),
                          // The first heading is 615 px down the design.
                          gap(615 - theme.height),
                          _CourseSection.styled(
                            theme.sections[0],
                            courses: slice(0),
                            onViewAll: onSearch,
                          ),
                          divider(),
                          _Reveal(child: _PromoCarousel(onExplore: onExplore)),
                          divider(),
                          _CourseSection.styled(
                            theme.sections[1],
                            courses: slice(_CourseSection.count),
                            onViewAll: onSearch,
                          ),
                          divider(),
                          _CareerCards(onExplore: onExplore),
                          divider(),
                          _CourseSection.styled(
                            theme.sections[2],
                            courses: slice(_CourseSection.count * 2),
                            onViewAll: onSearch,
                          ),
                          gap(24),
                        ] else ...[
                          _Header(
                            userName: widget.userName,
                            onSearchTap: onSearch,
                            onExploreTap: onExplore,
                          ),
                          _CategoryTiles(onSelect: select),
                          gap(42),
                          _CourseSection(
                            label: 'The Crowd Favourites',
                            labelColor: const Color(0xFFF5DEDE),
                            bannerImage: HomeImages.bannerCrowd,
                            gradient: const [
                              Color(0xFF9D5252),
                              Color(0xFF532F31),
                              Color(0xFF281B1E),
                              Color(0xFF20181A),
                            ],
                            stops: const [0.0569, 0.4004, 0.7399, 0.9559],
                            courses: slice(0),
                            onViewAll: onSearch,
                          ),
                          divider(thickness: 3),
                          _CodingZone(onTopicTap: onExplore, onViewAll: onExplore),
                          divider(),
                          _Reveal(child: _PromoCarousel(onExplore: onExplore)),
                          divider(),
                          _CourseSection(
                            label: 'The Must-Learns',
                            labelSize: 22,
                            labelColor: const Color(0xFFCEDBD7),
                            bannerImage: HomeImages.bannerMust,
                            gradient: const [
                              Color(0xFF3A745F),
                              Color(0xFF3F7162),
                              Color(0xFF0D2324),
                              Color(0xFF20181A),
                            ],
                            stops: const [0.0569, 0.4004, 0.7399, 0.9559],
                            courses: slice(_CourseSection.count),
                            onViewAll: onSearch,
                          ),
                          divider(),
                          _DataAiLab(onTopicTap: onExplore, onViewAll: onExplore),
                          divider(),
                          _CourseSection(
                            label: 'Fresh Outta Class',
                            labelColor: const Color(0xFFEEDFFF),
                            bannerImage: HomeImages.bannerFresh,
                            gradient: const [
                              Color(0xFF8D5AC5),
                              Color(0xFF221622),
                              Color(0xFF20181A),
                            ],
                            stops: const [0.0569, 0.7471, 0.9559],
                            courses: slice(_CourseSection.count * 2),
                            onViewAll: onSearch,
                          ),
                          gap(48),
                          _CareerCards(onExplore: onExplore),
                          gap(27),
                        ],
                        const _Footer(),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            if (theme == null)
              _PinnedSearchBar(offset: _offset, onTap: onSearch)
            else
              _PinnedCategoryBar(
                offset: _offset,
                category: category,
                theme: theme,
                userName: widget.userName,
                onSelect: select,
                onSearchTap: onSearch,
              ),
          ],
        ),
      ),
    );
  }
}

// -- scrolling and motion -----------------------------------------------------

/// Bouncing physics' smooth glide, but the page stops dead at both ends.
///
/// Pulling down at the top is reported as an overscroll instead of moving
/// the content (as clamping physics does), so the [RefreshIndicator]'s
/// spinner drops in over a header that stays put.
class _PinnedEdgesPhysics extends BouncingScrollPhysics {
  const _PinnedEdgesPhysics({super.parent});

  @override
  _PinnedEdgesPhysics applyTo(ScrollPhysics? ancestor) =>
      _PinnedEdgesPhysics(parent: buildParent(ancestor));

  @override
  double applyBoundaryConditions(ScrollMetrics position, double value) {
    final min = position.minScrollExtent;
    // Dragging further down while already at the top.
    if (value < position.pixels && position.pixels <= min) return value - position.pixels;
    // A move that would cross the top: stop exactly at it.
    if (value < min && min < position.pixels) return value - min;
    // The same at the bottom.
    final max = position.maxScrollExtent;
    if (value > position.pixels && position.pixels >= max) return value - position.pixels;
    if (value > max && max > position.pixels) return value - max;
    return 0;
  }
}

/// The search bar that stays at the top while the page scrolls.
///
/// It appears exactly where the header's own search bar is at the moment
/// that one reaches the top, so the bar looks as if it simply stops there;
/// the pale strip behind it then fades in over the next few pixels.
class _PinnedSearchBar extends StatelessWidget {
  const _PinnedSearchBar({required this.offset, this.onTap});

  final ValueListenable<double> offset;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final s = context.scale;
    final top = MediaQuery.paddingOf(context).top;
    final pinAt = s(_searchTop - _pinnedTop);
    final fadeOver = s(_pinFade);

    return Positioned(
      left: 0,
      right: 0,
      top: 0,
      child: ValueListenableBuilder<double>(
        valueListenable: offset,
        // The bar itself is built once; only its visibility changes.
        child: RepaintBoundary(
          child: Padding(
            padding: EdgeInsets.fromLTRB(s(16), top + s(_pinnedTop), s(16), s(10)),
            child: _SearchRow(onTap: onTap, flat: true),
          ),
        ),
        builder: (context, value, bar) {
          if (value < pinAt) return const SizedBox.shrink();
          final t = ((value - pinAt) / fadeOver).clamp(0.0, 1.0);
          return DecoratedBox(
            decoration: BoxDecoration(
              // A flat colour and a hairline: no gradient or shadow to redraw.
              color: const Color(0xFFDDF9F9).withValues(alpha: t),
              border: Border(
                bottom: BorderSide(color: Colors.black.withValues(alpha: 0.06 * t)),
              ),
            ),
            child: bar,
          );
        },
      ),
    );
  }
}

/// Brings its child up from below every time it scrolls into view: it
/// rises, grows to full size and fades in. Scrolling back up, it comes down
/// from the top instead. Once it has left the screen it is made ready to
/// play again. [order] delays it a little, so cards side by side arrive one
/// after another.
///
/// In a sideways list it does the same along that list: a card swiped into
/// view slides in from the edge it comes from.
///
/// Only paint is animated (no layout), and while scrolling it only compares
/// numbers: its place on the page is measured once per layout.
class _Reveal extends StatefulWidget {
  const _Reveal({this.order = 0, this.extra = 0, required this.child});

  final int order;

  /// Milliseconds the animation runs on after the card has settled, for
  /// something inside it that follows (see [_RevealScope]).
  final int extra;
  final Widget child;

  @override
  State<_Reveal> createState() => _RevealState();
}

class _RevealState extends State<_Reveal> with SingleTickerProviderStateMixin {
  static const _play = 560;
  static const _stagger = 60;

  late final AnimationController _controller;
  late final Animation<double> _move;
  late final Animation<double> _fade;
  ScrollableState? _scrollable;
  ScrollPosition? _position;

  /// The sideways list the card sits in, if any.
  ScrollableState? _sideScrollable;
  ScrollPosition? _side;
  bool _still = false;
  bool _shown = false;

  /// Where it comes from: (0, 1) below, (0, -1) above, (1, 0) the right,
  /// (-1, 0) the left.
  Offset _from = const Offset(0, 1);

  /// The part of the animation that is only the [_Reveal.order] delay.
  late final double _delay;

  /// Where it sits on the page (not the screen), and how tall it is.
  double? _top;
  double _height = 0;

  /// The strip the pinned bar covers, which does not count as visible.
  double _barBottom = 0;

  /// The same along the sideways list.
  double _left = 0;
  double _width = 0;

  @override
  void initState() {
    super.initState();
    final delay = _stagger * widget.order;
    final total = delay + _play + widget.extra;
    _controller = AnimationController(
      vsync: this,
      duration: Duration(milliseconds: total),
    );
    final start = _delay = delay / total;
    final end = (delay + _play) / total;
    _move = CurvedAnimation(
      parent: _controller,
      curve: Interval(start, end, curve: Curves.easeOutQuart),
    );
    _fade = CurvedAnimation(
      parent: _controller,
      curve: Interval(start, start + (end - start) * 0.5, curve: Curves.easeOut),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // The page's scroll, not the sideways list a card may sit in.
    _scrollable = Scrollable.maybeOf(context, axis: Axis.vertical);
    _position?.removeListener(_check);
    _position = _scrollable?.position;
    _sideScrollable = Scrollable.maybeOf(context, axis: Axis.horizontal);
    _side?.removeListener(_checkSide);
    _side = _sideScrollable?.position;
    _still = _scrollable == null || MediaQuery.disableAnimationsOf(context);
    if (_still) {
      _shown = true;
      _controller.value = 1;
    } else {
      _position?.addListener(_check);
      _side?.addListener(_checkSide);
      _measureAfterLayout();
    }
  }

  @override
  void didUpdateWidget(_Reveal old) {
    super.didUpdateWidget(old);
    if (!_still) _measureAfterLayout();
  }

  void _measureAfterLayout() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final box = context.findRenderObject();
      final view = _scrollable?.context.findRenderObject();
      final position = _position;
      if (box is! RenderBox || view is! RenderBox || position == null) return;
      if (!box.hasSize || !view.hasSize) return;
      _top = box.localToGlobal(Offset.zero, ancestor: view).dy + position.pixels;
      _height = box.size.height;
      final home = context.findAncestorStateOfType<_HomeScreenState>();
      _barBottom = (home?._pinnedHeight(context) ?? 0) + context.scale(10);
      final row = _sideScrollable?.context.findRenderObject();
      final side = _side;
      if (side != null && row is RenderBox && row.hasSize) {
        _left = box.localToGlobal(Offset.zero, ancestor: row).dx + side.pixels;
        _width = box.size.width;
      }
      _check();
    });
  }

  void _checkSide() => _check(sideways: true);

  void _check({bool sideways = false}) {
    final position = _position;
    final pageTop = _top;
    if (_still || pageTop == null || position == null) return;
    final view = position.viewportDimension;
    final top = pageTop - position.pixels;
    final bottom = top + _height;

    final side = _side;
    final row = side?.viewportDimension ?? 0;
    final left = side == null ? 0.0 : _left - side.pixels;
    final right = left + _width;

    if (_shown) {
      // Fully off the screen: get ready for the next time.
      if (top > view || bottom < 0 || (side != null && (left > row || right < 0))) {
        _shown = false;
        _controller.value = 0;
      }
      return;
    }
    // Not swiped into view yet.
    if (side != null && (left > row - 12 || right < 12)) return;
    if (top < view * 0.94 && bottom > _barBottom) {
      _shown = true;
      if (sideways) {
        _from = Offset(left + _width / 2 > row / 2 ? 1 : -1, 0);
        // A swiped card follows the finger at once, without the delay.
        _controller.forward(from: _delay);
      } else {
        final up = position.userScrollDirection == ScrollDirection.forward && top < view / 2;
        _from = Offset(0, up ? -1 : 1);
        _controller.forward(from: 0);
      }
    }
  }

  @override
  void dispose() {
    _position?.removeListener(_check);
    _side?.removeListener(_checkSide);
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final rise = context.scale(64);
    // The outer boundary keeps a moving card from repainting the page, the
    // inner one keeps the card itself from being redrawn as it moves.
    return RepaintBoundary(
      child: AnimatedBuilder(
        animation: _controller,
        child: FadeTransition(
          opacity: _fade,
          alwaysIncludeSemantics: true,
          child: RepaintBoundary(
            child: _RevealScope(animation: _controller, start: _delay, child: widget.child),
          ),
        ),
        builder: (context, child) {
          final t = _move.value;
          final scale = 0.92 + 0.08 * t;
          final away = _from * (rise * (1 - t));
          return Transform(
            alignment: Alignment.center,
            transform: Matrix4.translationValues(away.dx, away.dy, 0)
              ..multiply(Matrix4.diagonal3Values(scale, scale, 1)),
            child: child,
          );
        },
      ),
    );
  }
}

/// Lets something inside a [_Reveal] move along with it.
class _RevealScope extends InheritedWidget {
  const _RevealScope({required this.animation, required this.start, required super.child});

  final Animation<double> animation;

  /// The point in [animation] where the card itself starts to move.
  final double start;

  @override
  bool updateShouldNotify(_RevealScope old) => animation != old.animation || start != old.start;
}

/// A topic tile's picture: once its tile is on the way in, it climbs up from
/// behind the tile's bottom edge and springs to full size. Plays every time
/// the tile does.
class _RisingPicture extends StatelessWidget {
  const _RisingPicture({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<_RevealScope>();
    if (scope == null) return child;
    final from = scope.start + (1 - scope.start) * 0.25;
    final climb = Interval(from, 1, curve: Curves.easeOutCubic);
    final grow = Interval(from, 1, curve: Curves.easeOutBack);
    final rise = context.scale(52);
    return AnimatedBuilder(
      animation: scope.animation,
      child: child,
      builder: (context, child) {
        final v = scope.animation.value;
        final size = 0.7 + 0.3 * grow.transform(v);
        return Transform(
          // Grows from its foot, so no gap opens at the tile's bottom edge.
          alignment: Alignment.bottomCenter,
          transform: Matrix4.translationValues(0, rise * (1 - climb.transform(v)), 0)
            ..multiply(Matrix4.diagonal3Values(size, size, 1)),
          child: child,
        );
      },
    );
  }
}

/// Sinks a little while pressed and springs back — every tappable card.
class _Pressable extends StatefulWidget {
  const _Pressable({required this.child, this.onTap});

  final Widget child;
  final VoidCallback? onTap;

  @override
  State<_Pressable> createState() => _PressableState();
}

class _PressableState extends State<_Pressable> {
  bool _down = false;

  void _set(bool down) {
    if (_down != down) setState(() => _down = down);
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: widget.onTap,
      onTapDown: (_) => _set(true),
      onTapUp: (_) => _set(false),
      onTapCancel: () => _set(false),
      child: AnimatedScale(
        scale: _down ? 0.97 : 1,
        duration: const Duration(milliseconds: 140),
        curve: Curves.easeOut,
        child: widget.child,
      ),
    );
  }
}

// -- shared pieces --------------------------------------------------------------

/// A picture from [HomeImages]. Shows [fallback] (nothing by default) until
/// the file exists, so a missing image never breaks the screen.
class _Img extends StatelessWidget {
  const _Img(
    this.path, {
    this.width,
    this.height,
    this.fit = BoxFit.contain,
    this.alignment = Alignment.center,
    this.opacity = 1,
    this.fallback,
  });

  final String path;
  final double? width;
  final double? height;
  final BoxFit fit;
  final Alignment alignment;
  final double opacity;
  final Widget? fallback;

  @override
  Widget build(BuildContext context) {
    // Decoded no bigger than it is shown: large files cost memory and time.
    final shown = (width ?? MediaQuery.sizeOf(context).width * 1.2);
    final pixels = (shown * MediaQuery.devicePixelRatioOf(context)).ceil();
    return Image(
      image: ResizeImage(AssetImage(path), width: pixels, policy: ResizeImagePolicy.fit),
      width: width,
      height: height,
      fit: fit,
      alignment: alignment,
      opacity: opacity == 1 ? null : AlwaysStoppedAnimation(opacity),
      filterQuality: FilterQuality.medium,
      gaplessPlayback: true,
      errorBuilder: (_, _, _) => fallback ?? SizedBox(width: width, height: height),
    );
  }
}

/// A section heading on its slanted colour band, which hugs the text.
class _SectionLabel extends StatelessWidget {
  const _SectionLabel(this.text, {required this.color, this.size = 20});

  final String text;
  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) {
    final s = context.scale;
    return Align(
      alignment: Alignment.centerLeft,
      child: CustomPaint(
        painter: _BandPainter(color: color, lean: s(13)),
        child: Container(
          height: s(27),
          padding: EdgeInsets.only(left: s(8), right: s(12)),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                text.toUpperCase(),
                maxLines: 1,
                softWrap: false,
                style: _spartan(context, size, FontWeight.w700, lineHeight: size * 0.9),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// A rounded band whose two ends lean to the right.
class _BandPainter extends CustomPainter {
  const _BandPainter({required this.color, required this.lean});

  final Color color;
  final double lean;

  @override
  void paint(Canvas canvas, Size size) {
    final band = _SlantClipper(topLeft: lean, bottomRight: size.width - lean).getClip(size);
    canvas.drawPath(band, Paint()..color = color);
  }

  @override
  bool shouldRepaint(_BandPainter old) => old.color != color || old.lean != lean;
}

class _ViewAllButton extends StatelessWidget {
  const _ViewAllButton({this.onTap, this.color = _ink});

  final VoidCallback? onTap;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final s = context.scale;
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: s(16)),
      child: Material(
        color: _divider,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(s(16)),
          side: const BorderSide(color: Color(0x33444444)),
        ),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(s(16)),
          child: SizedBox(
            height: s(40),
            width: double.infinity,
            child: Center(
              child: Text(
                'View All',
                style: _spartan(context, 18, FontWeight.w600, color: color, lineHeight: 17),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The full-width dashed line between sections.
class _DashedLine extends StatelessWidget {
  const _DashedLine({this.thickness = 2});

  final double thickness;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: thickness,
      width: double.infinity,
      child: CustomPaint(painter: _DashPainter(thickness: thickness)),
    );
  }
}

class _DashPainter extends CustomPainter {
  const _DashPainter({required this.thickness});

  final double thickness;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = _divider
      ..strokeWidth = thickness;
    const dash = 10.0, space = 8.0;
    final y = size.height / 2;
    for (double x = 0; x < size.width; x += dash + space) {
      canvas.drawLine(Offset(x, y), Offset(math.min(x + dash, size.width), y), paint);
    }
  }

  @override
  bool shouldRepaint(covariant _DashPainter old) => old.thickness != thickness;
}

/// A sideways-scrolling row with the design's 16 px edges and 12 px gaps.
/// Its vertical padding leaves room for shadows and the tags that stick
/// out above the cards; callers subtract it from the gaps around it.
class _HorizontalList extends StatelessWidget {
  const _HorizontalList({required this.children});

  static const double vPad = 6;

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final s = context.scale;
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      physics: const BouncingScrollPhysics(),
      padding: EdgeInsets.fromLTRB(s(16), s(vPad), s(16), s(vPad)),
      clipBehavior: Clip.none,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (var i = 0; i < children.length; i++) ...[
            if (i > 0) SizedBox(width: s(12)),
            // Cards past the second start off-screen; no point delaying them.
            _Reveal(order: math.min(i, 2), child: children[i]),
          ],
        ],
      ),
    );
  }
}

/// Square topic tiles in rows of three (Coding Zone, Data and AI Lab):
/// 116 px tiles, 5 px apart across, 6 px down.
class _TopicGrid extends StatelessWidget {
  const _TopicGrid({required this.topics, required this.gradient, this.onTap});

  /// Label, picture, and the picture's width and top in the 116 px tile.
  final List<(String, String, double, double)> topics;
  final Gradient gradient;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final s = context.scale;
    Widget row(int start) => Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        for (var i = start; i < start + 3; i++) ...[
          if (i > start) SizedBox(width: s(5)),
          _Reveal(
            order: i - start,
            extra: 380,
            child: SizedBox.square(
              dimension: s(116),
              child: _TopicTile(
                label: topics[i].$1,
                image: topics[i].$2,
                pictureWidth: topics[i].$3,
                pictureTop: topics[i].$4,
                gradient: gradient,
                onTap: onTap,
              ),
            ),
          ),
        ],
      ],
    );
    return Column(
      children: [
        for (var i = 0; i < topics.length; i += 3) ...[if (i > 0) SizedBox(height: s(6)), row(i)],
      ],
    );
  }
}

class _TopicTile extends StatelessWidget {
  const _TopicTile({
    required this.label,
    required this.image,
    required this.pictureWidth,
    required this.pictureTop,
    this.gradient,
    this.background,
    this.onTap,
  }) : assert(gradient != null || background != null);

  final String label;
  final String image;

  /// The picture runs off the tile's bottom edge, as in the design.
  final double pictureWidth;
  final double pictureTop;

  /// One of these is behind it: colours or a picture.
  final Gradient? gradient;
  final String? background;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final s = context.scale;
    return _Pressable(
      onTap: onTap,
      child: Container(
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(gradient: gradient, borderRadius: BorderRadius.circular(s(28))),
        child: Stack(
          children: [
            if (background != null) Positioned.fill(child: _Img(background!, fit: BoxFit.cover)),
            Positioned(
              left: 0,
              right: 0,
              top: s(pictureTop),
              bottom: 0,
              child: _RisingPicture(
                child: Center(
                  child: _Img(
                    image,
                    width: s(pictureWidth),
                    height: double.infinity,
                    fit: BoxFit.fitWidth,
                    alignment: Alignment.topCenter,
                  ),
                ),
              ),
            ),
            Positioned(
              left: s(6),
              right: s(6),
              top: s(24),
              // Room for two lines; a single one sits between them.
              height: s(34),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  label,
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  style: _spartan(
                    context,
                    16,
                    FontWeight.w500,
                    color: Colors.white,
                    lineHeight: 16,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
