import 'package:flutter/material.dart';

import '../../../../core/theme/design_text.dart';
import '../../../../core/utils/responsive.dart';
import '../../../../core/widgets/app_image.dart';
import '../../../../core/widgets/equal_height.dart';
import '../../../../core/widgets/tappable.dart';
import '../../models/remote_course_detail.dart';
import 'course_assets.dart';
import 'section_parts.dart';

/// "Tools": the logos in a strip that scrolls sideways.
class CourseTools extends StatelessWidget {
  const CourseTools({super.key, required this.tools});

  final List<CourseTool> tools;

  @override
  Widget build(BuildContext context) {
    final s = context.scale;
    return CourseSection(
      title: 'Tools',
      gap: 12,
      child: Container(
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(s(22))),
        foregroundDecoration: BoxDecoration(
          borderRadius: BorderRadius.circular(s(22)),
          border: Border.all(color: const Color(0xFFE5E7EB)),
        ),
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: EdgeInsets.symmetric(vertical: s(12), horizontal: s(4)),
          child: RepaintBoundary(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (final (i, tool) in tools.indexed) ...[
                  if (i > 0) Container(width: 1, height: s(72), color: const Color(0xFFE5E7EB)),
                  SizedBox(
                    width: s(92),
                    child: Column(
                      children: [
                        AppImage(
                          tool.image,
                          width: s(46),
                          height: s(46),
                          fit: BoxFit.contain,
                          cacheWidth: s(46 * MediaQuery.devicePixelRatioOf(context)).round(),
                        ),
                        SizedBox(height: s(8)),
                        Padding(
                          padding: EdgeInsets.symmetric(horizontal: s(5)),
                          child: _ToolName(tool.name),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// A tool's name on one line, or on two or three smaller ones when it is long. What the
/// name says in brackets, as in "GCC (GNU Compiler Collection)", is left out.
class _ToolName extends StatelessWidget {
  const _ToolName(this.name);

  final String name;

  @override
  Widget build(BuildContext context) {
    final short = name.replaceAll(RegExp(r'\s*\([^)]*\)'), '').trim();
    final long = short.length > 10;
    final text = Text(
      short,
      semanticsLabel: name,
      textAlign: TextAlign.center,
      maxLines: long ? 3 : 1,
      overflow: TextOverflow.ellipsis,
      style: poppins(context, long ? 11 : 14, FontWeight.w400, color: const Color(0xFF6B7280)),
    );
    return long ? text : FittedBox(fit: BoxFit.scaleDown, child: text);
  }
}

typedef _Support = ({String image, String title, String text});

const List<_Support> _supports = [
  (
    image: CourseAssets.placementInternship,
    title: 'Internships',
    text: 'Real-world experience with industry-relevant projects and teams.',
  ),
  (
    image: CourseAssets.placementResume,
    title: 'Resume Review',
    text: 'Get personalized feedback to make your resume stand out.',
  ),
  (
    image: CourseAssets.placementMock,
    title: 'Mock Interviews',
    text: 'Practice interviews with industry professionals to build confidence.',
  ),
  (
    image: CourseAssets.placementJobBoard,
    title: 'Interview Referrals',
    text: 'Direct referrals to hiring partners and top companies.',
  ),
  (
    image: CourseAssets.placementFreelance,
    title: 'Freelance Support',
    text: 'Guidance and opportunities to land freelance tech projects.',
  ),
  (
    image: CourseAssets.placementJobBoard,
    title: 'Job Board Access',
    text: 'Monthly curated job listings tailored to your skill set.',
  ),
  (
    image: CourseAssets.placementMentorship,
    title: 'Career Mentorship',
    text: '1-on-1 sessions with mentors to guide your career path.',
  ),
  (
    image: CourseAssets.placementBootcamp,
    title: 'Prep Bootcamps',
    text: 'Intensive training to get you interview- and job-ready fast.',
  ),
];

/// "Placement Support": the first four kinds of help. Each opens the list of
/// all eight.
class PlacementSupport extends StatelessWidget {
  const PlacementSupport({super.key});

  @override
  Widget build(BuildContext context) {
    final s = context.scale;
    return CourseSection(
      title: 'Placement Support',
      gap: 19,
      child: Column(
        children: [
          for (var row = 0; row < 2; row++) ...[
            if (row > 0) SizedBox(height: s(8)),
            EqualHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(child: _SupportCard(row * 2)),
                  SizedBox(width: s(6)),
                  Expanded(child: _SupportCard(row * 2 + 1)),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _SupportCard extends StatelessWidget {
  const _SupportCard(this.index);

  final int index;

  @override
  Widget build(BuildContext context) {
    final s = context.scale;
    final support = _supports[index];
    return Tappable(
      onTap: () => _showAll(context),
      child: Container(
        constraints: BoxConstraints(minHeight: s(114)),
        padding: EdgeInsets.fromLTRB(s(11), s(10), s(11), s(10)),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(s(10)),
          border: Border.all(color: const Color(0xFFD1FAE5)),
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFFEFFDF7), Colors.white],
          ),
        ),
        child: Stack(
          children: [
            Positioned(
              right: 0,
              top: -s(2),
              child: Text(
                '0${index + 1}',
                textScaler: TextScaler.noScaling,
                style: poppins(
                  context,
                  22,
                  FontWeight.w600,
                  color: const Color(0xFFBEF7DD),
                  height: 1,
                ),
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    _SupportIcon(support.image, 27),
                    SizedBox(width: s(7)),
                    Expanded(
                      child: Text(
                        support.title,
                        style: poppins(context, 11, FontWeight.w500, height: 1.2),
                      ),
                    ),
                    SizedBox(width: s(24)),
                  ],
                ),
                SizedBox(height: s(8)),
                Expanded(
                  child: Text(
                    support.text,
                    style: poppins(context, 9.5, FontWeight.w400, color: const Color(0xFF6B7280)),
                  ),
                ),
                SizedBox(height: s(5)),
                Row(
                  children: [
                    Expanded(
                      child: Container(height: s(1.2), color: const Color(0xFFA7F3D0)),
                    ),
                    SizedBox(width: s(4)),
                    Container(
                      width: s(16),
                      height: s(16),
                      decoration: const BoxDecoration(
                        color: Color(0xFF10B981),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(Icons.arrow_forward_rounded, color: Colors.white, size: s(10)),
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _showAll(BuildContext context) => showModalBottomSheet<void>(
    context: context,
    backgroundColor: Colors.white,
    isScrollControlled: true,
    showDragHandle: true,
    useSafeArea: true,
    builder: (context) {
      final s = context.scale;
      return SafeArea(
        child: ListView(
          shrinkWrap: true,
          padding: EdgeInsets.fromLTRB(s(20), 0, s(20), s(20)),
          children: [
            Text('Placement Support', style: spartan(context, 24, FontWeight.w700)),
            for (final support in _supports)
              Padding(
                padding: EdgeInsets.only(top: s(18)),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _SupportIcon(support.image, 42),
                    SizedBox(width: s(12)),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(support.title, style: poppins(context, 15, FontWeight.w500)),
                          Text(
                            support.text,
                            style: poppins(
                              context,
                              13,
                              FontWeight.w400,
                              color: const Color(0xFF6B7280),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      );
    },
  );
}

class _SupportIcon extends StatelessWidget {
  const _SupportIcon(this.image, this.size);

  final String image;
  final double size;

  @override
  Widget build(BuildContext context) {
    final s = context.scale;
    return Container(
      width: s(size),
      height: s(size),
      padding: EdgeInsets.all(s(size * 0.17)),
      decoration: BoxDecoration(
        color: const Color(0xFFD1FAE5),
        borderRadius: BorderRadius.circular(s(size * 0.24)),
      ),
      child: Image.asset(image, excludeFromSemantics: true),
    );
  }
}

/// The second "Placement Support" section: six pictures, two to a row.
class SupportPictures extends StatelessWidget {
  const SupportPictures({super.key});

  static const _labels = [
    'Live doubt support',
    'Resume and career profile',
    'Recorded lessons',
    'Assignments and tests',
    'Coding practice',
    'Certificate',
  ];

  @override
  Widget build(BuildContext context) {
    final s = context.scale;
    Widget picture(int i) => Image.asset(
      CourseAssets.support(i + 1),
      width: s(98),
      height: s(93),
      semanticLabel: _labels[i],
    );
    return CourseSection(
      title: 'Placement Support',
      gap: 12,
      child: Column(
        children: [
          for (var i = 0; i < 6; i += 2)
            Padding(
              padding: EdgeInsets.only(top: i == 0 ? 0 : s(11)),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  picture(i),
                  SizedBox(width: s(62)),
                  picture(i + 1),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

/// "Boost Your Profile with SkillsYard Certification".
class CertificationBanner extends StatelessWidget {
  const CertificationBanner({super.key});

  static const _points = [
    (
      CourseAssets.certProve,
      'Prove your skills',
      'Earn a certificate that validates\nyour expertise.',
    ),
    (
      CourseAssets.certExams,
      'Industry-Ready Exams',
      'Test real-world skills with\nindustry-focused exams.',
    ),
    (
      CourseAssets.certSkip,
      'Skip What You Know',
      'Already confident? Skip ahead\nand get certified faster.',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final s = context.scale;
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: s(16)),
      child: Container(
        height: s(262),
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(s(16)),
          color: Colors.black,
          gradient: const RadialGradient(
            center: Alignment(0.13, 1.63),
            radius: 1,
            transform: _GlowTransform(),
            stops: [0, 0.147, 0.293, 0.509, 0.632, 0.754, 0.877, 1],
            colors: [
              Color(0xFF008A59),
              Color(0xFF117756),
              Color(0xFF226454),
              Color(0xFF1F3D3F),
              Color(0xFF162A2C),
              Color(0xFF0C1718),
              Color(0xFF060B0C),
              Colors.black,
            ],
          ),
        ),
        child: Stack(
          children: [
            Positioned(
              right: 0,
              bottom: 0,
              child: Image.asset(
                CourseAssets.certified,
                width: s(187),
                height: s(189),
                excludeFromSemantics: true,
              ),
            ),
            Positioned(
              left: s(20),
              top: s(28),
              right: s(12),
              bottom: s(20),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.topLeft,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Boost Your Profile with\nSkillsYard Certification',
                      style: spartan(
                        context,
                        26,
                        FontWeight.w700,
                        color: Colors.white,
                        height: 0.9,
                      ),
                    ),
                    SizedBox(height: s(10)),
                    for (final (icon, title, text) in _points)
                      Padding(
                        padding: EdgeInsets.only(bottom: s(9)),
                        child: Row(
                          children: [
                            Container(
                              width: s(34),
                              height: s(34),
                              clipBehavior: Clip.antiAlias,
                              decoration: BoxDecoration(
                                color: const Color(0xFF1E6654),
                                borderRadius: BorderRadius.circular(s(8)),
                              ),
                              foregroundDecoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(s(8)),
                                border: Border.all(color: Colors.white, width: s(0.6)),
                              ),
                              child: Image.asset(icon, excludeFromSemantics: true),
                            ),
                            SizedBox(width: s(6)),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  title,
                                  style: spartan(context, 14, FontWeight.w600, color: Colors.white),
                                ),
                                SizedBox(height: s(4)),
                                Text(
                                  text,
                                  style: spartan(
                                    context,
                                    12,
                                    FontWeight.w400,
                                    color: DesignColors.faint,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Stretches the round glow into the design's wide, tilted ellipse
/// (matrix -33.55 -31.112 134.63 -10.315 202 344.22 for a radius of 10, on a
/// 358 x 262 card).
class _GlowTransform extends GradientTransform {
  const _GlowTransform();

  @override
  Matrix4 transform(Rect bounds, {TextDirection? textDirection}) {
    // A RadialGradient's radius is a share of the shorter side, 262 here.
    final k = 10 / bounds.shortestSide;
    final sx = bounds.width / 358, sy = bounds.height / 262;
    final cx = bounds.left + bounds.width * 202 / 358;
    final cy = bounds.top + bounds.height * 344.22 / 262;
    // The gradient's own centre, from [Alignment(0.13, 1.63)].
    final center = const Alignment(0.13, 1.63).withinRect(bounds);
    return Matrix4.identity()
      ..translateByDouble(cx, cy, 0, 1)
      ..multiply(
        Matrix4(
          -33.55 * k * sx,
          -31.112 * k * sy,
          0,
          0, //
          134.63 * k * sx,
          -10.315 * k * sy,
          0,
          0, //
          0,
          0,
          1,
          0, //
          0,
          0,
          0,
          1,
        ),
      )
      ..translateByDouble(-center.dx, -center.dy, 0, 1);
  }
}
