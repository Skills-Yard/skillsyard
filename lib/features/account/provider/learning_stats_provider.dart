import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/storage/secure_storage_service.dart';
import '../../my_learning/provider/learning_activity_provider.dart';
import '../../my_learning/provider/my_courses_provider.dart';
import '../models/learning_stats.dart';

/// The signed-in user's own numbers, or the sample ones for a visitor.
///
/// Dropped with the page, so that logging out doesn't leave the last user's.
final learningStatsProvider = FutureProvider.autoDispose<LearningStats>((ref) async {
  // Watched either way: signing in refreshes it, and with it this.
  final courses = ref.watch(myCoursesProvider.future);
  final activity = ref.watch(learningActivityProvider.future);
  // They fail for a visitor, which is no error here.
  courses.ignore();
  activity.ignore();
  final now = ref.watch(clockProvider)();
  if (await SecureStorageService.readAccessToken() == null) return sampleStats;
  return LearningStats.of(await courses, await activity, now);
});
