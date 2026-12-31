import 'package:flutter/material.dart';

import '../../../core/theme/design_text.dart';
import '../../../core/utils/responsive.dart';

/// A tab of the nav bar: a grey icon, and when it is selected a larger one in
/// colour, on a pale pill of the same colour. Sizes are in design px.
class _NavItem {
  const _NavItem(this.label, this.icon, this.size, this.activeSize, this.pill, this.text);

  final String label;
  final String icon;
  final Size size;
  final Size activeSize;
  final Color pill;
  final Color text;

  String get image => 'assets/images/nav/$icon.png';
}

/// The app's floating nav bar: 326 x 58 and white, 20 px above the bottom. The
/// selected tab is a coloured pill with its icon and label.
class HomeNavBar extends StatelessWidget {
  const HomeNavBar({super.key, required this.currentIndex, required this.onTap});

  final int currentIndex;
  final ValueChanged<int> onTap;

  // The design has the first two selected; the others' colours follow them.
  static const _items = [
    _NavItem('Home', 'home', Size(24, 24), Size(34, 34), Color(0xFFD5F7EC), Color(0xFF0A5B38)),
    _NavItem(
      'Learnings',
      'learnings',
      Size(22, 25),
      Size(30, 33),
      Color(0xFFC6E7FD),
      Color(0xFF003A97),
    ),
    _NavItem(
      'Explore',
      'explore',
      Size(25, 27),
      Size(30, 33),
      Color(0xFFFFDDE8),
      Color(0xFF97184A),
    ),
    _NavItem(
      'Profile',
      'profile',
      Size(26, 28),
      Size(34, 36),
      Color(0xFFE7DFFF),
      Color(0xFF43239B),
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final s = context.scale;
    return SafeArea(
      top: false,
      child: Padding(
        padding: EdgeInsets.only(bottom: s(20)),
        child: Center(
          heightFactor: 1,
          child: Container(
            width: s(326),
            height: s(58),
            padding: EdgeInsets.symmetric(horizontal: s(1)),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(s(49)),
              boxShadow: [
                BoxShadow(
                  color: const Color(0x33000000),
                  blurRadius: s(23),
                  offset: Offset(s(1), s(2)),
                ),
              ],
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                for (final (i, item) in _items.indexed)
                  _NavButton(item: item, selected: i == currentIndex, onTap: () => onTap(i)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _NavButton extends StatelessWidget {
  const _NavButton({required this.item, required this.selected, required this.onTap});

  final _NavItem item;
  final bool selected;
  final VoidCallback onTap;

  static const _inColour = ColorFilter.mode(Colors.transparent, BlendMode.dst);

  /// The icon's brightness without its colour.
  static const _inGrey = ColorFilter.matrix([
    0.3, 0.59, 0.11, 0, 0, //
    0.3, 0.59, 0.11, 0, 0, //
    0.3, 0.59, 0.11, 0, 0, //
    0, 0, 0, 1, 0, //
  ]);

  @override
  Widget build(BuildContext context) {
    final s = context.scale;
    final size = selected ? item.activeSize : item.size;
    return Semantics(
      button: true,
      selected: selected,
      label: item.label,
      excludeSemantics: true,
      onTap: onTap,
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOutCubic,
          width: s(selected ? 126 : 58),
          height: s(54),
          padding: EdgeInsets.symmetric(horizontal: s(selected ? 10 : 0)),
          decoration: BoxDecoration(
            color: selected ? item.pill : item.pill.withValues(alpha: 0),
            borderRadius: BorderRadius.circular(s(33)),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              ColorFiltered(
                colorFilter: selected ? _inColour : _inGrey,
                child: Image.asset(item.image, width: s(size.width), height: s(size.height)),
              ),
              if (selected) ...[
                SizedBox(width: s(6)),
                // Smaller while the pill is still growing, and if
                // the phone's text size leaves no room for it.
                Flexible(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      item.label,
                      style: spartan(context, 16, FontWeight.w500, color: item.text),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
