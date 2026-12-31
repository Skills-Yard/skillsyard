import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:skillsyard/features/checkout/checkout_screen.dart';
import 'package:skillsyard/features/course_detail/data/sample_course.dart';
import 'package:skillsyard/features/home/models/course.dart';
import 'package:skillsyard/features/home/models/promotional_campaign.dart';
import 'package:skillsyard/features/home/provider/promotional_campaign_provider.dart';

import 'design_harness.dart';

const _course = Course(
  title: 'Java',
  instructor: '',
  rating: 0,
  reviewCount: 0,
  priceAmount: 1000,
  slug: 'java',
  id: 'java',
);

PromoBanner _campaign(String slug, String code) => PromoBanner(
  course: _course,
  campaign: PromotionalCampaign.fromJson({
    'discount': 20,
    'discountCode': code,
    'course': {'slug': slug},
  }),
);

Future<void> _open(WidgetTester tester, Course course, [List<PromoBanner> banners = const []]) =>
    openScreen(
      tester,
      CheckoutScreen(course: course),
      height: 844,
      overrides: [activePromoBannersProvider.overrideWith((ref) async => banners)],
    );

Future<void> _applyCoupon(WidgetTester tester, String row, {String? type}) async {
  await tester.tap(find.text(row));
  await settle(tester);
  if (type != null) await tester.enterText(find.byType(TextField), type);
  await tester.tap(find.widgetWithText(ElevatedButton, 'Apply'));
  await settle(tester);
}

void main() {
  testWidgets('the amount to pay has the GST in it', (tester) async {
    await _open(tester, _course);
    expect(find.text('₹1,000'), findsOneWidget);
    expect(find.text('₹1,180'), findsOneWidget);
    expect(find.text('Includes ₹180 GST (18%)'), findsOneWidget);
  });

  testWidgets("the course's own campaign is offered as a coupon", (tester) async {
    await _open(tester, _course, [_campaign('java', 'JAVA20'), _campaign('sql', 'SQL20')]);
    await _applyCoupon(tester, '1 coupon available');
    expect(find.text('JAVA20 applied, 20% off'), findsOneWidget);
    expect(find.text('₹980'), findsOneWidget);

    await _applyCoupon(tester, 'JAVA20 applied, 20% off', type: '');
    expect(find.text('1 coupon available'), findsOneWidget);
    expect(find.text('₹1,180'), findsOneWidget);
  });

  testWidgets('an unknown code leaves the price alone', (tester) async {
    await _open(tester, _course);
    await _applyCoupon(tester, 'Have a coupon code?', type: 'FRIEND');
    expect(find.text('FRIEND will be checked at payment'), findsOneWidget);
    expect(find.text('₹1,180'), findsOneWidget);
  });

  testWidgets("the sample course shows the design's prices", (tester) async {
    await _open(tester, sampleCourse);
    expect(find.text('₹2,999'), findsNWidgets(2));
    expect(find.text('₹1,899'), findsNWidgets(2));
    expect(find.textContaining('GST'), findsNothing);
  });
}
