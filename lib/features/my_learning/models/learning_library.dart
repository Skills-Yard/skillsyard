import 'enrolled_course.dart';

/// What the Learnings tab shows.
class LearningLibrary {
  const LearningLibrary({required this.current, required this.courses});

  LearningLibrary.of(this.courses) : current = courses.where((c) => !c.isCompleted).firstOrNull;

  /// The course under "Continue Learning"; null when none is in progress.
  final EnrolledCourse? current;
  final List<EnrolledCourse> courses;

  List<EnrolledCourse> get inProgress => [
    for (final c in courses)
      if (!c.isCompleted) c,
  ];

  List<EnrolledCourse> get completed => [
    for (final c in courses)
      if (c.isCompleted) c,
  ];
}
