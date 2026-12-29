import 'package:flutter_riverpod/flutter_riverpod.dart';

/// What the home tab is showing: the full home page ([all]) or one of the
/// four category pages.
enum HomeCategory {
  all('All'),
  code('Code'),
  data('Data & AI'),
  marketing('Marketing'),
  design('Design');

  const HomeCategory(this.label);

  /// Its name in the category pages' tab strip.
  final String label;
}

/// The page in view. Set by the home tiles and the tab strip, and by the
/// back button, which returns to [HomeCategory.all].
final homeCategoryProvider = StateProvider<HomeCategory>((ref) => HomeCategory.all);
