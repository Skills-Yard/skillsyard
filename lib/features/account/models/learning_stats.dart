import '../../my_learning/models/enrolled_course.dart';
import '../../my_learning/models/learning_activity.dart';

/// A course and how far the user is in it, 0 to 100.
typedef CourseProgress = ({String title, double percent});

/// What the Learning Stats page shows.
class LearningStats {
  const LearningStats({
    required this.lessons,
    required this.time,
    required this.streak,
    required this.percent,
    required this.completed,
    required this.inProgress,
    required this.notStarted,
    required this.week,
    required this.today,
    required this.courses,
  });

  factory LearningStats.of(List<EnrolledCourse> courses, LearningActivity activity, DateTime now) {
    final done = courses.fold(0, (sum, c) => sum + c.lessonsCompleted);
    final total = courses.fold(0, (sum, c) => sum + c.totalLessons);
    final completed = courses.where((c) => c.isCompleted).length;
    final started = courses
        .where((c) => !c.isCompleted && (c.completionPercentage > 0 || c.lessonsCompleted > 0))
        .length;
    return LearningStats(
      lessons: done,
      time: activity.total,
      streak: activity.streak(now),
      percent: total == 0 ? 0 : (done / total * 100).clamp(0, 100).toDouble(),
      completed: completed,
      inProgress: started,
      notStarted: courses.length - completed - started,
      week: activity.week(now),
      today: now.weekday - 1,
      courses: [
        for (final c in courses)
          (title: c.course.title, percent: c.completionPercentage.clamp(0, 100).toDouble()),
      ],
    );
  }

  /// Lessons finished, in all courses.
  final int lessons;
  final Duration time;

  /// Days in a row.
  final int streak;

  /// Lessons finished out of all there are, 0 to 100.
  final double percent;

  // Courses.
  final int completed;
  final int inProgress;
  final int notStarted;

  /// This week's seconds, Monday first, and which of them is [today].
  final List<int> week;
  final int today;
  final List<CourseProgress> courses;

  /// "12.5 hrs", or minutes when it is less than an hour.
  String get timeText {
    if (time.inMinutes < 60) return '${time.inMinutes} min';
    final hours = (time.inMinutes / 60).toStringAsFixed(1);
    final short = hours.endsWith('.0') ? hours.substring(0, hours.length - 2) : hours;
    return short == '1' ? '1 hr' : '$short hrs';
  }
}

/// The design's values, for a visitor who isn't signed in.
const sampleStats = LearningStats(
  lessons: 24,
  time: Duration(hours: 12, minutes: 30),
  streak: 28,
  percent: 60,
  completed: 25,
  inProgress: 12,
  notStarted: 4,
  week: [62, 84, 91, 73, 50, 69, 104],
  today: 2,
  courses: [
    (title: 'Python', percent: 50),
    (title: 'Data Skills', percent: 50),
    (title: 'Web Development', percent: 50),
  ],
);
