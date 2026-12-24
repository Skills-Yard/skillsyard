part of 'home_screen.dart';

// -- Coding Zone (design frame 198: 390 x 475) ---------------------------------

class _CodingZone extends StatelessWidget {
  const _CodingZone({this.onTopicTap, this.onViewAll});

  final VoidCallback? onTopicTap;
  final VoidCallback? onViewAll;

  static const List<(String, String, double, double)> _topics = [
    ('Web\nDevelopment', HomeImages.zoneWeb, 68, 66),
    ('Game\nDevelopment', HomeImages.zoneGame, 91, 70),
    ('App\nDevelopment', HomeImages.zoneApp, 41, 64),
    ('Cloud\n& DevOps', HomeImages.zoneCloud, 77, 66),
    ('Cybersecurity', HomeImages.zoneCyber, 62, 68),
    ('AI & ML', HomeImages.zoneAi, 71, 69),
  ];

  @override
  Widget build(BuildContext context) {
    final s = context.scale;
    return SizedBox(
      height: s(475),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          // Blue wash fading to white, as in the design.
          const Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Color(0x456C94DB), Color(0xB5C9D7FB), Colors.white],
                  stops: [0, 0.3448, 0.4483],
                ),
              ),
            ),
          ),
          // 1. The section's background picture (63 %).
          Positioned.fill(child: _Img(HomeImages.codingZoneBg, fit: BoxFit.cover, opacity: 0.63)),
          // 2. The "CODING ZONE" heading with its magnifier and gamepad.
          Positioned(
            left: -s(7),
            right: -s(43),
            top: s(10),
            height: s(94),
            child: _Reveal(
              child: _Img(
                HomeImages.codingZoneTitle,
                fit: BoxFit.contain,
                fallback: Center(
                  child: Text(
                    'CODING ZONE',
                    style: _spartan(
                      context,
                      34,
                      FontWeight.w800,
                      color: const Color(0xFF1C4FD8),
                      lineHeight: 34,
                    ),
                  ),
                ),
              ),
            ),
          ),
          // 3. The zip line along the top and bottom edges.
          Positioned(
            left: -s(36),
            right: -s(36),
            top: -s(4),
            height: s(17),
            child: const _ZipLine(),
          ),
          Positioned(
            left: -s(36),
            right: -s(36),
            top: s(460),
            height: s(17),
            child: const _ZipLine(),
          ),
          Positioned(
            left: 0,
            right: 0,
            top: s(126),
            child: _TopicGrid(
              topics: _topics,
              gradient: const RadialGradient(
                radius: 0.69,
                colors: [Color(0xFF1981FF), Color(0xFF0F4D99)],
              ),
              onTap: onTopicTap,
            ),
          ),
          Positioned(
            left: 0,
            right: 0,
            top: s(392),
            child: _Reveal(
              child: _ViewAllButton(onTap: onViewAll, color: _inkSoft),
            ),
          ),
        ],
      ),
    );
  }
}

class _ZipLine extends StatelessWidget {
  const _ZipLine();

  @override
  Widget build(BuildContext context) {
    return _Img(
      HomeImages.zipLine,
      fit: BoxFit.fill,
      opacity: 0.8,
      // Until the picture exists: a blue stitched band.
      fallback: CustomPaint(painter: _ZipPainter()),
    );
  }
}

class _ZipPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final band = Paint()..color = const Color(0xFF7FA8F0);
    final tooth = Paint()..color = const Color(0xFF3F74E0);
    final mid = size.height / 2;
    canvas.drawRect(Rect.fromLTWH(0, mid - 2, size.width, 4), band);
    for (double x = 0; x < size.width; x += 6) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(Rect.fromLTWH(x, mid - 6, 4, 12), const Radius.circular(1.5)),
        tooth,
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

// -- promo carousel (design frame 268) --------------------------------------------

/// Three promo cards; the middle one is full size (213 x 300), the ones at
/// the sides 10 % smaller. It loops both ways and settles card by card,
/// and moves on by itself every few seconds while it is on screen and not
/// being touched.
class _PromoCarousel extends StatefulWidget {
  const _PromoCarousel({this.onExplore});

