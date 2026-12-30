import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../../core/theme/design_text.dart';
import '../../../../core/utils/responsive.dart';
import '../../../../core/widgets/tappable.dart';
import '../../data/course_showcase.dart';
import 'section_parts.dart';

const _green = Color(0xFF27B07D);
const _border = Color(0xFFE5E7EB);
const _body = Color(0xFF4B5563);

/// "Course Features": a drop-down of the features, and the chosen one's card.
class CourseFeatures extends StatefulWidget {
  const CourseFeatures({super.key, required this.features});

  final List<CourseFeature> features;

  @override
  State<CourseFeatures> createState() => _CourseFeaturesState();
}

class _CourseFeaturesState extends State<CourseFeatures> {
  int _selected = 0;
  bool _open = false;

  void _select(int index) => setState(() {
    _selected = index;
    _open = false;
  });

  @override
  Widget build(BuildContext context) {
    final s = context.scale;
    final index = math.min(_selected, widget.features.length - 1);
    return CourseSection(
      title: 'Course Features',
      gap: 18,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            clipBehavior: Clip.antiAlias,
            decoration: BoxDecoration(
              color: const Color(0xFFF4FBF8),
              borderRadius: BorderRadius.circular(s(12)),
              border: Border.all(color: const Color(0xFFCDEBDF), width: s(3)),
            ),
            child: AnimatedSize(
              duration: const Duration(milliseconds: 200),
              curve: Curves.easeOutCubic,
              alignment: Alignment.topCenter,
              child: Column(
                children: [
                  _Option(
                    index: index,
                    title: widget.features[index].title,
                    selected: true,
                    onTap: () => setState(() => _open = !_open),
                    trailing: AnimatedRotation(
                      turns: _open ? 0.5 : 0,
                      duration: const Duration(milliseconds: 200),
                      child: Icon(
                        Icons.keyboard_arrow_down_rounded,
                        size: s(20),
                        color: const Color(0xFF98D9C1),
                      ),
                    ),
                  ),
                  if (_open)
                    for (var i = 0; i < widget.features.length; i++)
                      if (i != index)
                        _Option(
                          index: i,
                          title: widget.features[i].title,
                          selected: false,
                          onTap: () => _select(i),
                        ),
                ],
              ),
            ),
          ),
          SizedBox(height: s(22)),
          AnimatedSize(
            duration: const Duration(milliseconds: 220),
            curve: Curves.easeOutCubic,
            alignment: Alignment.topCenter,
            child: _FeatureCard(
              feature: widget.features[index],
              index: index,
              count: widget.features.length,
              onSelect: _select,
            ),
          ),
        ],
      ),
    );
  }
}

class _Option extends StatelessWidget {
  const _Option({
    required this.index,
    required this.title,
    required this.selected,
    required this.onTap,
    this.trailing,
  });

  final int index;
  final String title;
  final bool selected;
  final VoidCallback onTap;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final s = context.scale;
    return Tappable(
      onTap: onTap,
      child: Padding(
        padding: EdgeInsets.fromLTRB(s(10), s(8), s(10), s(8)),
        child: Row(
          children: [
            Container(
              width: s(21),
              height: s(21),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: selected ? _green : const Color(0xFFCDEBDF),
                shape: BoxShape.circle,
              ),
              child: Text(
                '${index + 1}'.padLeft(2, '0'),
                textScaler: TextScaler.noScaling,
                style: poppins(
                  context,
                  10.5,
                  FontWeight.w600,
                  color: selected ? Colors.white : _green,
                  height: 1,
                ),
              ),
            ),
            SizedBox(width: s(8)),
            Expanded(
              child: Text(
                title,
                style: poppins(
                  context,
                  14,
                  selected ? FontWeight.w600 : FontWeight.w500,
                  color: selected ? _green : _body,
                ),
              ),
            ),
            ?trailing,
          ],
        ),
      ),
    );
  }
}

class _FeatureCard extends StatelessWidget {
  const _FeatureCard({
    required this.feature,
    required this.index,
    required this.count,
    required this.onSelect,
  });

