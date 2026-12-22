import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gikuyu_app/idioms/idioms_data.dart';
import 'package:gikuyu_app/screens/idioms_screen.dart';
import 'package:gikuyu_app/theme/app_theme.dart';
import 'package:gikuyu_app/widgets/ui_kit.dart';

IdiomBook _book() => decodeIdioms(File('assets/idioms/idioms.json').readAsStringSync());

void main() {
  test('every idiom is complete, unique and in a known theme', () {
    final raw = File('assets/idioms/idioms.json').readAsStringSync();
    final book = _book();
    expect(book.idioms.length, greaterThanOrEqualTo(50));
    // decodeIdioms drops unknown themes, so nothing may be dropped.
    expect(book.idioms.length, RegExp(r'"theme":').allMatches(raw).length);
    expect(book.idioms.map((i) => i.id).toSet().length, book.idioms.length);
    expect(book.idioms.map((i) => i.kikuyu).toSet().length, book.idioms.length);
    for (final i in book.idioms) {
      expect(i.kikuyu.trim(), isNotEmpty);
      expect(i.literal.trim(), isNotEmpty);
      expect(i.meaning.trim(), isNotEmpty);
      expect(i.note.trim(), isNotEmpty);
      expect(i.exampleEnglish != null, i.example != null, reason: 'example ${i.id} needs both languages');
    }
    for (final t in book.themes) {
      expect(book.idioms.where((i) => i.theme == t.id), isNotEmpty, reason: t.id);
    }
    expect(book.source, contains('Munyu'));
  });

  test('the idiom of the day changes daily and stays put within a day', () {
    final book = _book();
    expect(book.ofTheDay(DateTime(2026, 12, 22, 6)).id, book.ofTheDay(DateTime(2026, 12, 22, 23)).id);
    expect(book.ofTheDay(DateTime(2026, 12, 22)).id, isNot(book.ofTheDay(DateTime(2026, 12, 23)).id));
  });

  for (final (width, scale, dark) in [(390.0, 1.0, false), (320.0, 2.0, true)]) {
    testWidgets('idioms page works at ($width, $scale, dark: $dark)', (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = Size(width, 860);
      addTearDown(tester.view.reset);
      final book = _book();
      await tester.pumpWidget(ProviderScope(
        overrides: [idiomsProvider.overrideWith((_) async => book)],
        child: MaterialApp(theme: dark ? AppTheme.dark() : AppTheme.light(),
          builder: (context, child) => MediaQuery(data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(scale)), child: child!),
          home: IdiomsScreen(now: DateTime(2026, 12, 22))),
      ));
      await tester.pumpAndSettle();
      final today = book.ofTheDay(DateTime(2026, 12, 22));
      expect(find.byKey(const Key('idiom_of_the_day')), findsOneWidget);
      expect(find.descendant(of: find.byKey(const Key('idiom_of_the_day')), matching: find.text(today.kikuyu)), findsOneWidget);

      // Guess first, then reveal.
      expect(find.byKey(const Key('idiom_of_the_day_meaning')), findsNothing);
      final reveal = find.descendant(of: find.byKey(const Key('idiom_of_the_day')), matching: find.byType(ArrowPillButton));
      await tester.ensureVisible(reveal);
      await tester.pumpAndSettle();
      await tester.tap(reveal);
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('idiom_of_the_day_meaning')), findsOneWidget);

      // Filter to one theme: only its idioms remain.
      final unity = book.idioms.where((i) => i.theme == 'unity').toList();
      final chips = find.byKey(const Key('idiom_themes'));
      await tester.dragUntilVisible(chips, find.byKey(const Key('idioms_list')), const Offset(0, -150));
      await tester.pumpAndSettle();
      final chip = find.descendant(of: chips, matching: find.widgetWithText(ChoiceChip, 'Unity'));
      await tester.dragUntilVisible(chip, chips, const Offset(-120, 0));
      await tester.tap(chip);
      await tester.pumpAndSettle();
      final list = find.byKey(const Key('idioms_list'));
      final first = find.byKey(Key('idiom_${unity.first.id}'));
      await tester.dragUntilVisible(first, list, const Offset(0, -200));
      await tester.pumpAndSettle();
      expect(find.byKey(Key('idiom_${book.idioms.firstWhere((i) => i.theme == 'feelings').id}')), findsNothing);

      // Tap to open the story behind it.
      expect(find.text(unity.first.note), findsNothing);
      await tester.tap(first);
      await tester.pumpAndSettle();
      expect(find.text(unity.first.note), findsOneWidget);

      // Scroll to the end: the source credit is there and nothing overflowed.
      await tester.dragUntilVisible(find.byKey(const Key('idioms_source')), list, const Offset(0, -300));
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('every idiom card fits at 320 px with large text', (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(320, 860);
    addTearDown(tester.view.reset);
    await tester.pumpWidget(ProviderScope(
      overrides: [idiomsProvider.overrideWith((_) async => _book())],
      child: MaterialApp(theme: AppTheme.dark(),
        builder: (context, child) => MediaQuery(data: MediaQuery.of(context).copyWith(textScaler: const TextScaler.linear(2)), child: child!),
        home: const IdiomsScreen()),
    ));
    await tester.pumpAndSettle();
    final list = find.byKey(const Key('idioms_list'));
    for (var i = 0; i < 80; i++) {
      await tester.drag(list, const Offset(0, -500), warnIfMissed: false);
      await tester.pump();
    }
    expect(find.byKey(const Key('idioms_source')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
