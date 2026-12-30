import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../../core/theme/design_text.dart';
import '../../../../core/utils/responsive.dart';
import '../../../../core/widgets/tappable.dart';
import '../../../my_learning/models/course_lesson.dart';
import 'section_parts.dart';

/// "Learning Roadmap": the course's milestones, two at a time.
class CourseRoadmap extends StatefulWidget {
  const CourseRoadmap({super.key, required this.milestones, required this.onOpen});

  final List<CourseMilestone> milestones;

  /// Opens one milestone's lessons.
  final ValueChanged<int> onOpen;

  @override
  State<CourseRoadmap> createState() => _CourseRoadmapState();
}

class _CourseRoadmapState extends State<CourseRoadmap> {
  static const _perPage = 2;

  int _page = 0;

  int get _pages => (widget.milestones.length + _perPage - 1) ~/ _perPage;

  @override
  Widget build(BuildContext context) {
    final s = context.scale;
    final total = widget.milestones.length;
    final page = math.min(_page, _pages - 1);
    final first = page * _perPage;
    final last = math.min(first + _perPage, total);

    return CourseSection(
      title: 'Learning Roadmap',
      child: Container(
        padding: EdgeInsets.fromLTRB(s(16), s(16), s(16), s(24)),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(s(24)),
          gradient: const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFFE6F4EE), Color(0xFFF7FBF9)],
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        last - first == 1
                            ? 'Milestone $last of $total'
                            : 'Milestones ${first + 1}–$last of $total',
                        style: poppins(
                          context,
                          14,
                          FontWeight.w500,
                          color: const Color(0xFF374151),
                        ),
                      ),
                      SizedBox(height: s(6)),
                      Row(
                        children: [
                          for (var i = 0; i < _pages; i++)
                            Expanded(
                              child: Container(
                                margin: EdgeInsets.only(right: i == _pages - 1 ? 0 : s(6)),
                                height: s(5.5),
                                decoration: BoxDecoration(
                                  color: i <= page
                                      ? const Color(0xFF27B07D)
                                      : const Color(0xFFC2E8D9),
                                  borderRadius: BorderRadius.circular(s(6)),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
                SizedBox(width: s(12)),
                _Arrow(
                  icon: Icons.chevron_left_rounded,
                  label: 'Previous milestones',
                  onTap: page > 0 ? () => setState(() => _page = page - 1) : null,
                ),
                SizedBox(width: s(11)),
                _Arrow(
                  icon: Icons.chevron_right_rounded,
                  label: 'Next milestones',
                  onTap: page < _pages - 1 ? () => setState(() => _page = page + 1) : null,
                ),
              ],
            ),
            AnimatedSize(
              duration: const Duration(milliseconds: 220),
              curve: Curves.easeOutCubic,
              alignment: Alignment.topCenter,
              clipBehavior: Clip.none,
              child: Column(
                children: [
                  for (var i = first; i < last; i++)
                    Padding(
                      padding: EdgeInsets.only(top: s(i == first ? 24 : 28)),
                      child: _MilestoneCard(
                        number: i + 1,
                        milestone: widget.milestones[i],
                        onTap: () => widget.onOpen(i),
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Arrow extends StatelessWidget {
  const _Arrow({required this.icon, required this.label, this.onTap});

  final IconData icon;
  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final s = context.scale;
    final enabled = onTap != null;
    return Tappable(
      onTap: onTap,
      label: label,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        width: s(44),
        height: s(44),
        decoration: BoxDecoration(
          color: enabled ? const Color(0xFF27B07D) : const Color(0xFFE4E6EA),
          shape: BoxShape.circle,
          boxShadow: [
            if (enabled)
              BoxShadow(color: const Color(0x3327B07D), blurRadius: s(8), offset: Offset(0, s(3))),
          ],
        ),
        child: Icon(icon, size: s(24), color: enabled ? Colors.white : const Color(0xFFB7BCC4)),
      ),
    );
  }
}

class _MilestoneCard extends StatelessWidget {
  const _MilestoneCard({required this.number, required this.milestone, required this.onTap});

  final int number;
  final CourseMilestone milestone;
  final VoidCallback onTap;

  /// Strong, then its light tint.
  static const _colors = [
    (Color(0xFF8B5CF6), Color(0xFFF3EFFF)),
    (Color(0xFF3B82F6), Color(0xFFEBF3FF)),
    (Color(0xFF10B981), Color(0xFFE8F9F2)),
    (Color(0xFFF59E0B), Color(0xFFFFF6E5)),
    (Color(0xFFEC4899), Color(0xFFFDEFF6)),
  ];

  @override
  Widget build(BuildContext context) {
    final s = context.scale;
    final (strong, tint) = _colors[(number - 1) % _colors.length];
    final lessons = [for (final module in milestone.modules) ...module.lessons];
    int count(bool Function(LessonType) test) => lessons.where((l) => test(l.type)).length;
    final videos = count((t) => t == LessonType.video);
    final quizzes = count((t) => t == LessonType.quiz || t == LessonType.codingQuiz);
    final modules = milestone.modules.length;

    return Tappable(
      onTap: onTap,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Container(
            padding: EdgeInsets.fromLTRB(s(20), s(27), s(20), s(20)),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(s(16)),
              gradient: LinearGradient(colors: [tint, Colors.white], stops: const [0, 0.6]),
              boxShadow: [
                BoxShadow(
                  color: const Color(0x14000000),
                  blurRadius: s(12),
                  offset: Offset(0, s(4)),
                ),
              ],
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        milestone.title,
                        style: poppins(context, 16, FontWeight.w500, height: 1.38),
                      ),
                      SizedBox(height: s(12)),
                      Wrap(
                        spacing: s(8),
                        runSpacing: s(8),
                        children: [
                          _Chip(
                            '$modules Module${modules == 1 ? '' : 's'}',
                            background: const Color(0xFFF3F4F6),
                            color: const Color(0xFF4B5563),
                          ),
                          if (videos > 0)
                            _Chip(
                              '$videos Video${videos == 1 ? '' : 's'}',
                              icon: Icons.play_circle_outline_rounded,
                              background: const Color(0xFFECFDF5),
                              border: const Color(0xFFA7F3D0),
                              color: const Color(0xFF059669),
                            ),
                          if (quizzes > 0)
                            _Chip(
                              '$quizzes Quiz${quizzes == 1 ? '' : 'zes'}',
                              icon: Icons.help_outline_rounded,
                              background: const Color(0xFFFFFBEB),
                              border: const Color(0xFFFDE68A),
                              color: const Color(0xFFD97706),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
                SizedBox(width: s(8)),
                Container(
                  width: s(40),
                  height: s(40),
                  decoration: BoxDecoration(color: tint, shape: BoxShape.circle),
                  child: Icon(Icons.chevron_right_rounded, color: strong, size: s(22)),
                ),
              ],
            ),
          ),
          Positioned(
            left: s(16),
            top: -s(14),
            child: Container(
              padding: EdgeInsets.symmetric(horizontal: s(16), vertical: s(4)),
              decoration: BoxDecoration(
                color: strong,
                borderRadius: BorderRadius.circular(s(10)),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0x1F000000),
                    blurRadius: s(6),
                    offset: Offset(0, s(2)),
                  ),
                ],
              ),
              child: Text(
                'Milestone - $number',
                style: poppins(context, 14, FontWeight.w500, color: Colors.white),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip(this.label, {required this.background, required this.color, this.icon, this.border});

  final String label;
  final Color background;
  final Color color;
  final IconData? icon;
  final Color? border;

  @override
  Widget build(BuildContext context) {
    final s = context.scale;
    return Container(
      padding: EdgeInsets.symmetric(horizontal: s(10), vertical: s(3.5)),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(s(20)),
        border: Border.all(color: border ?? background),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[Icon(icon, size: s(13), color: color), SizedBox(width: s(3))],
          Text(label, style: poppins(context, 12, FontWeight.w500, color: color)),
        ],
      ),
    );
  }
}
