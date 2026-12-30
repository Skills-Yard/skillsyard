import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:skillsyard/features/home/main_shell.dart';
import 'package:skillsyard/features/home/widgets/home_nav_bar.dart';
import 'package:skillsyard/features/my_learning/provider/my_courses_provider.dart';

import 'design_harness.dart';

const _tabs = ['Home', 'Explore', 'Learning', 'Profile'];

Finder _tab(String label) => find.descendant(
  of: find.byType(HomeNavBar),
  matching: find.byWidgetPredicate((w) => w is Semantics && w.properties.label == label),
);

Finder _image(String name) => find.descendant(
  of: find.byType(HomeNavBar),
  matching: find.byWidgetPredicate(
    (w) =>
        w is Image &&
        w.image is AssetImage &&
        (w.image as AssetImage).assetName == 'assets/images/nav/$name.png',
  ),
);

void main() {
  testWidgets('every tab has the same bar, with its own coloured icon', (tester) async {
    await openScreen(
      tester,
      const MainShell(),
      height: 874,
      overrides: [myCoursesProvider.overrideWith((ref) async => [])],
    );
    final semantics = tester.ensureSemantics();
    for (final (index, label) in _tabs.indexed) {
      await tester.tap(_tab(label));
      await settle(tester);
      expect(tester.widget<IndexedStack>(find.byType(IndexedStack).first).index, index);
      for (final tab in _tabs) {
        final icon = tab.toLowerCase();
        final selected = tab == label;
        expect(_image('${icon}_active'), selected ? findsOneWidget : findsNothing);
        expect(_image(icon), selected ? findsNothing : findsOneWidget);
        expect(tester.getSize(_tab(tab)).width, selected ? 126 : 58);
      }
    }
    semantics.dispose();
  });
}
