import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/course_lesson_progress_api.dart';
import '../data/enrollments_api.dart';
import '../data/student_course_progress_api.dart';
import '../models/course_progress_summary.dart';
import '../models/lesson_progress_record.dart';
import '../models/student_enrollment.dart';

/// Not wired into any screen yet — the backend resolver it calls currently
/// rejects valid tokens (see [StudentEnrollment]'s doc comment). Available
/// to use once that's fixed on the backend.
final studentEnrollmentsProvider = FutureProvider<List<StudentEnrollment>>(
  (ref) => EnrollmentsApi.fetchAll(),
);

/// Not wired into any screen yet — the backend resolver throws for any
/// course with no progress record yet (see [CourseProgressSummary]'s doc
/// comment). Available to use once that's fixed on the backend; My Learning
/// already shows this same data today via the REST `/my-courses` response,
/// which doesn't hit that bug.
final studentCourseProgressProvider = FutureProvider.family<CourseProgressSummary, String>(
  (ref, courseId) => StudentCourseProgressApi.fetch(courseId),
);

/// Not wired into any screen yet — confirmed via direct testing that this
/// always returns an empty list regardless of real lesson-progress records
/// existing for the course (see [LessonProgressRecord]'s doc comment).
/// Available to use once that's fixed on the backend; My Learning's
/// curriculum checkmarks already come from `/my-courses` today.
final courseLessonProgressProvider = FutureProvider.family<List<LessonProgressRecord>, String>(
  (ref, courseId) => CourseLessonProgressApi.fetch(courseId),
);
