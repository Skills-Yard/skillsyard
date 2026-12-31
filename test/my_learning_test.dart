import 'package:flutter_test/flutter_test.dart';
import 'package:skillsyard/features/home/models/course.dart';
import 'package:skillsyard/features/my_learning/enrolled_course_screen.dart';
import 'package:skillsyard/features/my_learning/models/enrolled_course.dart';
import 'package:skillsyard/features/my_learning/my_learning_screen.dart';
import 'package:skillsyard/features/my_learning/provider/my_courses_provider.dart';

import 'design_harness.dart';

EnrolledCourse _enrolled(String title, double percent) => EnrolledCourse(
  course: Course(title: title, instructor: '', rating: 0, reviewCount: 0, id: title),
  completionPercentage: percent,
  lessonsCompleted: 1,
  totalLessons: 4,
  enrollmentStatus: '',
  milestones: const [],
  estimatedCompletionDate: null,
);

Future<void> _open(
  WidgetTester tester,
  Future<List<EnrolledCourse>> Function() courses, {
  bool signedIn = true,
  void Function()? onExplore,
}) => openScreen(
  tester,
  MyLearningScreen(onExplore: onExplore),
  height: 1100,
  accessToken: signedIn ? 'token' : null,
  overrides: [myCoursesProvider.overrideWith((ref) => courses())],
);

void main() {
  testWidgets('sorts the courses by how far they are', (tester) async {
    await _open(tester, () async => [_enrolled('SQL', 100), _enrolled('Java', 25)]);
    expect(find.text('In Progress (1)'), findsOneWidget);
    expect(find.text('Java'), findsNWidgets(2)); // To continue, and in the library.
    expect(find.text('1 of 4 lessons'), findsOneWidget);
    expect(find.text('SQL'), findsNothing);

    await tester.ensureVisible(find.text('Completed (1)'));
    await tester.tap(find.text('Completed (1)'));
    await settle(tester);
    expect(find.text('SQL'), findsOneWidget);

    await tester.ensureVisible(find.text('Certificates'));
    await tester.tap(find.text('Certificates'));
    await settle(tester);
    expect(find.text('Certificate of completion'), findsOneWidget);
  });

  testWidgets('Continue opens the course', (tester) async {
    await _open(tester, () async => [_enrolled('Java', 25)]);
    await tester.tap(find.text('Continue'));
    await settle(tester);
    expect(find.byType(EnrolledCourseScreen), findsOneWidget);
  });

  testWidgets('a new user is led to Explore, and sees no sample courses', (tester) async {
    var explored = 0;
    await _open(tester, () async => [], onExplore: () => explored++);
    expect(find.text('Python for beginners'), findsNothing);
    expect(find.text('Courses you are learning will be here.'), findsOneWidget);
    await tester.tap(find.text('Explore'));
    await tester.tap(find.textContaining('Search for courses'));
    expect(explored, 2);
  });

  testWidgets('signed out, it shows the sample courses', (tester) async {
    await _open(tester, () async => throw Exception('401'), signedIn: false);
    expect(find.text('Python for beginners'), findsNWidgets(3));
    expect(find.text('In Progress (3)'), findsOneWidget);
    expect(find.text('Completed (2)'), findsOneWidget);
  });

  testWidgets('signed in, a failure can be tried again', (tester) async {
    var fail = true;
    await _open(tester, () async => fail ? throw Exception('offline') : [_enrolled('Java', 25)]);
    expect(find.text("Couldn't load your courses."), findsOneWidget);
    expect(find.text('Python for beginners'), findsNothing);
    fail = false;
    await tester.tap(find.text('Try again'));
    await settle(tester);
    expect(find.text('Java'), findsNWidgets(2));
  });
}
