import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:skillsyard/core/network/api_exception.dart';
import 'package:skillsyard/core/network/graphql_auth_interceptor.dart';
import 'package:skillsyard/core/storage/secure_storage_service.dart';
import 'package:skillsyard/features/account/data/profile_api.dart';
import 'package:skillsyard/features/account/edit_profile_screen.dart';
import 'package:skillsyard/features/account/models/user_profile.dart';
import 'package:skillsyard/features/account/profile_screen.dart';
import 'package:skillsyard/features/account/provider/profile_provider.dart';
import 'package:skillsyard/features/my_learning/provider/my_courses_provider.dart';

import 'design_harness.dart';

class _FakeApi extends ProfileApi {
  _FakeApi() : super(Dio());

  UserProfile profile = const UserProfile(
    firstName: 'Mary Ann',
    lastName: 'Lee',
    email: 'mary@example.com',
    mobile: '9876543210',
    bio: 'Hello',
    imageUrl: '',
  );
  String? failure;
  int saves = 0;

  @override
  Future<UserProfile> fetchProfile() async => profile;

  @override
  Future<void> updateProfile(UserProfile changed) async {
    if (failure case final message?) throw ApiException(message);
    saves++;
    profile = changed;
  }
}

/// Answers every request with [body], and keeps what was sent.
class _FakeServer implements HttpClientAdapter {
  _FakeServer(this.body);

