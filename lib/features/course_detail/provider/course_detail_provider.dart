import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../home/data/catalog_api.dart';
import '../data/reviews_api.dart';
import '../models/remote_course_detail.dart';

final courseDetailProvider = FutureProvider.family<RemoteCourseDetail, String>((ref, slug) {
  return CatalogApi.fetchCourseDetail(slug);
});

/// Every student review; [courseReviewsProvider] picks the ones for a course.
final studentReviewsProvider = FutureProvider<List<StudentReview>>(
  (ref) => ReviewsApi.fetchReviews(),
);

/// Up to six reviews for a course page: the course's own first, then other
/// courses' (each card names its course).
final courseReviewsProvider = FutureProvider.family<List<StudentReview>, String?>((
  ref,
  slug,
) async {
  final all = await ref.watch(studentReviewsProvider.future);
  return [
    ...all.where((r) => slug != null && r.courseSlug == slug),
    ...all.where((r) => slug == null || r.courseSlug != slug),
  ].take(6).toList();
});
