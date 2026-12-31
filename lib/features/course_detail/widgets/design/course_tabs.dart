import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../core/theme/design_text.dart';
import '../../../../core/utils/responsive.dart';
import '../../../../core/widgets/equal_height.dart';
import '../../../../core/widgets/app_image.dart';
import '../../../../core/widgets/tappable.dart';
import '../../data/reviews_api.dart';
import '../../provider/course_detail_provider.dart';
import 'course_assets.dart';
import 'section_parts.dart';

/// The Skills and Reviews tabs with their content.
class CourseTabs extends StatefulWidget {
  const CourseTabs({super.key, required this.skills, this.slug});

  final List<String> skills;
  final String? slug;

  @override
  State<CourseTabs> createState() => _CourseTabsState();
}

class _CourseTabsState extends State<CourseTabs> {
  bool _reviews = false;

  @override
  Widget build(BuildContext context) {
    final s = context.scale;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: EdgeInsets.symmetric(horizontal: s(16)),
          child: Stack(
            children: [
              Positioned(
                left: 0,
                right: 0,
                bottom: s(1),
                height: 1,
                child: const ColoredBox(color: Color(0xFFD9D9D9)),
              ),
              Row(
                children: [
                  _Tab('Skills', selected: !_reviews, onTap: () => _show(false)),
                  _Tab('Reviews', selected: _reviews, onTap: () => _show(true)),
                ],
              ),
            ],
          ),
        ),
        AnimatedSize(
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOutCubic,
          alignment: Alignment.topCenter,
          child: _reviews
              ? Padding(
                  padding: EdgeInsets.only(top: s(15)),
                  child: _ReviewCards(slug: widget.slug),
                )
              : Padding(
                  padding: EdgeInsets.fromLTRB(s(16), s(22), s(16), 0),
                  child: _SkillCards(skills: widget.skills),
                ),
        ),
      ],
    );
  }

  void _show(bool reviews) => setState(() => _reviews = reviews);
}