  final VoidCallback? onExplore;

  @override
  State<_PromoCarousel> createState() => _PromoCarouselState();
}

class _PromoCarouselState extends State<_PromoCarousel> {
  static const _cards = [
    (HomeImages.promoGraphicDesign, [Color(0xFF0B3B1E), Color(0xFF01241C)], Color(0xFF141F26)),
    (HomeImages.promoWebDev, [Color(0xFF3A8DFF), Color(0xFF45A627)], _ink),
    (HomeImages.promoGameDev, [Color(0xFF3B1FD1), Color(0xFF21098F)], Color(0xFF11016C)),
  ];

  /// A long run of pages, starting in the middle on the web card, so it
  /// can be swiped either way for a long time.
  static const _loops = 1000;

  PageController? _controller;
  double _fraction = 0;

  static const _wait = Duration(seconds: 3);
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _startTimer();
  }

  void _startTimer() {
    _timer?.cancel();
    _timer = Timer(_wait, _next);
  }

  void _next() {
    if (!mounted) return;
    if (_canMove) {
      _controller!.nextPage(
        duration: const Duration(milliseconds: 700),
        curve: Curves.easeInOutCubic,
      );
    }
    _startTimer();
  }

  /// Only when someone can see it: app in front, this tab and page showing,
  /// scrolled into view, and animations not turned off in the settings.
  bool get _canMove {
    final state = WidgetsBinding.instance.lifecycleState;
    if (state != null && state != AppLifecycleState.resumed) return false;
    if (_controller?.hasClients != true || !_visible || _reduceMotion) return false;
    if (ModalRoute.of(context)?.isCurrent == false) return false;
    final box = context.findRenderObject();
    if (box is! RenderBox || !box.hasSize) return false;
    final top = box.localToGlobal(Offset.zero).dy;
    return top < MediaQuery.sizeOf(context).height && top + box.size.height > 0;
  }

  bool _visible = true;
  bool _reduceMotion = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _visible = Visibility.of(context);
    _reduceMotion = MediaQuery.disableAnimationsOf(context);
  }

  PageController _controllerFor(double fraction) {
    if (_controller == null || _fraction != fraction) {
      final page = _controller?.hasClients == true
          ? (_controller!.page ?? 0).round()
          : _loops ~/ 2 * _cards.length + 1;
      _controller?.dispose();
      _controller = PageController(viewportFraction: fraction, initialPage: page);
      _fraction = fraction;
    }
    return _controller!;
  }

  @override
  void dispose() {
    _timer?.cancel();
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = context.scale;
    // A card plus its 14 px gap, as a share of the screen.
    final controller = _controllerFor(((s(213) + s(14)) / context.screenWidth).clamp(0.3, 1.0));
    return SizedBox(
      height: s(300),
      // A touch stops the clock; it starts again once the finger lifts.
      child: Listener(
        onPointerDown: (_) => _timer?.cancel(),
        onPointerUp: (_) => _startTimer(),
        onPointerCancel: (_) => _startTimer(),
        child: PageView.builder(
          controller: controller,
          physics: const BouncingScrollPhysics(),
          itemCount: _loops * _cards.length,
          itemBuilder: (context, index) {
            final card = _cards[index % _cards.length];
            return AnimatedBuilder(
              animation: controller,
              builder: (context, child) {
                final page = controller.hasClients && controller.position.haveDimensions
                    ? controller.page ?? controller.initialPage.toDouble()
                    : controller.initialPage.toDouble();
                final distance = (page - index).abs().clamp(0.0, 1.0);
                return Center(
                  child: Transform.scale(scale: 1 - 0.1 * distance, child: child),
                );
              },
              child: _PromoCard(
                image: card.$1,
                colors: card.$2,
                ink: card.$3,
                onExplore: widget.onExplore,
              ),
            );
          },
        ),
      ),
    );
  }
}

class _PromoCard extends StatelessWidget {
  const _PromoCard({required this.image, required this.colors, required this.ink, this.onExplore});

