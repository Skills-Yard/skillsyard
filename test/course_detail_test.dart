import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:skillsyard/core/utils/course_image_url.dart';
import 'package:skillsyard/features/course_detail/course_detail_screen.dart';
import 'package:skillsyard/features/course_detail/curriculum_screen.dart';
import 'package:skillsyard/features/course_detail/data/reviews_api.dart';
import 'package:skillsyard/features/course_detail/models/remote_course_detail.dart';
import 'package:skillsyard/features/course_detail/provider/course_detail_provider.dart';
import 'package:skillsyard/features/course_detail/widgets/design/course_calls.dart';
import 'package:skillsyard/features/home/models/course.dart';

import 'design_harness.dart';

const _slug = 'advance_program_in_fullstack_web_development';

Map<String, dynamic> _json({String coverVideo = 'https://example.com/preview.mp4'}) => {
  '_id': 'course-1',
  'title': 'Advance Program in Full Stack Web Development',
  'slug': _slug,
  'description': 'Become a developer.',
  'coverImg': '',
  'coverVideo': coverVideo,
  'duration': 12,
  'courseOverview': {
    'learnings': ['Responsive websites', 'React interfaces', 'Databases'],
  },
  'courseCurriculum': {
    'milestones': [
      for (var i = 1; i <= 3; i++)
        {
          '_id': 'm$i',
          'title': 'Stage $i',
          'description': '',
          'modules': [
            {
              '_id': 'mod$i',
              'title': 'Module $i',
              'lessons': [
                {'type': 'VIDEO', 'title': 'Lesson $i'},
              ],
            },
          ],
        },
    ],
  },
};

Future<void> _open(WidgetTester tester, {Map<String, dynamic>? json, int? promo}) => openScreen(
  tester,
  CourseDetailScreen(
    course: const Course(
      title: 'Full Stack',
      instructor: '',
      rating: 4.7,
      reviewCount: 9400,
      priceAmount: 1000,
      slug: _slug,
      id: 'course-1',
    ),
    promoCode: promo == null ? null : 'NEW',
    promoDiscountPercent: promo,
  ),
  overrides: [
    courseDetailProvider(
      _slug,
    ).overrideWith((ref) async => RemoteCourseDetail.fromJson(json ?? _json())),
    studentReviewsProvider.overrideWith(
      (ref) async => const [
        StudentReview(
          name: 'Akanksha',
          text: 'Structured and practical.',
          photo: '',
          courseTitle: 'Full Stack Web Development',
          courseSlug: _slug,
        ),
      ],
    ),
  ],
);

void main() {
  testWidgets('Skills and Reviews switch on the one tab bar', (tester) async {
    await _open(tester);
    expect(find.text('React interfaces'), findsOneWidget);
    expect(find.text('Akanksha'), findsNothing);

    await tester.tap(find.text('Reviews'));
    await settle(tester);
    expect(find.text('React interfaces'), findsNothing);
    expect(find.text('Akanksha'), findsWidgets);
  });

  testWidgets('the roadmap pages through the milestones and opens one', (tester) async {
    await _open(tester);
    expect(find.text('Stage 1'), findsOneWidget);
    expect(find.text('Stage 3'), findsNothing);

    await tester.tap(find.bySemanticsLabel('Next milestones'));
    await settle(tester);
    expect(find.text('Stage 1'), findsNothing);

    await tester.tap(find.text('Stage 3'));
    await settle(tester);
    expect(tester.widget<CurriculumScreen>(find.byType(CurriculumScreen)).openSection, 2);
  });

  testWidgets('the course features go forward and back', (tester) async {
    await _open(tester);
    expect(find.text('1 / 4'), findsOneWidget);
    await tester.tap(find.text('Previous'));
    await settle(tester);
    expect(find.text('1 / 4'), findsOneWidget);
    await tester.tap(find.text('Next'));
    await settle(tester);
    expect(find.text('2 / 4'), findsOneWidget);
    await tester.tap(find.text('Previous'));
    await settle(tester);
    expect(find.text('1 / 4'), findsOneWidget);
  });

  testWidgets('Apply Now shows the price, with the promo taken off', (tester) async {
    await _open(tester, promo: 10);
    await tester.tap(find.text('Apply Now').last);
    await settle(tester);
    expect(find.text('Course price'), findsOneWidget);
    expect(find.text('Promo discount (10%)'), findsOneWidget);
    expect(find.text('Total'), findsOneWidget);
  });

  testWidgets('cards shrink again once the web fonts have loaded', (tester) async {
    await _open(tester);
    final card = find.byType(IntrinsicHeight).first;
    final before = tester.widget(card).key;
    await tester.binding.handleSystemMessage({'type': 'fontsChange'});
    await tester.pump();
    expect(tester.widget(card).key, isNot(before));
  });

  Future<void> openCard(WidgetTester tester, DateTime today) => openScreen(
    tester,
    Scaffold(
      body: NextStepCard(onApply: () {}, onScheduleCall: () {}, months: 12, today: today),
    ),
    height: 800,
  );

  testWidgets('the card counts down to the deadline', (tester) async {
    await openCard(tester, applicationDeadline.subtract(const Duration(days: 3)));
    expect(find.text('3 days left'), findsOneWidget);
  });

  testWidgets('after the deadline the card says applications are open', (tester) async {
    await openCard(tester, applicationDeadline.add(const Duration(days: 40)));
    expect(find.text('Applications open'), findsOneWidget);
    expect(find.text('12 months'), findsOneWidget);
    expect(find.textContaining('left'), findsNothing);
  });

  test("the storage bucket's name is dropped from image addresses", () {
    const host = 'https://static-skillsyard.b-cdn.net/';
    expect(resolveCourseImageUrl('skills-yard-static/a/b.png'), '${host}a/b.png');
    expect(resolveCourseImageUrl('${host}skills-yard-static/a.png'), '${host}a.png');
    expect(resolveCourseImageUrl('a.png'), '${host}a.png');
    expect(resolveCourseImageUrl('https://x.com/a.png'), 'https://x.com/a.png');
    expect(resolveCourseImageUrl(''), '');
  });
}