  final CourseFeature feature;
  final int index;
  final int count;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) {
    final s = context.scale;
    String pad(int n) => '$n'.padLeft(2, '0');
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(s(16)),
        boxShadow: [
          BoxShadow(color: const Color(0x0F000000), blurRadius: s(4), offset: Offset(0, s(1))),
        ],
      ),
      foregroundDecoration: BoxDecoration(
        borderRadius: BorderRadius.circular(s(16)),
        border: Border.all(color: _border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(height: s(4), color: _green),
          Padding(
            padding: EdgeInsets.fromLTRB(s(16), s(15), s(16), s(6)),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        'FEATURE ${pad(index + 1)} OF ${pad(count)}',
                        style: poppins(
                          context,
                          10.5,
                          FontWeight.w600,
                          color: const Color(0xFF63C6A1),
                          letterSpacing: 0.6,
                        ),
                      ),
                    ),
                    for (var i = 0; i < count; i++)
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 180),
                        margin: EdgeInsets.only(left: s(3)),
                        width: s(i == index ? 23 : 5),
                        height: s(5),
                        decoration: BoxDecoration(
                          color: i == index ? _green : _border,
                          borderRadius: BorderRadius.circular(s(5)),
                        ),
                      ),
                  ],
                ),
                SizedBox(height: s(3)),
                Text(feature.title, style: poppins(context, 16.5, FontWeight.w500)),
                SizedBox(height: s(18)),
                const Divider(height: 1, thickness: 1, color: Color(0xFFF3F4F6)),
                SizedBox(height: s(20)),
                Text(
                  feature.description,
                  style: poppins(context, 14, FontWeight.w400, color: _body, height: 1.45),
                ),
                SizedBox(height: s(18)),
                for (var i = 0; i < feature.points.length; i++)
                  Padding(
                    padding: EdgeInsets.only(top: i == 0 ? 0 : s(10)),
                    child: _Point(number: i + 1, text: feature.points[i]),
                  ),
                SizedBox(height: s(12)),
                Row(
                  children: [
                    Expanded(
                      child: Align(
                        alignment: Alignment.centerLeft,
                        child: _Step(
                          label: 'Previous',
                          back: true,
                          onTap: index > 0 ? () => onSelect(index - 1) : null,
                        ),
                      ),
                    ),
                    Text(
                      '${index + 1} / $count',
                      style: poppins(context, 13, FontWeight.w500, color: const Color(0xFF9CA3AF)),
                    ),
                    Expanded(
                      child: Align(
                        alignment: Alignment.centerRight,
                        child: _Step(
                          label: 'Next',
                          onTap: index < count - 1 ? () => onSelect(index + 1) : null,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Point extends StatelessWidget {
  const _Point({required this.number, required this.text});

  final int number;
  final String text;

  @override
  Widget build(BuildContext context) {
    final s = context.scale;
    return Container(
      padding: EdgeInsets.all(s(14)),
      decoration: BoxDecoration(
        color: const Color(0xFFF9FAFB),
        borderRadius: BorderRadius.circular(s(12)),
        border: Border.all(color: const Color(0xFFF3F4F6)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: s(20),
            height: s(20),
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: const Color(0xFFE4F3EE),
              shape: BoxShape.circle,
              border: Border.all(color: const Color(0xFFB9E4D2)),
            ),
            child: Text(
              '$number',
              textScaler: TextScaler.noScaling,
              style: poppins(context, 10, FontWeight.w600, color: _green, height: 1),
            ),
          ),
          SizedBox(width: s(12)),
          Expanded(
            child: Text(
              text,
              style: poppins(context, 13.5, FontWeight.w400, color: _body, height: 1.48),
            ),
          ),
        ],
      ),
    );
  }
}

class _Step extends StatelessWidget {
  const _Step({required this.label, this.onTap, this.back = false});

  final String label;
  final VoidCallback? onTap;
  final bool back;

  @override
  Widget build(BuildContext context) {
    final s = context.scale;
    final color = onTap == null ? const Color(0xFFD1D5DB) : const Color(0xFF6B7280);
    final icon = Icon(
      back ? Icons.chevron_left_rounded : Icons.chevron_right_rounded,
      size: s(18),
      color: color,
    );
    return Tappable(
      onTap: onTap,
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: s(12)),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (back) icon,
            Text(label, style: poppins(context, 13, FontWeight.w500, color: color)),
            if (!back) icon,
          ],
        ),
      ),
    );
  }
}
