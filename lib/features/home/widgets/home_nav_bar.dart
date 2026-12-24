import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../core/utils/responsive.dart';

class HomeNavItem {
  const HomeNavItem({required this.icon, required this.activeIcon, required this.label});

  final IconData icon;
  final IconData activeIcon;
  final String label;
}

/// The floating nav bar of the home design: 324 x 66, 20 px above
/// the bottom. The selected tab is a dark pill with its icon and label;
/// the others are bare white icons.
class HomeNavBar extends StatelessWidget {
  const HomeNavBar({
    super.key,
    required this.items,
    required this.currentIndex,
    required this.onTap,
  });

  final List<HomeNavItem> items;
  final int currentIndex;
  final ValueChanged<int> onTap;

  @override
  Widget build(BuildContext context) {
    final s = context.scale;
    return SafeArea(
      top: false,
      child: Padding(
        padding: EdgeInsets.only(bottom: s(20)),
        child: Center(
          heightFactor: 1,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(s(24)),
            // A plain translucent grey: a live blur here would be redone on every
            // frame the page scrolls.
            child: Container(
              width: s(324),
              height: s(66),
              padding: EdgeInsets.symmetric(horizontal: s(18), vertical: s(8)),
              color: const Color(0xE68A8A8A),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  for (var i = 0; i < items.length; i++)
                    _NavButton(item: items[i], selected: i == currentIndex, onTap: () => onTap(i)),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _NavButton extends StatelessWidget {
  const _NavButton({required this.item, required this.selected, required this.onTap});

  final HomeNavItem item;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final s = context.scale;
    return Semantics(
      button: true,
      selected: selected,
      label: item.label,
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOutCubic,
          width: selected ? s(100) : s(48),
          height: s(48),
          decoration: BoxDecoration(
            color: selected ? const Color(0xFF2D2D2D).withValues(alpha: 0.48) : Colors.transparent,
            borderRadius: BorderRadius.circular(s(20)),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(selected ? item.activeIcon : item.icon, color: Colors.white, size: s(26)),
              if (selected) ...[
                SizedBox(width: s(6)),
                Flexible(
                  child: Text(
                    item.label,
                    maxLines: 1,
                    overflow: TextOverflow.clip,
                    softWrap: false,
                    style: GoogleFonts.leagueSpartan(
                      fontSize: s(16),
                      fontWeight: FontWeight.w500,
                      color: Colors.white,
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
