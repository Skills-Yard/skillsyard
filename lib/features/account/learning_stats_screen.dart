import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/network/api_exception.dart';
import '../../core/theme/design_text.dart';
import '../../core/utils/responsive.dart';
import '../course_detail/widgets/design/section_parts.dart';
import '../home/home_images.dart';
import '../my_learning/provider/my_courses_provider.dart';
import 'models/learning_stats.dart';
import 'profile_images.dart';
import 'provider/learning_stats_provider.dart';
import 'widgets/sky_page.dart';

const _track = Color(0xFFE7ECF5);
const _green = Color(0xFF4CD79A);
const _deepGreen = Color(0xFF0D643E);

/// The user's lessons, time and progress in numbers.
class LearningStatsScreen extends ConsumerWidget {
  const LearningStatsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final stats = ref.watch(learningStatsProvider);
    return SkyPage(
      title: 'Learning Stats',
      child: stats.when(
        // Trying again shows the spinner.
        skipLoadingOnReload: !stats.hasError,
        data: (stats) => _Stats(stats),
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => PageLoadError(
          message: error is ApiException ? error.message : "Your stats couldn't be loaded.",
          onRetry: () => ref.invalidate(myCoursesProvider),
        ),
      ),
    );
  }
}

class _Stats extends StatelessWidget {
  const _Stats(this.stats);

  final LearningStats stats;

  @override
  Widget build(BuildContext context) {
    final s = context.scale;
    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(
        s(16),
        s(39),
        s(16),
        s(24) + MediaQuery.paddingOf(context).bottom,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            spacing: s(6),
            children: [
              _Tile(
                value: '${stats.lessons}',
                label: 'Lessons',
                icon: const DesignIcon(ProfileImages.statLessons, width: 44),
                light: const Color(0xFFD4E3FB),
                dark: const Color(0xFFBAD8FC),
              ),
              _Tile(
                value: stats.timeText,
                label: 'Learning Time',
                icon: const DesignIcon(ProfileImages.statTime, width: 43, height: 45),
                light: const Color(0xFFEAD8FF),
                dark: const Color(0xFFE0C8FD),
              ),
              _Tile(
                value: '${stats.streak}',
                label: 'Day Streak',
                icon: const DesignIcon(ProfileImages.statFire, width: 38, height: 43),
                light: const Color(0xFFFCEBE2),
                dark: const Color(0xFFFDDECA),
              ),
            ],
          ),
          SizedBox(height: s(28)),
          _Card(title: 'Progress Overview', child: _Overview(stats)),
          SizedBox(height: s(18)),
          _Card(
            title: 'Learning Activity',
            child: _WeekChart(week: stats.week, today: stats.today),
          ),
          SizedBox(height: s(28)),
          _Card(title: 'Learning Activity', child: _Courses(stats.courses)),
        ],
      ),
    );
  }
}

/// A number and its picture on two shades of one colour.
class _Tile extends StatelessWidget {
  const _Tile({
    required this.value,
    required this.label,
    required this.icon,
    required this.light,
    required this.dark,
  });

  final String value;
  final String label;
  final Widget icon;
  final Color light;
  final Color dark;

