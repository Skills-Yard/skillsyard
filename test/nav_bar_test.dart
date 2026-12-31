import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:skillsyard/features/home/main_shell.dart';
import 'package:skillsyard/features/home/widgets/home_nav_bar.dart';
import 'package:skillsyard/features/my_learning/provider/my_courses_provider.dart';

import 'design_harness.dart';

const _tabs = ['Home', 'Learnings', 'Explore', 'Profile'];

Finder _tab(String label) => find.descendant(
  of: find.byType(HomeNavBar),
  matching: find.byWidgetPredicate((w) => w is Semantics && w.properties.label == label),
);

ColorFilter _filter(WidgetTester tester, String label) => tester
    .widget<ColorFiltered>(find.descendant(of: _tab(label), matching: find.byType(ColorFiltered)))
    .colorFilter;

void main() {
  testWidgets('every tab has the same bar, with its own icon in colour', (tester) async {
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
        final selected = tab == label;
        final inColour =
            _filter(tester, tab) !=
            _filter(tester, _tabs.firstWhere((t) => t != label && t != tab));
        expect(inColour, selected, reason: '$tab on $label');
        expect(
          find.descendant(of: _tab(tab), matching: find.text(tab)),
          selected ? findsOneWidget : findsNothing,
        );
        expect(tester.getSize(_tab(tab)).width, selected ? 126 : 58);
      }
    }
    semantics.dispose();
  });
}
