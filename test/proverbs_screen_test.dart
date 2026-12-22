import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gikuyu_app/proverbs/proverbs_data.dart';
import 'package:gikuyu_app/screens/proverbs_screen.dart';
import 'package:gikuyu_app/theme/app_theme.dart';

const _proverbs = [
  Proverb(id: 1, kikuyu: 'Agĩkũyũ moĩ kũhitha ndĩa, matiũĩ kũhitha ũhoro',
    meaning: 'The Kikuyu know how to hide their quiver, but not their secrets.',
    wordByWord: [WordByWordEntry(word: 'Agĩkũyũ', translation: 'Kikuyu people'), WordByWordEntry(word: 'ndĩa', translation: 'quiver / arms')]),
  Proverb(id: 2, kikuyu: 'Second proverb text', meaning: 'Second meaning.'),
  Proverb(id: 3, kikuyu: 'Third proverb text', meaning: 'Third meaning.'),
];

Future<void> _pump(WidgetTester tester, {double width = 390, double scale = 1, bool dark = false}) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = Size(width, 760);
  addTearDown(tester.view.reset);
  final dir = Directory.systemTemp.createTempSync('proverb_favs');
  await tester.pumpWidget(ProviderScope(overrides: [
    proverbsProvider.overrideWith((_) async => _proverbs),
    proverbFavoritesProvider.overrideWith((_) => ProverbFavorites(file: () async => File('${dir.path}/f.json'))),
  ], child: MaterialApp(
    theme: dark ? AppTheme.dark() : AppTheme.light(),
    builder: (context, child) => MediaQuery(data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(scale)), child: child!),
    home: const ProverbsScreen(),
  )));
  await tester.pumpAndSettle();
}

void main() {
  for (final (width, scale, dark) in [(390.0, 1.0, false), (320.0, 2.0, false), (320.0, 2.0, true)]) {
    testWidgets('proverb card fits without overflow at ($width, $scale, dark: $dark)', (tester) async {
      await _pump(tester, width: width, scale: scale, dark: dark);
      expect(tester.takeException(), isNull);
      expect(find.text(_proverbs[0].kikuyu), findsOneWidget);
      expect(find.text(_proverbs[0].meaning), findsOneWidget, reason: 'the meaning is on the card front');
      expect(find.textContaining('Kikuyu people', findRichText: true), findsOneWidget,
        reason: 'word by word is on the card front');
      expect(find.text('1 OF 3'), findsOneWidget);
    });
  }

  testWidgets('the card has share and copy, and no See more sheet', (tester) async {
    await _pump(tester);
    expect(find.text('See more'), findsNothing);
    expect(find.text('WORD BY WORD'), findsOneWidget);
    expect(find.byTooltip('Share proverb'), findsOneWidget);
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform, (_) async => null);
    addTearDown(() => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform, null));
    await tester.tap(find.byTooltip('Copy proverb and meaning'));
    await tester.pumpAndSettle();
    expect(find.text('Copied. Paste it into a web search to read more.'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('heart favourites the card; Next and Previous move through the deck', (tester) async {
    await _pump(tester);
    await tester.tap(find.byTooltip('Add to favourites'));
    await tester.pump();
    expect(find.byTooltip('Remove from favourites'), findsOneWidget);
    expect(find.text('Favourites 1'), findsOneWidget);

    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();
    expect(find.text('Second proverb text'), findsOneWidget);
    await tester.tap(find.text('Previous'));
    await tester.pumpAndSettle();
    expect(find.text(_proverbs[0].kikuyu), findsOneWidget);
  });
}
