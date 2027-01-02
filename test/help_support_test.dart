import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:skillsyard/features/account/profile_screen.dart';
import 'package:skillsyard/features/help/data/help_answers.dart';
import 'package:skillsyard/features/help/help_answers_screen.dart';
import 'package:skillsyard/features/help/help_support_screen.dart';
import 'package:skillsyard/features/my_learning/provider/my_courses_provider.dart';

import 'design_harness.dart';

Future<void> _open(WidgetTester tester, Widget screen) => openScreen(
  tester,
  screen,
  height: 1400,
  overrides: [myCoursesProvider.overrideWith((ref) async => const [])],
);

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.tap(finder);
  await settle(tester);
}

void main() {
  testWidgets('the Profile tab opens it', (tester) async {
    await _open(tester, const ProfileScreen());
    await _tap(tester, find.text('Help & Support'));
    expect(find.byType(HelpSupportScreen), findsOneWidget);
  });

  testWidgets('each row opens its own answers', (tester) async {
    for (final (row, count) in [
      for (final topic in HelpTopic.values) (topic.label, topic.answers.length),
      ('FAQs', helpAnswers.length),
    ]) {
      expect(count, greaterThan(0), reason: row);
      await _open(tester, const HelpSupportScreen());
      await _tap(tester, find.text(row));
      expect(find.byType(HelpAnswerCard), findsNWidgets(count), reason: row);
      await _tap(tester, find.bySemanticsLabel('Back'));
    }
  });

  testWidgets('a question opens to its answer', (tester) async {
    await _open(tester, const HelpSupportScreen());
    await _tap(tester, find.text('Certificates'));
    final answer = find.textContaining('digital certificate');
    expect(answer, findsNothing);
    await _tap(tester, find.textContaining('Can I get a certificate'));
    expect(answer, findsOneWidget);
  });

  testWidgets('searching takes the place of the topics', (tester) async {
    await _open(tester, const HelpSupportScreen());
    await tester.enterText(find.byType(TextField), 'Payment');
    await settle(tester);
    expect(find.text('Are the courses free?'), findsOneWidget);
    expect(find.text('Browse Help Topics'), findsNothing);

    await tester.enterText(find.byType(TextField), 'zebra');
    await settle(tester);
    expect(find.text('No answers found for “zebra”.'), findsOneWidget);
    expect(find.text('Ask our support team'), findsOneWidget);

    await _tap(tester, find.bySemanticsLabel('Clear search'));
    expect(find.text('Browse Help Topics'), findsOneWidget);
  });

  testWidgets('the banner asks support on WhatsApp, or says it could not', (tester) async {
    final calls = <MethodCall>[];
    const channel = MethodChannel('plugins.flutter.io/url_launcher');
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(channel, (call) async {
      calls.add(call);
      return false;
    });
    addTearDown(
      () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(channel, null),
    );
    await _open(tester, const HelpSupportScreen());
    await _tap(tester, find.textContaining('here to help'));
    expect(calls.toString(), contains('wa.me/919873248878'));
    expect(find.textContaining("Couldn't open WhatsApp"), findsOneWidget);
  });

  testWidgets('large text fits', (tester) async {
    for (final page in [
      const HelpSupportScreen(),
      const HelpAnswersScreen(title: 'FAQs', answers: helpAnswers),
    ]) {
      await _open(
        tester,
        Builder(
          builder: (context) => MediaQuery(
            data: MediaQuery.of(context).copyWith(textScaler: const TextScaler.linear(1.6)),
            child: page,
          ),
        ),
      );
      expect(tester.takeException(), isNull, reason: '$page');
    }
  });

  test('the search finds the words of its own hint, in any order', () {
    expect(searchHelp('payment'), isNotEmpty);
    expect(searchHelp('certificate'), isNotEmpty);
    expect(searchHelp('  progress   TRACK ').map((a) => a.question), [
      'Is there a mobile app for SkillsYard?',
      'How can I track my progress?',
    ]);
  });
}
