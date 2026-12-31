import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/storage/secure_storage_service.dart';
import '../data/sample_library.dart';
import '../models/learning_library.dart';
import 'my_courses_provider.dart';

/// The signed-in user's courses, or the sample ones when nobody is signed in.
///
/// Dropped with the screen, so that logging out doesn't leave the last user's
/// courses here.
final learningLibraryProvider = FutureProvider.autoDispose<LearningLibrary>((ref) async {
  // Watched either way: signing in refreshes it, and with it this.
  final courses = ref.watch(myCoursesProvider.future);
  // It fails for a user who isn't signed in, which is no error here.
  courses.ignore();
  if (await SecureStorageService.readAccessToken() == null) return sampleLibrary;
  return LearningLibrary.of(await courses);
});
