import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:skillsyard/features/questionnaire/career_goal_screen.dart';
import 'package:skillsyard/features/splash/splash_screen.dart';

import 'design_harness.dart';

void main() {
  testWidgets('App launches to the career goal screen when signed out', (tester) async {
    FlutterSecureStorage.setMockInitialValues({});
    await openScreen(tester, const SplashScreen(), height: 874);
    await tester.pump(const Duration(seconds: 3));
    await settle(tester);

    expect(find.byType(CareerGoalScreen), findsOneWidget);
    // It is the first screen: there is nothing to go back to.
    expect(find.byType(BackButton), findsNothing);
  });
}
