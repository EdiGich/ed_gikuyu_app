import 'dart:convert';
import 'dart:io';
import 'dart:ui' show CheckedState;

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gikuyu_app/data/app_database.dart';
import 'package:gikuyu_app/games/game_content.dart';
import 'package:gikuyu_app/grammar_path/grammar_path_data.dart';
import 'package:gikuyu_app/learning/learner_path.dart';
import 'package:gikuyu_app/lessons/reading_position.dart';
import 'package:gikuyu_app/providers.dart';
import 'package:gikuyu_app/screens/appearance_screen.dart';
import 'package:gikuyu_app/screens/backup_screen.dart';
import 'package:gikuyu_app/screens/chapter_screen.dart';
import 'package:gikuyu_app/screens/games_screen.dart';
import 'package:gikuyu_app/screens/lesson_screen.dart';
import 'package:gikuyu_app/screens/practice_screen.dart';
import 'package:gikuyu_app/theme/app_theme.dart';
import 'package:gikuyu_app/widgets/ui_kit.dart';

const _sizes = [(390.0, 1.0, false), (320.0, 2.0, true)];

Future<void> _settle(WidgetTester tester) async {
  for (var i = 0; i < 8; i++) {
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 80)));
    await tester.pump(const Duration(milliseconds: 50));
  }
}

Future<void> _scrollAll(WidgetTester tester) async {
  final scroll = find.byWidgetPredicate((w) => w is Scrollable && w.axisDirection == AxisDirection.down);
  if (scroll.evaluate().isEmpty) return;
  for (var i = 0; i < 10; i++) {
    await tester.drag(scroll.first, const Offset(0, -600), warnIfMissed: false);
    await tester.pump(const Duration(milliseconds: 50));
  }
}

Future<void> _pump(WidgetTester tester, Widget home, List<Override> overrides, (double, double, bool) size) async {
  final (width, scale, dark) = size;
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = Size(width, 860);
  addTearDown(tester.view.reset);
  await tester.pumpWidget(ProviderScope(overrides: overrides, child: MaterialApp(
    theme: dark ? AppTheme.dark() : AppTheme.light(),
    builder: (context, child) => MediaQuery(data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(scale)), child: child!),
    home: home,
  )));
  await _settle(tester);
}

