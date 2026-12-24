import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../auth/provider/auth_provider.dart';
import '../data/lesson_progress_api.dart';
import '../data/lesson_video_api.dart';
import '../data/my_courses_api.dart';
import '../models/enrolled_course.dart';

final myCoursesApiProvider =
    Provider<MyCoursesApi>((ref) => MyCoursesApi(ref.watch(dioProvider)));

final lessonVideoApiProvider =
    Provider<LessonVideoApi>((ref) => LessonVideoApi(ref.watch(dioProvider)));

final lessonProgressApiProvider =
    Provider<LessonProgressApi>((ref) => LessonProgressApi(ref.watch(dioProvider)));

/// The signed-in user's enrolled courses with progress — invalidated after
/// login and after a successful purchase so newly enrolled courses show up
/// without a full app restart.
final myCoursesProvider = FutureProvider<List<EnrolledCourse>>(
  (ref) => ref.watch(myCoursesApiProvider).fetchMyCourses(),
);
