import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../auth/provider/auth_provider.dart';
import '../../home/models/course.dart';
import '../../home/provider/catalog_provider.dart';
import '../data/wishlist_api.dart';

final wishlistApiProvider = Provider<WishlistApi>((ref) => WishlistApi(ref.watch(dioProvider)));

/// Just the wishlisted course ids — invalidated after login and after every
/// add/remove so any [WishlistHeartButton] and the Wishlist screen stay in
/// sync with the server.
final wishlistIdsProvider = FutureProvider<Set<String>>(
  (ref) => ref.watch(wishlistApiProvider).fetchWishlistedCourseIds(),
);

/// Cross-references the wishlisted ids against the catalog already fetched
/// for the home screen, so the Wishlist screen shows the same lean
/// title/image/rating card data as Home — full details are only fetched
/// (via the existing GraphQL course-detail query) once a course is tapped.
final wishlistedCoursesProvider = FutureProvider<List<Course>>((ref) async {
  final ids = await ref.watch(wishlistIdsProvider.future);
  final catalog = await ref.watch(catalogProvider.future);
  return catalog.courses
      .where((summary) => ids.contains(summary.id))
      .map(Course.fromRemoteSummary)
      .toList();
});
