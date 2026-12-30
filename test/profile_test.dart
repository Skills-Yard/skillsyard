import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:skillsyard/features/account/account_screen.dart';
import 'package:skillsyard/features/account/profile_screen.dart';
import 'package:skillsyard/features/home/main_shell.dart';
import 'package:skillsyard/features/home/models/course.dart';
import 'package:skillsyard/features/my_learning/models/enrolled_course.dart';
import 'package:skillsyard/features/my_learning/provider/my_courses_provider.dart';

import 'design_harness.dart';

EnrolledCourse _enrolled(String title, double percent) => EnrolledCourse(
  course: Course(title: title, instructor: '', rating: 0, reviewCount: 0, id: title),
  completionPercentage: percent,
  lessonsCompleted: 0,
  totalLessons: 4,
  enrollmentStatus: '',
  milestones: const [],
  estimatedCompletionDate: null,
);

Future<void> _open(WidgetTester tester, Widget screen, List<EnrolledCourse> courses) => openScreen(
  tester,
  screen,
  height: 1100,
  overrides: [myCoursesProvider.overrideWith((ref) async => courses)],
);

void main() {
  testWidgets('counts the courses and shows the one in progress', (tester) async {
    await _open(tester, const ProfileScreen(), [_enrolled('SQL', 100), _enrolled('Java', 25)]);
    expect(find.text('2'), findsOneWidget);
    expect(find.text('1'), findsOneWidget);
    expect(find.text('Java'), findsOneWidget);
    expect(find.text('25% Completed'), findsOneWidget);
  });

  testWidgets('without a course it leads to Explore', (tester) async {
    var explored = false;
    await _open(tester, ProfileScreen(onExplore: () => explored = true), []);
    await tester.tap(find.text('Explore'));
    expect(explored, isTrue);
  });

  testWidgets('the gear opens the settings, which can log out', (tester) async {
    await _open(tester, const ProfileScreen(), []);
    await tester.tap(find.bySemanticsLabel('Settings'));
    await settle(tester);
    expect(find.byType(AccountScreen), findsOneWidget);
    expect(find.textContaining(RegExp('log ?out', caseSensitive: false)), findsWidgets);
  });

  testWidgets('it is the fourth tab', (tester) async {
    await _open(tester, const MainShell(), []);
    await tester.tap(find.bySemanticsLabel('Profile').last);
    await settle(tester);
    expect(find.text('My Profile'), findsOneWidget);
  });
}