void main() {
  late LearnerPath path;
  late Directory dir;
  setUpAll(() async {
    path = LearnerPath.fromJson(jsonDecode(await rootBundle.loadString('assets/curriculum/learner_path.json')) as Map<String, dynamic>);
  });
  setUp(() => dir = Directory.systemTemp.createTempSync('inner_screens'));
  tearDown(() => dir.deleteSync(recursive: true));

  List<Override> stores() => [
    learnerPathProvider.overrideWith((_) async => path),
    readingPositionsProvider.overrideWithValue(ReadingPositions(file: () async => File('${dir.path}/reading.json'))),
    grammarProgressProvider.overrideWith((_) => GrammarProgress(file: () async => File('${dir.path}/progress.json'))),
  ];

  for (final size in _sizes) {
    testWidgets('unit page fits at $size', (tester) async {
      final chapter = PathChapter.fromUnit(path.units.first);
      await _pump(tester, ChapterScreen(chapter: chapter), stores(), size);
      expect(find.byKey(const ValueKey('chapter_hero')), findsOneWidget);
      await _scrollAll(tester);
      expect(find.byKey(const ValueKey('chapter_lessons')), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('every page of a lesson fits at $size', (tester) async {
      await _pump(tester, const LessonScreen(lessonId: 'greetings-hello'), stores(), size);
      expect(find.byKey(const ValueKey('lesson_hero')), findsOneWidget);
      await _scrollAll(tester);
      final lesson = path.lesson('greetings-hello')!;
      for (var page = 1; page < lesson.pageCount; page++) {
        await tester.tap(find.text('Next'));
        await tester.pumpAndSettle();
        if (page == 1) expect(find.byKey(const ValueKey('lesson_item')), findsOneWidget);
        if (page == lesson.pageCount - 1) expect(find.byKey(const ValueKey('lesson_finish')), findsOneWidget);
        if (page == lesson.items.length + 1) {
          // Answer the first quick-check question and see the tick and cross.
          // Scroll the page itself (not the pager) until an answer can be tapped.
          final answer = find.byType(AnswerTile).hitTestable();
          for (var i = 0; i < 6 && answer.evaluate().isEmpty; i++) {
            await tester.drag(find.text('What does it mean?'), const Offset(0, -150), warnIfMissed: false);
            await tester.pumpAndSettle();
          }
          await tester.tap(answer.first);
          await tester.pump();
          expect(find.byWidgetPredicate((w) => w is AnswerTile && w.look == AnswerLook.correct), findsWidgets);
        }
        await _scrollAll(tester);
        expect(tester.takeException(), isNull, reason: 'page $page');
      }
    });

    testWidgets('practice setup fits at $size', (tester) async {
      final db = AppDatabase.forTesting(NativeDatabase.memory());
      addTearDown(db.close);
      await _pump(tester, const PracticeScreen(standalone: true), [...stores(), dbProvider.overrideWithValue(db)], size);
      final list = find.byType(ListView).first;
      await tester.dragUntilVisible(find.byKey(const ValueKey('practice_sources')), list, const Offset(0, -200));
      // The label reads "Loading…" until the practice stores answer.
      await tester.dragUntilVisible(find.byType(ArrowPillButton), list, const Offset(0, -200));
      expect(find.byType(ArrowPillButton), findsOneWidget);
      await _scrollAll(tester);
      expect(tester.takeException(), isNull);
    });

    testWidgets('backup page fits at $size', (tester) async {
      await _pump(tester, const BackupScreen(), const [], size);
      expect(find.byKey(const ValueKey('backup_hero')), findsOneWidget);
      await _scrollAll(tester);
      expect(find.text('Validate and restore on restart'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('appearance page fits and marks the chosen theme at $size', (tester) async {
      await _pump(tester, const AppearanceScreen(), const [], size);
      final handle = tester.ensureSemantics();
      // Light is the app's default appearance.
      final light = find.byWidgetPredicate((w) => w is SelectRow && w.title == 'Light');
      await tester.dragUntilVisible(light, find.byType(ListView).first, const Offset(0, -200));
      expect(tester.getSemantics(light).flagsCollection.isChecked, CheckedState.isTrue);
      expect(tester.widget<SelectRow>(light).selected, isTrue);
      await _scrollAll(tester);
      expect(find.byKey(const ValueKey('appearance_preview')), findsOneWidget);
      expect(tester.takeException(), isNull);
      handle.dispose();
    });

    testWidgets('a game round and its finish card fit at $size', (tester) async {
      await _pump(tester, gamePlayForTest(GameMode.proverbs, const [
        GameRound('What does this proverb mean?\nMũthĩni ndakinyagĩrwo nĩ mũkũthi', 'A poor person catches up with the hasty one.',
          ['Respect is given to those who show respect.', 'A poor person catches up with the hasty one.', 'Trying is succeeding.', 'Household disputes are no reason to cut kin.']),
      ]), const [], size);
      final wrong = find.text('Respect is given to those who show respect.');
      await tester.dragUntilVisible(wrong, find.byType(ListView).first, const Offset(0, -150));
      await tester.pumpAndSettle();
      await tester.tap(wrong);
      await tester.pump();
      expect(find.byWidgetPredicate((w) => w is AnswerTile && w.look == AnswerLook.wrong), findsOneWidget);
      expect(find.byWidgetPredicate((w) => w is AnswerTile && w.look == AnswerLook.correct), findsOneWidget);
      await tester.dragUntilVisible(find.byType(ResultTile), find.byType(ListView).first, const Offset(0, -150));
      expect(find.byType(ResultTile), findsOneWidget);
      await tester.dragUntilVisible(find.text('Finish'), find.byType(ListView).first, const Offset(0, -200));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Finish'));
      await _settle(tester);
      expect(find.byKey(const ValueKey('game_finish')), findsOneWidget);
      await _scrollAll(tester);
      expect(tester.takeException(), isNull);
    });
  }
}
