/// On which days the user learned, and for how long.
class LearningActivity {
  const LearningActivity({this.days = const {}, this.watched = const {}});

  /// Every day with any learning on it, at midnight.
  final Set<DateTime> days;

  /// Seconds of lessons watched, by day.
  final Map<DateTime, int> watched;

  static DateTime dayOf(DateTime time) => DateTime(time.year, time.month, time.day);

  /// Both put together. A day known to both counts once, with its longer time.
  LearningActivity merge(LearningActivity other) => LearningActivity(
    days: {...days, ...other.days},
    watched: {
      for (final day in {...watched.keys, ...other.watched.keys})
        day: switch ((watched[day] ?? 0, other.watched[day] ?? 0)) {
          (final a, final b) => a > b ? a : b,
        },
    },
  );

  Duration get total => Duration(seconds: watched.values.fold(0, (sum, s) => sum + s));

  /// Days in a row with learning, up to [today]. Until the user has learned
  /// today, yesterday's row still stands.
  int streak(DateTime today) {
    var day = dayOf(today);
    DateTime before(DateTime d) => DateTime(d.year, d.month, d.day - 1);
    if (!days.contains(day)) day = before(day);
    var count = 0;
    while (days.contains(day)) {
      count++;
      day = before(day);
    }
    return count;
  }

  /// Seconds watched on each day of [today]'s week, Monday first.
  List<int> week(DateTime today) => [
    for (var i = 1; i <= 7; i++)
      watched[DateTime(today.year, today.month, today.day - today.weekday + i)] ?? 0,
  ];
}
