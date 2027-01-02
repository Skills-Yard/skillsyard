import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:skillsyard/core/network/graphql_auth_interceptor.dart';
import 'package:skillsyard/core/network/refresh_token_interceptor.dart';
import 'package:skillsyard/core/storage/secure_storage_service.dart';
import 'package:skillsyard/features/account/learning_stats_screen.dart';
import 'package:skillsyard/features/account/models/learning_stats.dart';
import 'package:skillsyard/features/account/profile_screen.dart';
import 'package:skillsyard/features/home/models/course.dart';
import 'package:skillsyard/features/my_learning/data/lesson_activity_api.dart';
import 'package:skillsyard/features/my_learning/models/enrolled_course.dart';
import 'package:skillsyard/features/my_learning/models/learning_activity.dart';
import 'package:skillsyard/features/my_learning/provider/learning_activity_provider.dart';
import 'package:skillsyard/features/my_learning/provider/my_courses_provider.dart';

import 'design_harness.dart';

/// A Saturday.
final _now = DateTime(2027, 1, 2, 15);

DateTime _day(int day, [int month = 1]) => DateTime(month == 12 ? 2026 : 2027, month, day);

EnrolledCourse _enrolled(String title, int done, int total) => EnrolledCourse(
  course: Course(title: title, instructor: '', rating: 0, reviewCount: 0, id: title),
  completionPercentage: done / total * 100,
  lessonsCompleted: done,
  totalLessons: total,
  enrollmentStatus: '',
  milestones: const [],
  estimatedCompletionDate: null,
);

class _FakeActivity extends LessonActivityApi {
  const _FakeActivity(this.activity);

  final LearningActivity? activity;

  @override
  Future<LearningActivity> fetch() async => activity ?? (throw Exception('down'));
}

Future<void> _open(
  WidgetTester tester,
  Widget screen, {
  bool signedIn = true,
  List<EnrolledCourse>? courses = const [],
  LearningActivity? activity,
}) => openScreen(
  tester,
  screen,
  height: 1100,
  accessToken: signedIn ? 'token' : null,
  overrides: [
    clockProvider.overrideWithValue(() => _now),
    lessonActivityApiProvider.overrideWithValue(_FakeActivity(activity)),
    myCoursesProvider.overrideWith((ref) async => courses ?? (throw Exception('down'))),
  ],
);

/// Answers every request with an ended GraphQL session.
class _Rejecting implements HttpClientAdapter {
  @override
  Future<ResponseBody> fetch(RequestOptions o, Stream<Uint8List>? s, Future<void>? c) async =>
      ResponseBody.fromString(
        jsonEncode({
          'errors': [
            {
              'message': 'UNAUTHENTICATED',
              'extensions': {'code': 'UNAUTHENTICATED'},
            },
          ],
        }),
        200,
        headers: {
          'content-type': ['application/json'],
        },
      );

  @override
  void close({bool force = false}) {}
}

