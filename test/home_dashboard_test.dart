import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gikuyu_app/games/game_progress.dart';
import 'package:gikuyu_app/idioms/idioms_data.dart';
import 'package:gikuyu_app/knowledge/knowledge_index.dart';
import 'package:gikuyu_app/knowledge/personal_library.dart';
import 'package:gikuyu_app/learning/learning_providers.dart';
import 'package:gikuyu_app/learning/learning_summary.dart';
import 'package:gikuyu_app/lessons/study_content.dart';
import 'package:gikuyu_app/proverbs/proverbs_data.dart';
import 'package:gikuyu_app/screens/home_screen.dart';
import 'package:gikuyu_app/screens/songs_screen.dart';
import 'package:gikuyu_app/theme/app_theme.dart';

const _longWord = 'mũthĩnjĩrĩrĩa';
const _longMeaning = 'A deliberately long display-only fixture for checking wrapping and card padding.';
const _study = StudyContent({'fixture:0': [TeachingCard(kind: 'pair', form: _longWord,
  meaning: _longMeaning, evidence: 'layout fixture')]}, []);
const _summary = LearningSummary(totalTopics: 184, learnedTopics: 2, completedSessions: 0,
  answered: 0, correct: 0, todayAnswers: 0, due: 0, savedNotes: 0, tutorTurns: 0,
  activeDays: {}, week: [], reviews: [], resumeTopic: null, resumePage: null,
  incompleteSession: null, unattributed: 0, warnings: []);

void main() {
  test('Shared streak includes distinct local learning days', () {
    const rewards = GameProgress({'first': (day: '2026-12-17', xp: 50, perfect: true)});
    expect(rewards.learningStreak(now: DateTime(2026, 12, 18), additionalDays: {'2026-12-16', '2026-12-17', '2026-12-18'}), 3);
  });

  for (final configuration in [(390.0, 1.0, false), (320.0, 1.0, true), (320.0, 2.0, true)]) {
    testWidgets('Home tiles stay inside padding at $configuration', (tester) async {
      final (width, scale, dark) = configuration;
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = Size(width, 1100);
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await tester.pumpWidget(ProviderScope(overrides: [
        learningSummaryProvider.overrideWith((_) async => _summary),
        gameProgressProvider.overrideWith((_) async => const GameProgress({})),
        personalLibraryProvider.overrideWith((_) async => const PersonalLibrary({}, {})),
        studyContentProvider.overrideWith((_) async => _study),
        knowledgeProvider.overrideWith((_) async => KnowledgeIndex(_study)),
        proverbsProvider.overrideWith((_) async => const [Proverb(id: 1, kikuyu: 'Fixture', meaning: 'Fixture')]),
        idiomsProvider.overrideWith((_) async => decodeIdioms(File('assets/idioms/idioms.json').readAsStringSync())),
      ], child: MaterialApp(theme: dark ? AppTheme.dark() : AppTheme.light(),
        builder: (context, child) => MediaQuery(data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(scale)), child: child!),
        home: Scaffold(body: HomeScreen(onGoTo: (_) {})))));
      await tester.pumpAndSettle();
      expect(find.byTooltip('Settings'), findsOneWidget);
      final word = find.byKey(const Key('home_daily_word'));
      final thimo = find.byKey(const Key('home_thimo'));
      final scroll = find.byType(Scrollable).first;
      await tester.scrollUntilVisible(word, 150, scrollable: scroll);
      await tester.pumpAndSettle();
      expect(find.text(_longWord), findsOneWidget);
      expect(find.text('Discover proverb'), findsNothing);
      expect(find.byIcon(Icons.person_outline), findsNothing);
      void checkPadding(Finder tile) {
        final bounds = tester.getRect(tile);
        final descendants = find.descendant(of: tile, matching: find.byType(Text));
        for (var i = 0; i < descendants.evaluate().length; i++) {
          final text = tester.getRect(descendants.at(i));
          expect(text.left, greaterThanOrEqualTo(bounds.left + 13));
          expect(text.right, lessThanOrEqualTo(bounds.right - 13));
          expect(text.top, greaterThanOrEqualTo(bounds.top + 13));
          expect(text.bottom, lessThanOrEqualTo(bounds.bottom - 13));
        }
      }
      checkPadding(word);
      await tester.scrollUntilVisible(thimo, 150, scrollable: scroll);
      await tester.pumpAndSettle();
      expect(find.text('Thimo \u00b7 Proverbs', findRichText: true), findsOneWidget);
      final heading = tester.widget<Text>(find.text('Thimo \u00b7 Proverbs'));
      final spans = (heading.textSpan! as TextSpan).children!;
      expect((spans.first as TextSpan).style!.fontWeight, FontWeight.bold);
      expect((spans.last as TextSpan).style!.fontWeight, FontWeight.normal);
      checkPadding(thimo);
      if (scale == 1.0) {
        expect(tester.getRect(word).top, closeTo(tester.getRect(thimo).top, 1));
        expect(tester.getSize(word).height, closeTo(tester.getSize(thimo).height, 1));
      }
      final songs = find.byKey(const Key('home_nyimbo'));
      await tester.scrollUntilVisible(songs, 150, scrollable: scroll);
      await tester.pumpAndSettle();
      expect(find.text('Nyĩmbo \u00b7 Gospel songs', findRichText: true), findsOneWidget);
      checkPadding(songs);
      final songsHeight = tester.getSize(songs).height;
      final ciugo = find.byKey(const Key('home_ciugo'));
      await tester.scrollUntilVisible(ciugo, 150, scrollable: scroll);
      await tester.pumpAndSettle();
      expect(find.text('Ciugo \u00b7 Idioms', findRichText: true), findsOneWidget);
      expect(find.textContaining('Today: '), findsOneWidget);
      checkPadding(ciugo);
      // The idioms tile never grows taller than the songs tile (the test font wraps the songs subtitle).
      expect(tester.getSize(ciugo).height, lessThanOrEqualTo(songsHeight + 1));
      // Below the sideways games, above "Read today".
      final readToday = find.text('Read today');
      await tester.scrollUntilVisible(readToday, 150, scrollable: scroll);
      await tester.pumpAndSettle();
      expect(tester.getRect(ciugo).bottom, lessThan(tester.getRect(readToday).top));
      final games = find.text('Take a playful break');
      if (games.evaluate().isNotEmpty) expect(tester.getRect(games).bottom, lessThan(tester.getRect(ciugo).top));
      await tester.scrollUntilVisible(songs, -150, scrollable: scroll);
      await tester.pumpAndSettle();
      await tester.tap(songs);
      await tester.pumpAndSettle();
      expect(find.byType(SongsScreen), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }
}