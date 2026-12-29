import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
// ignore: implementation_imports
import 'package:google_fonts/src/google_fonts_base.dart' as google_fonts;
import 'package:skillsyard/features/home/data/catalog_api.dart';
import 'package:skillsyard/features/home/main_shell.dart';
import 'package:skillsyard/features/home/provider/catalog_provider.dart';

/// Tests have no network: any font file will do in place of the real ones.
class _FontManifest implements AssetManifest {
  @override
  List<String> listAssets() => [
    for (final family in ['LeagueSpartan', 'Inter'])
      for (final weight in [
        'Regular',
        'Medium',
        'SemiBold',
        'Bold',
        'ExtraBold',
        'ExtraBoldItalic',
      ])
        'google_fonts/$family-$weight.ttf',
  ];

  @override
  List<AssetMetadata>? getAssetVariants(String key) => null;
}

Future<void> _open(WidgetTester tester) async {
  const assets = 'build/unit_test_assets';
  google_fonts.assetManifest = _FontManifest();
  tester.binding.defaultBinaryMessenger.setMockMessageHandler('flutter/assets', (message) async {
    final key = Uri.decodeFull(const StringCodec().decodeMessage(message)!);
    final file = File(
      key.startsWith('google_fonts/') ? '$assets/fonts/MaterialIcons-Regular.otf' : '$assets/$key',
    );
    return file.existsSync() ? ByteData.sublistView(file.readAsBytesSync()) : null;
  });
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = const Size(402, 874);
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        catalogProvider.overrideWith((ref) async => const Catalog(categories: [], courses: [])),
      ],
      child: const MaterialApp(home: MainShell()),
    ),
  );
  await _settle(tester);
}

/// The promo carousel never stops, so pumpAndSettle would not return.
Future<void> _settle(WidgetTester tester) async {
  await tester.pump();
  await tester.pump(const Duration(seconds: 1));
}

/// Unmounts the page, ending the carousel's timer.
Future<void> _close(WidgetTester tester) => tester.pumpWidget(const SizedBox());

void main() {
  const pages = {
    'Code &\nDevelopment': ('UNLEASH THE DEV MODE', 'Cybersecurity'),
    'Data &\nAI': ('POWER UP WITH AI', 'Generative\nAI'),
    'Digital\nMarketing': ('OWN THE SPOTLIGHT', 'Brand\nMarketing'),
    'Design &\nCreative': ('THE CREATIVE CROWD', 'UI/UX\nDesign'),
  };

  for (final MapEntry(key: tile, value: (heading, topic)) in pages.entries) {
    testWidgets('the ${tile.replaceAll('\n', ' ')} tile opens its page', (tester) async {
      await _open(tester);
      expect(find.text('THE CROWD FAVOURITES'), findsOneWidget);
      expect(find.text('All'), findsNothing, reason: 'the home page has no tabs');

      await tester.tap(find.text(tile));
      await _settle(tester);
      expect(find.text(heading), findsOneWidget);
      expect(find.text(topic), findsOneWidget);
      expect(find.text('THE CROWD FAVOURITES'), findsNothing);
      await _close(tester);
    });
  }

  testWidgets('tabs switch pages, and All returns to the home page', (tester) async {
    await _open(tester);
    await tester.tap(find.text('Code &\nDevelopment'));
    await _settle(tester);

    for (final (tab, heading) in [
      ('Data & AI', 'POWER UP WITH AI'),
      ('Marketing', 'OWN THE SPOTLIGHT'),
      ('Design', 'THE CREATIVE CROWD'),
      ('Code', 'UNLEASH THE DEV MODE'),
    ]) {
      await tester.tap(find.text(tab));
      await _settle(tester);
      expect(find.text(heading), findsOneWidget);
    }

    await tester.tap(find.text('All'));
    await _settle(tester);
    expect(find.text('THE CROWD FAVOURITES'), findsOneWidget);
    expect(find.text('All'), findsNothing);
    await _close(tester);
  });

  testWidgets('the tabs stay at the top while a category page scrolls', (tester) async {
    await _open(tester);
    await tester.tap(find.text('Code &\nDevelopment'));
    await _settle(tester);

    // The pinned copy is the last one in the tree.
    await tester.drag(find.byType(SingleChildScrollView).first, const Offset(0, -400));
    await _settle(tester);
    final tab = find.text('Marketing').last;
    final place = tester.getCenter(tab);
    expect(place.dy, inInclusiveRange(0, 200));

    await tester.drag(find.byType(SingleChildScrollView).first, const Offset(0, -400));
    await _settle(tester);
    expect(tester.getCenter(tab), place);

    // And it still works there: the new page opens at its top.
    await tester.tap(tab);
    await _settle(tester);
    expect(find.text('OWN THE SPOTLIGHT'), findsOneWidget);
    expect(find.text('Marketing'), findsOneWidget);
    await _close(tester);
  });

  testWidgets('back on a category page returns to the home page', (tester) async {
    await _open(tester);
    await tester.tap(find.text('Digital\nMarketing'));
    await _settle(tester);

    await tester.binding.handlePopRoute();
    await _settle(tester);
    expect(find.text('THE CROWD FAVOURITES'), findsOneWidget);
    expect(find.text('Press back again to exit'), findsNothing);
    await _close(tester);
  });
}
