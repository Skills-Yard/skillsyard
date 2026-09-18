import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:skillsyard/main.dart';

void main() {
  testWidgets('App launches to the onboarding screen', (WidgetTester tester) async {
    await tester.pumpWidget(const ProviderScope(child: SkillsYardApp()));

    expect(find.text('Take Video Courses'), findsOneWidget);
    expect(find.text('Browse'), findsOneWidget);
  });
}
