import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
// ignore: implementation_imports
import 'package:google_fonts/src/google_fonts_base.dart' as google_fonts;
import 'package:skillsyard/features/home/data/catalog_api.dart';
import 'package:skillsyard/features/home/provider/catalog_provider.dart';
import 'package:skillsyard/features/home/provider/promotional_campaign_provider.dart';
import 'package:skillsyard/features/wishlist/provider/wishlist_provider.dart';

/// Tests have no network: any font file will do in place of the real ones.
class _FontManifest implements AssetManifest {
  @override
  List<String> listAssets() => [
    for (final family in ['LeagueSpartan', 'Poppins', 'LilitaOne', 'Inter', 'PlusJakartaSans'])
      for (final weight in ['Regular', 'Italic', 'Medium', 'SemiBold', 'Bold', 'ExtraBold'])
        'google_fonts/$family-$weight.ttf',
  ];

  @override
  List<AssetMetadata>? getAssetVariants(String key) => null;
}

/// Shows [screen] on a phone tall enough to hold a whole page.
Future<void> openScreen(
  WidgetTester tester,
  Widget screen, {
  double height = 5000,
  String? accessToken,
  List<Override> overrides = const [],
}) async {
  FlutterSecureStorage.setMockInitialValues({'access_token': ?accessToken});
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
  tester.view.physicalSize = Size(402, height);
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        catalogProvider.overrideWith((ref) async => const Catalog(categories: [], courses: [])),
        activePromoBannersProvider.overrideWith((ref) async => const []),
        wishlistIdsProvider.overrideWith((ref) async => <String>{}),
        ...overrides,
      ],
      child: MaterialApp(home: screen),
    ),
  );
  await settle(tester);
}

/// Some animations never stop, so pumpAndSettle would not return.
Future<void> settle(WidgetTester tester) async {
  for (var i = 0; i < 4; i++) {
    await tester.pump(const Duration(milliseconds: 400));
  }
}