void main() {
  testWidgets("a visitor sees the design's numbers, from the Profile tab", (tester) async {
    await _open(tester, const ProfileScreen(), signedIn: false);
    await tester.ensureVisible(find.text('Learning Stats'));
    await tester.tap(find.text('Learning Stats'));
    await settle(tester);
    expect(find.byType(LearningStatsScreen), findsOneWidget);
    for (final text in ['24', '12.5 hrs', '28', '60%', '25', '12', '4', 'Data Skills']) {
      expect(find.text(text), findsOneWidget, reason: text);
    }
    expect(find.text('50%'), findsNWidgets(3));
  });

  testWidgets('a user sees their own numbers', (tester) async {
    await _open(
      tester,
      const LearningStatsScreen(),
      courses: [
        _enrolled('SQL', 8, 8),
        _enrolled('Java', 3, 12),
        _enrolled('Python', 0, 10),
        _enrolled('DSA', 0, 10),
      ],
      activity: LearningActivity(
        days: {_day(31, 12), _day(1), _day(2)},
        watched: {_day(1): 4500, _day(2): 900},
      ),
    );
    Finder beside(String label) =>
        find.descendant(of: find.widgetWithText(Row, label).first, matching: find.byType(Text));
    List<String?> texts(String label) => [
      for (final t in tester.widgetList<Text>(beside(label))) t.data,
    ];
    expect(find.text('11'), findsOneWidget, reason: 'lessons finished');
    expect(find.text('1.5 hrs'), findsOneWidget);
    expect(find.text('3'), findsOneWidget, reason: 'days in a row');
    expect(find.text('28%'), findsOneWidget, reason: '11 of 40 lessons');
    expect(texts('Completed'), ['Completed', '1']);
    expect(texts('In Progress'), ['In Progress', '1']);
    expect(texts('Not Started'), ['Not Started', '2']);
    expect(texts('Java'), ['Java', '25%']);
    expect(find.bySemanticsLabel('Friday, 75 minutes'), findsOneWidget);
    expect(find.bySemanticsLabel('Monday, 0 minutes'), findsOneWidget);
  });

  testWidgets('time watched on the phone counts without the backend', (tester) async {
    await _open(tester, const LearningStatsScreen());
    expect(find.text('0 min'), findsOneWidget);
    expect(find.textContaining('Your courses'), findsOneWidget);

    final scope = ProviderScope.containerOf(tester.element(find.byType(LearningStatsScreen)));
    for (var i = 0; i < 8; i++) {
      await scope.read(watchLogProvider.notifier).add(15);
    }
    await settle(tester);
    expect(find.text('2 min'), findsOneWidget);
    expect(find.text('1'), findsOneWidget, reason: 'the streak starts');
    expect(await SecureStorageService.readWatchLog(), {_day(2).toIso8601String(): 120});
  });

  testWidgets('without the courses it says so', (tester) async {
    await _open(tester, const LearningStatsScreen(), courses: null);
    expect(find.text("Your stats couldn't be loaded."), findsOneWidget);
    expect(find.text('Try again'), findsOneWidget);
  });

  testWidgets("the Profile tab shows a user's real streak", (tester) async {
    await _open(
      tester,
      const ProfileScreen(),
      signedIn: false,
      activity: LearningActivity(days: {_day(2)}),
    );
    expect(find.text('4'), findsOneWidget, reason: "the design's, for a visitor");
  });

  test('a streak survives until a whole day is missed', () {
    final days = {_day(30, 12), _day(31, 12), _day(1)};
    int streak(DateTime now) => LearningActivity(days: days).streak(now);
    expect(streak(_day(1)), 3);
    expect(streak(_day(2)), 3);
    expect(streak(_day(3)), 0);
  });

  test('progress records become days and seconds', () {
    int ms(DateTime t) => t.millisecondsSinceEpoch;
    final activity = LessonActivityApi.parse([
      {
        'startedAt': ms(DateTime(2026, 12, 30, 9)),
        'completedAt': null,
        'videoProgress': {'watched': 100, 'lastWatchedAt': ms(DateTime(2027, 1, 1, 23, 59))},
      },
      {
        'startedAt': null,
        'completedAt': ms(_now),
        'videoProgress': {'watched': 50, 'lastWatchedAt': ms(DateTime(2027, 1, 1, 8))},
      },
      {'startedAt': null, 'completedAt': null, 'videoProgress': null},
    ]);
    expect(activity.days, {_day(30, 12), _day(1), _day(2)});
    expect(activity.watched, {_day(1): 150});

    // The phone's log of the same day isn't added on top.
    final merged = activity.merge(LearningActivity(watched: {_day(1): 120, _day(2): 30}));
    expect(merged.watched, {_day(1): 150, _day(2): 30});
    expect(merged.week(_now), [0, 0, 0, 0, 150, 30, 0]);
  });

  test('time reads as hours and minutes', () {
    String text(int minutes) => LearningStats.of(
      const [],
      LearningActivity(watched: {_day(1): minutes * 60}),
      _now,
    ).timeText;
    expect(
      [text(0), text(59), text(60), text(120), text(750)],
      ['0 min', '59 min', '1 hr', '2 hrs', '12.5 hrs'],
    );
  });

  test('a GraphQL query that refuses a valid session never signs the user out', () async {
    TestWidgetsFlutterBinding.ensureInitialized();
    FlutterSecureStorage.setMockInitialValues({'access_token': 'token'});
    final dio = Dio()..httpClientAdapter = _Rejecting();
    dio.interceptors.addAll([GraphqlAuthInterceptor(), RefreshTokenInterceptor(dio)]);
    Options auth({bool retried = false}) => Options(
      headers: {'Authorization': 'Bearer token'},
      extra: {GraphqlAuthInterceptor.retried: retried},
    );
    await expectLater(dio.post<dynamic>('/graphql', options: auth()), throwsA(isA<DioException>()));
    expect(await SecureStorageService.readAccessToken(), 'token');

    // Refused again after a refresh, the answer comes through as it is.
    final again = await dio.post<dynamic>('/graphql', options: auth(retried: true));
    expect((again.data as Map)['errors'], isNotEmpty);
  });
}