  final String image;
  final List<Color> colors;
  final Color ink;
  final VoidCallback? onExplore;

  @override
  Widget build(BuildContext context) {
    final s = context.scale;
    return _Pressable(
      onTap: onExplore,
      child: SizedBox(
        width: s(213),
        height: s(300),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(s(26)),
          child: Stack(
            fit: StackFit.expand,
            children: [
              _Img(
                image,
                fit: BoxFit.cover,
                fallback: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: colors,
                    ),
                  ),
                ),
              ),
              Positioned(
                left: 0,
                right: 0,
                bottom: s(16),
                child: Center(
                  child: Container(
                    width: s(115),
                    height: s(36),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(s(33)),
                      boxShadow: const [
                        BoxShadow(color: Color(0xFFB0E5CF), offset: Offset(1, 1), blurRadius: 4),
                      ],
                    ),
                    child: Text(
                      'EXPLORE',
                      style: _spartan(context, 16, FontWeight.w700, color: ink),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// -- Data and AI Lab (design frame 146: 390 x 441) -----------------------------------

class _DataAiLab extends StatelessWidget {
  const _DataAiLab({this.onTopicTap, this.onViewAll});

  final VoidCallback? onTopicTap;
  final VoidCallback? onViewAll;

  static const List<(String, String, double, double)> _topics = [
    ('Data\nAnalysis', HomeImages.labDataAnalysis, 61, 67),
    ('Machine\nLearning', HomeImages.labMachineLearning, 53, 66),
    ('Deep\nLearning', HomeImages.labDeepLearning, 59, 66),
    ('Generative\nAI', HomeImages.labGenerativeAi, 63, 68),
    ('Data\nEngineering', HomeImages.labDataEngineering, 59, 72.5),
    ('Business\nAnalytics', HomeImages.labBusinessAnalytics, 64, 74),
  ];

  @override
  Widget build(BuildContext context) {
    final s = context.scale;
    return SizedBox(
      height: s(441),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          // The yellow arch. Dots, curve and sketched border are all in the
          // picture: blending and clipping them here cost time every frame.
          Positioned(
            left: 0,
            right: 0,
            top: s(5),
            height: s(436.5),
            child: _Img(
              HomeImages.dataAiTexture,
              width: context.screenWidth,
              fit: BoxFit.fill,
              fallback: DecoratedBox(
                decoration: BoxDecoration(
                  color: const Color(0xFFFAF100),
                  borderRadius: BorderRadius.vertical(top: Radius.circular(s(180))),
                ),
              ),
            ),
          ),
          // The heading, the AI chip on the left and the laptop on the right.
          Positioned(
            left: 0,
            right: 0,
            top: s(32),
            height: s(31),
            child: _Reveal(
              child: _Img(
                HomeImages.dataAiTitle,
                fit: BoxFit.contain,
                fallback: Center(
                  child: Text(
                    'DATA AND AI LAB',
                    style: _spartan(
                      context,
                      26,
                      FontWeight.w800,
                      fontStyle: FontStyle.italic,
                      color: const Color(0xFF6413C4),
                      lineHeight: 26,
                    ),
                  ),
                ),
              ),
            ),
          ),
          Positioned(
            left: s(1),
            top: s(5),
            child: _Img(HomeImages.dataAiLeft, width: s(87), height: s(86)),
          ),
          Positioned(
            left: s(302),
            top: s(16),
            child: Transform.flip(
              flipX: true,
              child: _Img(HomeImages.dataAiRight, width: s(85), height: s(71)),
            ),
          ),
          Positioned(
            left: 0,
            right: 0,
            top: s(91),
            child: _TopicGrid(
              topics: _topics,
              gradient: const LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Color(0xFF9C48FF), Color(0xFF32006D)],
              ),
              onTap: onTopicTap,
            ),
          ),
          Positioned(
            left: 0,
            right: 0,
            top: s(357),
            child: _Reveal(
              child: _ViewAllButton(onTap: onViewAll, color: _inkSoft),
            ),
          ),
        ],
      ),
    );
  }
}
