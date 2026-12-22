import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gikuyu_app/data/app_database.dart';
import 'package:gikuyu_app/games/game_progress.dart';
import 'package:gikuyu_app/grammar_path/grammar_path_data.dart';
import 'package:gikuyu_app/knowledge/personal_library.dart';
import 'package:gikuyu_app/learning/learning_providers.dart';
import 'package:gikuyu_app/learning/learning_summary.dart';
import 'package:gikuyu_app/lessons/reading_position.dart';
import 'package:gikuyu_app/providers.dart';
import 'package:gikuyu_app/screens/games_screen.dart';
import 'package:gikuyu_app/screens/lessons_screen.dart';
import 'package:gikuyu_app/screens/library_screen.dart';
import 'package:gikuyu_app/screens/progress_screen.dart';
import 'package:gikuyu_app/screens/settings_screen.dart';
import 'package:gikuyu_app/theme/app_theme.dart';

const _summary = LearningSummary(totalTopics: 58, learnedTopics: 3, completedSessions: 2,
  answered: 14, correct: 11, todayAnswers: 4, due: 2, savedNotes: 0, tutorTurns: 1,
  activeDays: {}, week: ['2026-12-16', '2026-12-17', '2026-12-18', '2026-12-19', '2026-12-20', '2026-12-21', '2026-12-22'],
  reviews: [], resumeTopic: null, resumePage: null, incompleteSession: null, unattributed: 0, warnings: []);

/// Each restyled screen, with the stores that touch the disk or database replaced.
final _screens = <String, (Widget, List<Override> Function(Directory))>{
  'Lessons': (const LessonsScreen(), (dir) => [
    readingPositionsProvider.overrideWithValue(ReadingPositions(file: () async => File('${dir.path}/reading.json'))),
    grammarProgressProvider.overrideWith((_) => GrammarProgress(file: () async => File('${dir.path}/progress.json'))),
  ]),
  'Progress': (const ProgressScreen(), (_) => [
    learningSummaryProvider.overrideWith((_) async => _summary),
    gameProgressProvider.overrideWith((_) async => const GameProgress({})),
    savedNotesProvider.overrideWith((_) => Stream.value(const <SavedTutorNote>[])),
  ]),
  'Games': (GamesScreen(), (_) => [
    learningSummaryProvider.overrideWith((_) async => _summary),
    gameProgressProvider.overrideWith((_) async => const GameProgress({})),
  ]),
  'Library': (const LibraryScreen(), (_) => [
    personalLibraryProvider.overrideWith((_) async => const PersonalLibrary({}, {})),
  ]),
  'Settings': (const SettingsScreen(), (_) => []),
};

void main() {
  for (final entry in _screens.entries) {
    for (final (width, scale, dark) in [(390.0, 1.0, false), (320.0, 2.0, true)]) {
      testWidgets('${entry.key} fits and scrolls at ($width, $scale, dark: $dark)', (tester) async {
        tester.view.devicePixelRatio = 1;
        tester.view.physicalSize = Size(width, 900);
        addTearDown(tester.view.reset);
        final dir = Directory.systemTemp.createTempSync('redesign_test');
        addTearDown(() => dir.deleteSync(recursive: true));
        final (screen, overrides) = entry.value;
        await tester.pumpWidget(ProviderScope(overrides: overrides(dir), child: MaterialApp(
          theme: dark ? AppTheme.dark() : AppTheme.light(),
          builder: (context, child) => MediaQuery(data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(scale)), child: child!),
          home: Scaffold(body: screen),
        )));
        // Let the asset-backed providers load for real.
        for (var i = 0; i < 10; i++) {
          await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 100)));
          await tester.pump(const Duration(milliseconds: 50));
        }
        expect(tester.takeException(), isNull);
        final scroll = find.byType(Scrollable);
        if (scroll.evaluate().isNotEmpty) {
          for (var i = 0; i < 12; i++) {
            await tester.drag(scroll.first, const Offset(0, -600), warnIfMissed: false);
            await tester.pump(const Duration(milliseconds: 50));
          }
        }
        expect(tester.takeException(), isNull);
      });
    }
  }
}