  final Object body;
  late RequestOptions request;
  String sent = '';

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    request = options;
    final bytes = <int>[];
    if (requestStream != null) await requestStream.forEach(bytes.addAll);
    sent = latin1.decode(bytes);
    return ResponseBody.fromString(
      jsonEncode(body),
      200,
      headers: {
        'content-type': ['application/json'],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

Future<void> _openProfile(WidgetTester tester, _FakeApi api, {bool signedIn = true}) => openScreen(
  tester,
  const ProfileScreen(),
  height: 1100,
  accessToken: signedIn ? 'token' : null,
  overrides: [
    profileApiProvider.overrideWithValue(api),
    myCoursesProvider.overrideWith((ref) async => const []),
  ],
);

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.tap(finder);
  await settle(tester);
}

Finder _field(String text) => find.widgetWithText(TextField, text);

void main() {
  testWidgets("edits the user's own details and saves them", (tester) async {
    final api = _FakeApi();
    await _openProfile(tester, api);
    expect(find.text('Mary Ann Lee'), findsOneWidget);
    expect(find.text('ML'), findsOneWidget, reason: 'initials, without a photo');

    await _tap(tester, find.text('Edit Profile'));
    expect(find.byType(EditProfileScreen), findsOneWidget);
    await tester.enterText(_field('Hello'), 'x' * 130);
    await tester.pump();
    expect(find.text('120/120'), findsOneWidget);

    await _tap(tester, find.text('Add Interest'));
    await _tap(tester, find.text('UI/UX'));
    await _tap(tester, find.text('Add Interest'));
    await _tap(tester, find.text('Marketing'));
    await _tap(tester, find.bySemanticsLabel('Remove UI/UX'));

    await _tap(tester, find.text('Save Changes'));
    expect(find.byType(EditProfileScreen), findsNothing);
    expect(find.text('Profile updated'), findsOneWidget);
    expect(api.profile.bio, 'x' * 120);
    expect(api.profile.firstName, 'Mary Ann', reason: 'an unchanged name keeps its split');
    expect(api.profile.lastName, 'Lee');
    expect(await SecureStorageService.readInterests(), ['Marketing']);
  });

  testWidgets('a new name shows on the profile', (tester) async {
    final api = _FakeApi();
    await _openProfile(tester, api);
    await _tap(tester, find.text('Edit Profile'));
    await tester.enterText(_field('Mary Ann Lee'), ' Ravi  Kumar Das ');
    await _tap(tester, find.text('Save Changes'));
    expect((api.profile.firstName, api.profile.lastName), ('Ravi', 'Kumar Das'));
    expect(find.text('Ravi Kumar Das'), findsOneWidget);
  });

  testWidgets('nothing is saved while something is wrong', (tester) async {
    final api = _FakeApi();
    await _openProfile(tester, api);
    await _tap(tester, find.text('Edit Profile'));

    await tester.enterText(_field('9876543210'), '123');
    await _tap(tester, find.text('Save Changes'));
    expect(find.text('Please enter a valid phone number.'), findsOneWidget);

    await tester.enterText(_field('123'), '+91 98765 43210');
    await tester.enterText(_field('Mary Ann Lee'), ' ');
    await _tap(tester, find.text('Save Changes'));
    expect(find.text('Please enter your name.'), findsOneWidget);
    expect(api.saves, 0);

    // The backend's own objection, with the form still there to correct.
    api.failure = 'Mobile already in use';
    await tester.enterText(_field(' '), 'Mary');
    await _tap(tester, find.text('Save Changes'));
    expect(find.text('Mobile already in use'), findsOneWidget);
    expect(_field('+91 98765 43210'), findsOneWidget);
  });

  testWidgets('the fields are as tall as in the design', (tester) async {
    await _openProfile(tester, _FakeApi());
    await _tap(tester, find.text('Edit Profile'));
    double height(String text) => tester
        .getSize(find.ancestor(of: _field(text), matching: find.byType(Container)).first)
        .height;
    for (final text in ['Mary Ann Lee', 'mary@example.com', '9876543210']) {
      expect(height(text), closeTo(36, 1), reason: text);
    }
    expect(height('Hello'), closeTo(95, 1));
  });

  testWidgets('the email is locked', (tester) async {
    await _openProfile(tester, _FakeApi());
    await _tap(tester, find.text('Edit Profile'));
    expect(tester.widget<TextField>(_field('mary@example.com')).readOnly, isTrue);
    await _tap(tester, _field('mary@example.com'));
    expect(find.text("Your email can't be changed here."), findsOneWidget);
  });

  testWidgets("a visitor sees the design's values and can't save", (tester) async {
    final api = _FakeApi();
    await _openProfile(tester, api, signedIn: false);
    expect(find.text('Aria Sharma'), findsOneWidget);
    await _tap(tester, find.text('Edit Profile'));
    expect(_field('ariasharma.3@gmail.com'), findsOneWidget);
    expect(find.text('55/120'), findsOneWidget);
    expect(find.text('Data Science'), findsOneWidget);
    await _tap(tester, find.text('Save Changes'));
    expect(find.text('Please sign in to save your profile.'), findsOneWidget);
    expect(api.saves, 0);
  });

  test('details and photo are sent the way the website sends them', () async {
    final server = _FakeServer({'data': 'user/new.png'});
    final api = ProfileApi(Dio()..httpClientAdapter = server);
    await api.updateProfile(const UserProfile(firstName: 'A', email: 'a@b.c'));
    expect((server.request.method, server.request.path), ('PATCH', '/user/profile'));
    expect(jsonDecode(server.sent), {
      'firstName': 'A',
      'lastName': '',
      'mobile': '',
      'bio': '',
      'imageUrl': '',
    });

    final dir = Directory.systemTemp.createTempSync();
    final file = File('${dir.path}/me.png')..writeAsBytesSync([1, 2, 3]);
    expect(await api.uploadPhoto(file.path), 'user/new.png');
    dir.deleteSync(recursive: true);
    expect((server.request.method, server.request.path), ('POST', '/upload'));
    expect(server.sent, contains('name="file"; filename="me.png"'));
    expect(server.sent, contains('content-type: image/png'));
    expect(server.sent, contains(RegExp(r'name="type"\s+image')));
  });

  test('an ended session on GraphQL counts as a 401', () async {
    final dio = Dio()
      ..httpClientAdapter = _FakeServer({
        'data': null,
        'errors': [
          {
            'message': 'UNAUTHENTICATED',
            'extensions': {'code': 'UNAUTHENTICATED'},
          },
        ],
      })
      ..interceptors.add(GraphqlAuthInterceptor());
    await expectLater(
      dio.post<dynamic>('/graphql'),
      throwsA(isA<DioException>().having((e) => e.response?.statusCode, 'status', 401)),
    );
  });
}
