import 'package:flutter/material.dart';

import '../../../core/theme/design_text.dart';
import '../../../core/utils/responsive.dart';

/// A tab of the nav bar: an outlined icon, and a coloured one on a pill of its
/// own colour when it is selected. Sizes are in design px.
class _NavItem {
  const _NavItem(this.label, this.icon, this.size, this.activeSize, this.pill);

  final String label;
  final String icon;
  final Size size;
  final Size activeSize;
  final Color pill;

  String get image => 'assets/images/nav/$icon.png';
  String get activeImage => 'assets/images/nav/${icon}_active.png';
}

/// The app's floating nav bar: 326 x 58 and white, 20 px above the bottom. The
/// selected tab is a coloured pill with its icon and label.
class HomeNavBar extends StatelessWidget {
  const HomeNavBar({super.key, required this.currentIndex, required this.onTap});

  final int currentIndex;
  final ValueChanged<int> onTap;

  static const _items = [
    _NavItem('Home', 'home', Size(27, 30), Size(30, 30), Color(0xFFA8BEB4)),
    _NavItem('Explore', 'explore', Size(25, 27), Size(28, 31), Color(0xFFA8B4C2)),
    _NavItem('Learning', 'learning', Size(27, 28), Size(31, 34), Color(0xFFC2A8AF)),
    _NavItem('Profile', 'profile', Size(24, 28), Size(32, 34), Color(0xFFAEA7C2)),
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
            padding: EdgeInsets.symmetric(horizontal: s(2)),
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
          padding: EdgeInsets.symmetric(horizontal: s(selected ? 8 : 0)),
          decoration: BoxDecoration(
            color: selected ? item.pill : item.pill.withValues(alpha: 0),
            borderRadius: BorderRadius.circular(s(33)),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Image.asset(
                selected ? item.activeImage : item.image,
                width: s(size.width),
                height: s(size.height),
                // Keeps the last icon up while the other one loads.
                gaplessPlayback: true,
              ),
              if (selected) ...[
                SizedBox(width: s(8)),
                // Smaller while the pill is still growing, and if
                // the phone's text size leaves no room for it.
                Flexible(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      item.label,
                      style: spartan(context, 16, FontWeight.w500, color: Colors.white),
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
