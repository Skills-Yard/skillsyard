import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../account/account_screen.dart';
import '../my_learning/my_learning_screen.dart';
import '../search/search_screen.dart';
import 'home_screen.dart';
import 'provider/home_category_provider.dart';
import 'widgets/home_nav_bar.dart';

class MainShell extends ConsumerStatefulWidget {
  const MainShell({super.key});

  @override
  ConsumerState<MainShell> createState() => _MainShellState();
}

class _MainShellState extends ConsumerState<MainShell> {
  static const _home = 0, _explore = 1;

  int _index = _home;
  DateTime? _lastBackPress;

  static const _items = [
    HomeNavItem(icon: Icons.home_outlined, activeIcon: Icons.home_rounded, label: 'Home'),
    HomeNavItem(icon: Icons.explore_outlined, activeIcon: Icons.explore, label: 'Explore'),
    HomeNavItem(
      icon: Icons.calendar_month_outlined,
      activeIcon: Icons.calendar_month,
      label: 'Learning',
    ),
    HomeNavItem(
      icon: Icons.person_outline_rounded,
      activeIcon: Icons.person_rounded,
      label: 'Profile',
    ),
  ];

  late final List<Widget> _screens = [
    HomeScreen(onSearchTap: () => _select(_explore), onExploreTap: () => _select(_explore)),
    const SearchScreen(),
    const MyLearningScreen(),
    const AccountScreen(),
  ];

  void _select(int index) => setState(() => _index = index);

  void _handlePop(bool didPop) {
    if (didPop) return;

    // On any other tab, back goes to Home first instead of leaving the app.
    if (_index != _home) {
      _select(_home);
      return;
    }

    // From a category page, back to the home page itself.
    if (ref.read(homeCategoryProvider) != HomeCategory.all) {
      ref.read(homeCategoryProvider.notifier).state = HomeCategory.all;
      return;
    }

    // Already on Home — require a second back press within 2s to actually exit.
    final now = DateTime.now();
    if (_lastBackPress != null && now.difference(_lastBackPress!) < const Duration(seconds: 2)) {
      SystemNavigator.pop();
      return;
    }
    _lastBackPress = now;
    ScaffoldMessenger.of(context)
      ..clearSnackBars()
      ..showSnackBar(
        const SnackBar(content: Text('Press back again to exit'), duration: Duration(seconds: 2)),
      );
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) => _handlePop(didPop),
      child: Scaffold(
        // The bar floats over the page; screens get its height as bottom
        // padding, so their SafeAreas keep content clear of it.
        extendBody: true,
        body: IndexedStack(index: _index, children: _screens),
        bottomNavigationBar: HomeNavBar(items: _items, currentIndex: _index, onTap: _select),
      ),
    );
  }
}
