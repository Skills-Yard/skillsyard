part of 'home_screen.dart';

/// The round button on a course card that puts the course in the cart. Once
/// it is there the button shows a tick, and takes it out again.
class _CartButton extends ConsumerWidget {
  const _CartButton({required this.course, required this.size});

  final _HomeCourse course;

  /// The circle's diameter in design px.
  final double size;

  /// Room around the circle that can be tapped too.
  static const double pad = 7;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = context.scale;
    final key = course.cartKey;
    final added = ref.watch(cartProvider.select((cart) => cart.any((item) => item.key == key)));
    return Tappable(
      onTap: () {
        HapticFeedback.selectionClick();
        ref.read(cartProvider.notifier).toggle(key, course.course ?? sampleCourse);
      },
      label: added ? 'Remove ${course.title} from cart' : 'Add ${course.title} to cart',
      child: Padding(
        padding: EdgeInsets.all(s(pad)),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          width: s(size),
          height: s(size),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: added ? const Color(0xFF0A7347) : Colors.white,
            shape: BoxShape.circle,
            boxShadow: const [
              BoxShadow(color: Color(0x33000000), offset: Offset(0, 1), blurRadius: 4),
            ],
          ),
          child: Icon(
            added ? Icons.check_rounded : Icons.add_shopping_cart_rounded,
            size: s(size * 0.56),
            color: added ? Colors.white : const Color(0xFF0A5B38),
          ),
        ),
      ),
    );
  }
}

/// The green "View Cart" pill floating 8 px above the nav bar, while there is
/// something in the cart.
class _ViewCartPill extends ConsumerWidget {
  const _ViewCartPill();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = context.scale;
    final count = ref.watch(cartProvider.select((cart) => cart.length));
    return Positioned(
      left: 0,
      right: 0,
      // The nav bar's height is the page's bottom padding.
      bottom: MediaQuery.paddingOf(context).bottom + s(8),
      child: AnimatedSwitcher(
        duration: const Duration(milliseconds: 260),
        switchInCurve: Curves.easeOutBack,
        switchOutCurve: Curves.easeIn,
        transitionBuilder: (child, animation) => ScaleTransition(scale: animation, child: child),
        child: count == 0
            ? const SizedBox.shrink()
            : Center(key: const ValueKey('pill'), heightFactor: 1, child: _pill(context, count)),
      ),
    );
  }

  Widget _pill(BuildContext context, int count) {
    final s = context.scale;
    return Semantics(
      button: true,
      label: 'View Cart, $count ${count == 1 ? 'course' : 'courses'}',
      excludeSemantics: true,
      onTap: () => _open(context),
      child: _Pressable(
        onTap: () => _open(context),
        // The pill's height is fixed, so its text doesn't grow with the
        // phone's text size.
        child: MediaQuery.withNoTextScaling(
          child: Container(
            height: s(42),
            padding: EdgeInsets.only(left: s(2), right: s(10)),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(s(21)),
              gradient: const LinearGradient(
                begin: Alignment(-0.4, -2.4),
                end: Alignment(0.4, 2.4),
                colors: [Color(0xFF064A2D), Color(0xFF095B39), Color(0xFF0FAC6B)],
                stops: [0, 0.43, 1],
              ),
              boxShadow: const [
                BoxShadow(color: Color(0x26000000), offset: Offset(0, 1), blurRadius: 6),
              ],
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: s(38),
                  height: s(38),
                  alignment: Alignment.center,
                  decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
                  child: const DesignIcon(HomeImages.cart, width: 24, height: 25),
                ),
                SizedBox(width: s(6)),
                Text(
                  'View Cart',
                  style: _spartan(context, 16, FontWeight.w600, color: Colors.white),
                ),
                SizedBox(width: s(11)),
                Container(
                  height: s(22),
                  constraints: BoxConstraints(minWidth: s(22)),
                  padding: EdgeInsets.symmetric(horizontal: s(6)),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(s(11)),
                  ),
                  child: Center(
                    widthFactor: 1,
                    child: Text(
                      '$count',
                      style: _spartan(context, 14, FontWeight.w600, color: const Color(0xFF0A5B38)),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _open(BuildContext context) =>
      Navigator.of(context).push(MaterialPageRoute(builder: (_) => const CheckoutScreen.cart()));
}