class _Tab extends StatelessWidget {
  const _Tab(this.label, {required this.selected, required this.onTap});

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final s = context.scale;
    return Expanded(
      child: Semantics(
        selected: selected,
        child: Tappable(
          onTap: onTap,
          child: Column(
            children: [
              Padding(
                padding: EdgeInsets.only(top: s(8), bottom: s(12)),
                child: Text(
                  label,
                  style: spartan(
                    context,
                    16,
                    selected ? FontWeight.w600 : FontWeight.w500,
                    color: selected ? DesignColors.ink : DesignColors.muted,
                    height: 1.1,
                  ),
                ),
              ),
              Container(
                width: s(157),
                height: s(4),
                decoration: BoxDecoration(
                  color: selected ? DesignColors.green : Colors.transparent,
                  borderRadius: BorderRadius.circular(s(4)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// -- skills --------------------------------------------------------------------

/// The numbered cards, three to a row. In a shorter last row the last card
/// takes the space left.
class _SkillCards extends StatelessWidget {
  const _SkillCards({required this.skills});

  final List<String> skills;

  static const _looks = [
    (CourseAssets.pinPurple, Color(0xFFEAD8FF), Color(0xFFAA63FF)),
    (CourseAssets.pinYellow, Color(0xFFFFF5C6), Color(0xFFFFCD0F)),
    (CourseAssets.pinMint, Color(0xFFE7F9F5), Color(0xFF22E6C5)),
    (CourseAssets.pinBlue, Color(0xFFD4E3FB), Color(0xFF0045B3)),
    (CourseAssets.pinRed, Color(0xFFFFBCB1), Color(0xFFFF7F68)),
  ];

  @override
  Widget build(BuildContext context) {
    final s = context.scale;
    return Column(
      children: [
        for (var start = 0; start < skills.length; start += 3)
          Padding(
            padding: EdgeInsets.only(top: start == 0 ? 0 : s(14)),
            child: LayoutBuilder(
              builder: (context, box) {
                final gap = s(8);
                final width = (box.maxWidth - 2 * gap) / 3;
                final end = math.min(start + 3, skills.length);
                return EqualHeight(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      for (var i = start; i < end; i++) ...[
                        if (i > start) SizedBox(width: gap),
                        if (i < end - 1)
                          SizedBox(width: width, child: _card(i))
                        else
                          Expanded(child: _card(i)),
                      ],
                    ],
                  ),
                );
              },
            ),
          ),
      ],
    );
  }

  Widget _card(int i) {
    final (pin, color, number) = _looks[i % _looks.length];
    return _SkillCard(number: i + 1, text: skills[i], pin: pin, color: color, numberColor: number);
  }
}

class _SkillCard extends StatelessWidget {
  const _SkillCard({
    required this.number,
    required this.text,
    required this.pin,
    required this.color,
    required this.numberColor,
  });

  final int number;
  final String text;
  final String pin;
  final Color color;
  final Color numberColor;

  @override
  Widget build(BuildContext context) {
    final s = context.scale;
    return Stack(
      clipBehavior: Clip.none,
      alignment: Alignment.topCenter,
      children: [
        Container(
          width: double.infinity,
          constraints: BoxConstraints(minHeight: s(118)),
          padding: EdgeInsets.fromLTRB(s(6), s(22), s(6), s(5)),
          decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(s(14))),
          child: Container(
            padding: EdgeInsets.fromLTRB(s(4), s(15), s(4), s(6)),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(s(12)),
            ),
            child: Column(
              children: [
                Text(
                  '$number'.padLeft(2, '0'),
                  style: GoogleFonts.lilitaOne(fontSize: s(16), color: numberColor, height: 1),
                ),
                SizedBox(height: s(6)),
                ConstrainedBox(
                  constraints: BoxConstraints(maxWidth: s(182)),
                  child: Text(
                    text,
                    textAlign: TextAlign.center,
                    style: spartan(context, 12, FontWeight.w500),
                  ),
                ),
              ],
            ),
          ),
        ),
        Positioned(top: -s(15), child: DesignIcon(pin, width: 29)),
      ],
    );
  }
}

// -- reviews -------------------------------------------------------------------

/// Two rows of review cards, scrolling sideways together.
class _ReviewCards extends ConsumerStatefulWidget {
  const _ReviewCards({this.slug});

  final String? slug;

  @override
  ConsumerState<_ReviewCards> createState() => _ReviewCardsState();
}

class _ReviewCardsState extends ConsumerState<_ReviewCards> {
  final _scroll = ScrollController();
  int _column = 0;

  @override
  void initState() {
    super.initState();
    _scroll.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  int get _columns =>
      ((ref.read(courseReviewsProvider(widget.slug)).valueOrNull?.length ?? 0) + 1) ~/ 2;

  void _onScroll() {
    final position = _scroll.position;
    // The last column can't reach the left edge: the end of the scroll is it.
    final share = position.maxScrollExtent == 0 ? 0 : position.pixels / position.maxScrollExtent;
    final column = (share.clamp(0, 1) * (_columns - 1)).round();
    if (column != _column) setState(() => _column = column);
  }

  @override
  Widget build(BuildContext context) {
    final s = context.scale;
    return ref
        .watch(courseReviewsProvider(widget.slug))
        .when(
          loading: () => SizedBox(
            height: s(190),
            child: const Center(child: CircularProgressIndicator(color: DesignColors.green)),
          ),
          error: (_, _) => _message(
            context,
            "Reviews couldn't be loaded.",
            onRetry: () => ref.invalidate(studentReviewsProvider),
          ),
          data: (reviews) => reviews.isEmpty
              ? _message(context, 'No reviews yet.')
              : Column(
                  children: [
                    SingleChildScrollView(
                      controller: _scroll,
                      scrollDirection: Axis.horizontal,
                      padding: EdgeInsets.symmetric(horizontal: s(16)),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          for (var i = 0; i < reviews.length; i += 2)
                            Padding(
                              padding: EdgeInsets.only(left: i == 0 ? 0 : s(10)),
                              child: Column(
                                children: [
                                  RepaintBoundary(child: _ReviewCard(reviews[i])),
                                  if (i + 1 < reviews.length) ...[
                                    SizedBox(height: s(9)),
                                    RepaintBoundary(child: _ReviewCard(reviews[i + 1])),
                                  ],
                                ],
                              ),
                            ),
                        ],
                      ),
                    ),
                    SizedBox(height: s(19)),
                    _Dots(count: _columns, selected: _column),
                  ],
                ),
        );
  }

  Widget _message(BuildContext context, String text, {VoidCallback? onRetry}) => Padding(
    padding: EdgeInsets.symmetric(vertical: context.scale(24)),
    child: Column(
      children: [
        Text(text, style: spartan(context, 16, FontWeight.w500, color: DesignColors.muted)),
        if (onRetry != null) TextButton(onPressed: onRetry, child: const Text('Try again')),
      ],
    ),
  );
}

class _ReviewCard extends StatelessWidget {
  const _ReviewCard(this.review);

  final StudentReview review;

  @override
  Widget build(BuildContext context) {
    final s = context.scale;
    final textScale = MediaQuery.textScalerOf(context).scale(10) / 10;
    return Container(
      width: s(284),
      // The same height for every card, so that both rows line up.
      height: s(120) + s(80) * math.max(1, textScale),
      padding: EdgeInsets.fromLTRB(s(18), s(19), s(18), s(14)),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(s(17)),
        border: Border.all(color: const Color(0xFFE5E7EB)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const DesignIcon(CourseAssets.quote, width: 19),
          SizedBox(height: s(8)),
          Expanded(
            child: Text(
              '"${review.text}"',
              maxLines: 4,
              overflow: TextOverflow.ellipsis,
              style: poppins(
                context,
                12.5,
                FontWeight.w400,
                color: const Color(0xFF4B5563),
                height: 1.5,
                fontStyle: FontStyle.italic,
              ),
            ),
          ),
          const Divider(height: 1, thickness: 1, color: Color(0xFFE5E7EB)),
          SizedBox(height: s(12)),
          Row(
            children: [
              _Photo(review),
              SizedBox(width: s(11)),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      review.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: poppins(context, 12, FontWeight.w600),
                    ),
                    Text(
                      review.subject,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: poppins(
                        context,
                        10.5,
                        FontWeight.w400,
                        color: const Color(0xFF68C8A4),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Photo extends StatelessWidget {
  const _Photo(this.review);

  final StudentReview review;

  @override
  Widget build(BuildContext context) {
    final size = context.scale(35);
    if (review.photo.isEmpty) {
      return CircleAvatar(
        radius: size / 2,
        backgroundColor: const Color(0xFFE4F3EE),
        child: Text(
          review.name.characters.first.toUpperCase(),
          style: poppins(context, 14, FontWeight.w600, color: DesignColors.green),
        ),
      );
    }
    return AppImage(
      review.photo,
      width: size,
      height: size,
      cacheWidth: (size * MediaQuery.devicePixelRatioOf(context)).round(),
      borderRadius: BorderRadius.circular(size),
    );
  }
}

class _Dots extends StatelessWidget {
  const _Dots({required this.count, required this.selected});

  final int count;
  final int selected;

  @override
  Widget build(BuildContext context) {
    final s = context.scale;
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        for (var i = 0; i < count; i++)
          AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            margin: EdgeInsets.symmetric(horizontal: s(1)),
            width: s(i == selected ? 20 : 14),
            height: s(9),
            decoration: BoxDecoration(
              color: i == selected ? DesignColors.green : DesignColors.faint,
              borderRadius: BorderRadius.circular(s(9)),
            ),
          ),
      ],
    );
  }
}