  @override
  Widget build(BuildContext context) {
    final s = context.scale;
    Widget line(String text, double size, FontWeight weight, Color color) => FittedBox(
      fit: BoxFit.scaleDown,
      child: Text(text, style: spartan(context, size, weight, color: color)),
    );
    return Expanded(
      child: MergeSemantics(
        child: ClipRRect(
          borderRadius: BorderRadius.circular(s(16)),
          child: CustomPaint(
            painter: _WavePainter(light, dark),
            child: Container(
              constraints: BoxConstraints(minHeight: s(115)),
              padding: EdgeInsets.fromLTRB(s(4), s(16), s(4), s(13)),
              child: Column(
                children: [
                  line(value, 16, FontWeight.w600, DesignColors.ink),
                  SizedBox(height: s(4)),
                  line(label, 14, FontWeight.w500, DesignColors.muted),
                  SizedBox(height: s(6)),
                  SizedBox(
                    height: s(46),
                    child: Center(child: icon),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The darker shade under a wave that rises to the right.
class _WavePainter extends CustomPainter {
  const _WavePainter(this.light, this.dark);

  final Color light;
  final Color dark;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width / 115, h = size.height / 115;
    canvas.drawRect(Offset.zero & size, Paint()..color = light);
    canvas.drawPath(
      Path()
        ..moveTo(0, 104 * h)
        ..cubicTo(30 * w, 72 * h, 85 * w, 95 * h, 115 * w, 51 * h)
        ..lineTo(size.width, size.height)
        ..lineTo(0, size.height)
        ..close(),
      Paint()..color = dark,
    );
  }

  @override
  bool shouldRepaint(_WavePainter old) => old.light != light || old.dark != dark;
}

class _Card extends StatelessWidget {
  const _Card({required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final s = context.scale;
    return Container(
      padding: EdgeInsets.all(s(12)),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(s(12)),
        boxShadow: [BoxShadow(color: const Color(0x478FA5D6), blurRadius: s(16))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(header: true, child: Text(title, style: spartan(context, 18, FontWeight.w700))),
          child,
        ],
      ),
    );
  }
}

class _Overview extends StatelessWidget {
  const _Overview(this.stats);

  final LearningStats stats;

  @override
  Widget build(BuildContext context) {
    final s = context.scale;
    return Padding(
      padding: EdgeInsets.only(top: s(13)),
      child: Row(
        children: [
          MergeSemantics(
            child: SizedBox.square(
              dimension: s(122),
              child: CustomPaint(
                painter: _RingPainter(stats.percent / 100, s(11)),
                // Inside a ring of fixed size, so it doesn't grow with the
                // phone's text size.
                child: MediaQuery.withNoTextScaling(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        '${stats.percent.round()}%',
                        style: spartan(context, 24, FontWeight.w600),
                      ),
                      Text(
                        'Overall Progress',
                        style: spartan(context, 12, FontWeight.w500, color: DesignColors.muted),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          SizedBox(width: s(29)),
          Expanded(
            child: Column(
              spacing: s(8),
              children: [
                for (final (label, count, color) in [
                  ('Completed', stats.completed, _deepGreen),
                  ('In Progress', stats.inProgress, _green),
                  ('Not Started', stats.notStarted, _track),
                ])
                  MergeSemantics(
                    child: Row(
                      children: [
                        Container(
                          width: s(28),
                          height: s(28),
                          decoration: BoxDecoration(
                            color: color,
                            borderRadius: BorderRadius.circular(s(8)),
                          ),
                        ),
                        SizedBox(width: s(12)),
                        Expanded(child: Text(label, style: spartan(context, 14, FontWeight.w600))),
                        Text('$count', style: spartan(context, 14, FontWeight.w600)),
                      ],
                    ),
                  ),
              ],
            ),
          ),
          SizedBox(width: s(21)),
        ],
      ),
    );
  }
}

/// The ring, filled clockwise from the bottom.
class _RingPainter extends CustomPainter {
  const _RingPainter(this.value, this.stroke);

  /// 0 to 1.
  final double value;
  final double stroke;

  @override
  void paint(Canvas canvas, Size size) {
    final box = Offset.zero & size;
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke;
    canvas.drawCircle(box.center, (size.width - stroke) / 2, paint..color = _track);
    canvas.drawArc(
      box.deflate(stroke / 2),
      math.pi / 2,
      2 * math.pi * value,
      false,
      paint
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [_green, _deepGreen],
        ).createShader(box),
    );
  }

  @override
  bool shouldRepaint(_RingPainter old) => old.value != value || old.stroke != stroke;
}

/// A bar for each day of this week, as tall as the time spent on it.
class _WeekChart extends StatelessWidget {
  const _WeekChart({required this.week, required this.today});

  final List<int> week;
  final int today;

  static const _days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
  static const _names = [
    'Monday',
    'Tuesday',
    'Wednesday',
    'Thursday',
    'Friday',
    'Saturday',
    'Sunday',
  ];

  /// The taller the bar, the stronger its green; today's is the bright one.
  Color _color(int day, double share) {
    if (share == 0) return _track;
    if (day == today) return const Color(0xFF57DBAA);
    const steps = [
      (0.48, Color(0xFFE5F6F0)),
      (0.60, Color(0xFFA7DFCA)),
      (0.67, Color(0xFFA7DFCA)),
      (0.70, Color(0xFF75CDAC)),
      (0.81, Color(0xFF52C097)),
      (1.00, Color(0xFF27B07D)),
    ];
    for (var i = 1; i < steps.length; i++) {
      final ((from, a), (to, b)) = (steps[i - 1], steps[i]);
      if (share <= to) return Color.lerp(a, b, ((share - from) / (to - from)).clamp(0, 1))!;
    }
    return steps.last.$2;
  }

  @override
  Widget build(BuildContext context) {
    final s = context.scale;
    final most = week.reduce(math.max);
    return Padding(
      padding: EdgeInsets.fromLTRB(s(13), s(13), s(13), s(2)),
      child: Row(
        children: [
          for (final (i, seconds) in week.indexed)
            Expanded(
              child: Semantics(
                label: '${_names[i]}, ${(seconds / 60).round()} minutes',
                excludeSemantics: true,
                child: Column(
                  children: [
                    Container(
                      height: s(104),
                      alignment: Alignment.bottomCenter,
                      child: Container(
                        width: s(23.5),
                        // A day without learning keeps a small grey foot.
                        height: s(seconds == 0 ? 8 : math.max(12, 104 * seconds / most)),
                        decoration: BoxDecoration(
                          color: _color(i, most == 0 ? 0 : seconds / most),
                          borderRadius: BorderRadius.circular(s(8)),
                        ),
                      ),
                    ),
                    SizedBox(height: s(7)),
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(_days[i], style: spartan(context, 12, FontWeight.w600)),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// A picture for the course's subject, and the circle behind it.
(Widget, Color) _topic(String title) {
  final words = title.toLowerCase();
  bool has(List<String> any) => any.any(words.contains);
  Widget image(String path) => Builder(
    builder: (context) => Image.asset(
      path,
      width: context.scale(25),
      height: context.scale(25),
      excludeFromSemantics: true,
    ),
  );
  const python = DesignIcon(ProfileImages.topicPython, width: 19);
  const data = DesignIcon(ProfileImages.topicData, width: 21.6, height: 18);
  const web = DesignIcon(ProfileImages.topicWeb, width: 21.6, height: 18);
  const cream = Color(0xFFFFE9BF), teal = Color(0xFF95D3CB), blue = Color(0xFFC3E1FF);

  if (has(['python'])) return (python, cream);
  if (has(['marketing', 'seo'])) return (image(HomeImages.tileMarketing), const Color(0xFFD3F5E9));
  if (has(['game'])) return (image(HomeImages.zoneGame), blue);
  if (has(['design', 'ui/ux', 'graphic'])) {
    return (image(HomeImages.topicGraphic), const Color(0xFFFFE3D6));
  }
  if (has(['data', 'excel', 'power bi', 'sql', 'analy', 'statistic'])) return (data, teal);
  return (web, blue);
}

class _Courses extends StatelessWidget {
  const _Courses(this.courses);

  final List<CourseProgress> courses;

  @override
  Widget build(BuildContext context) {
    final s = context.scale;
    if (courses.isEmpty) {
      return Padding(
        padding: EdgeInsets.symmetric(vertical: s(14)),
        child: Text(
          'Your courses and how far you are in them will be here.',
          style: spartan(context, 14, FontWeight.w500, color: DesignColors.muted, height: 1.2),
        ),
      );
    }
    return Padding(
      padding: EdgeInsets.only(top: s(9), right: s(14)),
      child: Column(
        spacing: s(12),
        children: [for (final course in courses) _row(context, course)],
      ),
    );
  }

  Widget _row(BuildContext context, CourseProgress course) {
    final s = context.scale;
    final (icon, color) = _topic(course.title);
    return MergeSemantics(
      child: Row(
        children: [
          Container(
            width: s(36),
            height: s(36),
            alignment: Alignment.center,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
            child: icon,
          ),
          SizedBox(width: s(8)),
          Expanded(
            child: Column(
              children: [
                SizedBox(height: s(4)),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        course.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: spartan(context, 14, FontWeight.w600),
                      ),
                    ),
                    SizedBox(width: s(8)),
                    Text(
                      '${course.percent.round()}%',
                      style: spartan(context, 14, FontWeight.w600),
                    ),
                  ],
                ),
                SizedBox(height: s(8)),
                Container(
                  height: s(8),
                  alignment: Alignment.centerLeft,
                  decoration: BoxDecoration(
                    color: _track,
                    borderRadius: BorderRadius.circular(s(4)),
                  ),
                  child: FractionallySizedBox(
                    widthFactor: course.percent / 100,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(colors: [_deepGreen, _green]),
                        borderRadius: BorderRadius.circular(s(4)),
                      ),
                      child: const SizedBox.expand(),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
