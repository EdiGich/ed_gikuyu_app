import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gikuyu_app/data/app_database.dart';
import 'package:gikuyu_app/grammar_path/grammar_path_data.dart';
import 'package:gikuyu_app/learning/learner_path.dart';
import 'package:gikuyu_app/lessons/lesson_data.dart';
import 'package:gikuyu_app/lessons/reading_position.dart';
import 'package:gikuyu_app/lessons/study_content.dart';
import 'package:gikuyu_app/screens/chapter_screen.dart';
import 'package:gikuyu_app/screens/home_screen.dart' show taughtWords, storyOfTheDay;
import 'package:gikuyu_app/knowledge/knowledge_index.dart';
import 'package:gikuyu_app/screens/lesson_screen.dart';
import 'package:gikuyu_app/screens/lessons_screen.dart';
import 'package:gikuyu_app/services/practice_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late LearnerPath path;
  late StudyContent study;
  late LessonBundle bundle;

  setUpAll(() async {
    path = LearnerPath.fromJson(jsonDecode(await rootBundle.loadString('assets/curriculum/learner_path.json')) as Map<String, dynamic>);
    study = StudyContent.fromJson(jsonDecode(await rootBundle.loadString('assets/lessons/study_content.json')) as Map<String, dynamic>);
    bundle = LessonBundle.fromJson(jsonDecode(await rootBundle.loadString('assets/lessons/lessons.json')) as Map<String, dynamic>);
  });

  test('curriculum starts with everyday language and has unique lesson ids', () {
    expect(path.units.first.id, 'greetings');
    expect(path.units.last.id, 'stories');
    final ids = path.lessons.map((l) => l.id).toList();
    expect(ids.toSet().length, ids.length);
    for (final lesson in path.lessons) {
      expect(lesson.items.length, greaterThanOrEqualTo(3), reason: lesson.id);
      expect(lesson.objective, isNotEmpty, reason: lesson.id);
      expect(lesson.tip, isNotEmpty, reason: lesson.id);
    }
  });

  test('every grammar-sourced item exists, and unchanged ones match the grammar exactly', () {
    for (final lesson in path.lessons) {
      for (final item in lesson.items) {
        expect(const {'source', 'adapted', 'drafted', 'asb'}, contains(item.status), reason: item.kikuyu);
        if (item.status == 'asb') {
          expect(lesson.credit, isNotNull, reason: lesson.id);
          expect(item.source, isNull);
          expect(item.kikuyu, isNot(matches(RegExp('[\u1f00-\u1fff]'))), reason: 'look-alike Greek letter in ${lesson.id}');
          continue;
        }
        if (item.status == 'drafted') {
          expect(item.source, isNull);
          continue;
        }
        final key = item.source!;
        final slide = key.split('#').first;
        final cards = study.slides[slide];
        expect(cards, isNotNull, reason: key);
        final card = cards![int.parse(key.split('#').last)];
        if (item.status == 'source') {
          expect(item.kikuyu, card.form.trim().replaceAll(RegExp(r'\s+'), ' '), reason: key);
          expect(item.english, card.meaning.trim().replaceAll(RegExp(r'\s+'), ' '), reason: key);
        }
        expect(lesson.sources, contains(item.section), reason: key);
      }
    }
  });

  test('stories: African Storybook books carry a full CC BY credit, then the Wambũi stories', () {
    final stories = path.units.last.lessons;
    final credited = stories.where((l) => l.credit != null).toList();
    expect(credited.length, 3);
    for (final lesson in credited) {
      final c = lesson.credit!;
      expect(c.licence, 'CC BY 4.0');
      expect(c.url, startsWith('https://www.africanstorybook.org/reader.php?id='));
      expect(c.author, isNotEmpty);
      expect(c.translators, isNotEmpty);
      expect(c.changes, isNotEmpty);
      expect(lesson.items.every((i) => i.status == 'asb'), isTrue, reason: lesson.id);
    }
    final wambui = stories.where((l) => l.id.startsWith('story-wambui-')).toList();
    expect(wambui.length, 4);
    expect(wambui.every((l) => l.credit == null && l.items.every((i) => i.status == 'drafted')), isTrue);
    expect(wambui.first.items.first.kikuyu, contains('Wambũi'));
    // The grammar's own readings are no longer part of the path.
    expect(stories.any((l) => l.items.any((i) => i.section != null && RegExp(r'^[A-G]$').hasMatch(i.section!))), isFalse);
  });

  test('grammar sources map to the lesson that teaches them', () {
    // Card key 4.4:6 is grammar section 4.4, slide index 6.
    expect(path.lessonForSource('4.4', 6), isNotNull);
    final lesson = path.lesson(path.lessonForSource('4.4', 6)!)!;
    expect(lesson.items.any((i) => i.slideRef == '4.4:6'), isTrue);
    // A subsection falls back to a lesson using its parent section.
    expect(path.lessonForSource('6.2.4.9'), isNotNull);
    expect(path.lessonForSource('no-such-section'), isNull);
  });

  test('quick check asks about lesson items with four distinct options', () {
    for (final unit in path.units) {
      for (final lesson in unit.lessons) {
        final questions = buildQuickCheck(lesson, unit, random: Random(7));
        expect(questions, isNotEmpty, reason: lesson.id);
        expect(questions.length, lessThanOrEqualTo(5));
        for (final q in questions) {
          expect(lesson.items.any((i) => i.kikuyu == q.prompt && i.english == q.answer), isTrue, reason: lesson.id);
          expect(q.options, contains(q.answer));
          expect(q.options.toSet().length, q.options.length, reason: lesson.id);
          expect(q.options.length, greaterThanOrEqualTo(3), reason: lesson.id);
        }
      }
    }
  });

  test('practice by lesson draws only on that lesson’s grammar sections', () async {
    final db = AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(db.close);
    final service = PracticeService(db, study, bundle, () async => null, random: Random(2), path: path);
    final lesson = path.lesson('questions-where-when')!;
    final pool = service.localPool(lesson.id);
    expect(pool, isNotEmpty);
    for (final q in pool) {
      expect(lesson.sources.any((s) => q.lessonId == s || q.lessonId.startsWith('$s.')), isTrue, reason: q.id);
    }
    // Grammar section ids still work as topics.
    expect(service.localPool('6.2').length, study.questionsFor('6.2').length);
  });

  testWidgets('a lesson shows its goal, item cards and quick check', (tester) async {
    final dir = Directory.systemTemp.createTempSync('gikuyu_lesson_test');
    addTearDown(() => dir.deleteSync(recursive: true));
    await tester.pumpWidget(ProviderScope(overrides: [
      learnerPathProvider.overrideWith((_) async => path),
      studyContentProvider.overrideWith((_) async => study),
      readingPositionsProvider.overrideWithValue(ReadingPositions(file: () async => File('${dir.path}/reading.json'))),
      grammarProgressProvider.overrideWith((_) => GrammarProgress(file: () async => File('${dir.path}/progress.json'))),
    ], child: const MaterialApp(home: LessonScreen(lessonId: 'greetings-hello'))));
    await tester.pumpAndSettle();
    final lesson = path.lesson('greetings-hello')!;
    expect(find.text('Hello, how are you?'), findsWidgets);
    expect(find.text(lesson.objective), findsOneWidget);
    await tester.dragUntilVisible(find.text('Start lesson'), find.byKey(const ValueKey('lesson_hero')), const Offset(0, -200));
    expect(find.text('Start lesson'), findsOneWidget);
    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();
    Finder selectable(String text) => find.byWidgetPredicate((w) => w is SelectableText && w.data == text);
    expect(selectable(lesson.items.first.kikuyu), findsOneWidget);
    expect(selectable(lesson.items.first.english), findsOneWidget);
    for (var i = 0; i < lesson.items.length; i++) {
      await tester.tap(find.text('Next'));
      await tester.pumpAndSettle();
    }
    expect(find.text('What does it mean?'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('a story from African Storybook shows its credit before it starts', (tester) async {
    final dir = Directory.systemTemp.createTempSync('gikuyu_story_test');
    addTearDown(() => dir.deleteSync(recursive: true));
    tester.view.physicalSize = const Size(390, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(ProviderScope(overrides: [
      learnerPathProvider.overrideWith((_) async => path),
      studyContentProvider.overrideWith((_) async => study),
      readingPositionsProvider.overrideWithValue(ReadingPositions(file: () async => File('${dir.path}/reading.json'))),
      grammarProgressProvider.overrideWith((_) => GrammarProgress(file: () async => File('${dir.path}/progress.json'))),
    ], child: const MaterialApp(home: LessonScreen(lessonId: 'story-asb-dennis-dog'))));
    await tester.pumpAndSettle();
    expect(find.textContaining('Merdi K'), findsOneWidget);
    expect(find.textContaining('CC BY 4.0'), findsWidgets);
    expect(find.text('Copy story link'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('learning path and unit screens list curriculum lessons, not grammar sections', (tester) async {
    final dir = Directory.systemTemp.createTempSync('gikuyu_path_test');
    addTearDown(() => dir.deleteSync(recursive: true));
    tester.view.physicalSize = const Size(390, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final overrides = [
      learnerPathProvider.overrideWith((_) async => path),
      readingPositionsProvider.overrideWithValue(ReadingPositions(file: () async => File('${dir.path}/reading.json'))),
      grammarProgressProvider.overrideWith((_) => GrammarProgress(file: () async => File('${dir.path}/progress.json'))),
    ];
    await tester.pumpWidget(ProviderScope(overrides: overrides, child: const MaterialApp(home: Scaffold(body: LessonsScreen()))));
    await tester.pumpAndSettle();
    expect(find.text('Greetings'), findsOneWidget);
    expect(find.textContaining('reference'), findsNothing);
    expect(tester.takeException(), isNull);

    final chapters = await tester.runAsync(() async => [for (final u in path.units) PathChapter.fromUnit(u)]);
    await tester.pumpWidget(ProviderScope(overrides: overrides, child: MaterialApp(home: ChapterScreen(chapter: chapters!.first))));
    await tester.pumpAndSettle();
    for (final lesson in path.units.first.lessons) {
      expect(find.text(lesson.title), findsOneWidget);
    }
    expect(find.text('Ngeithi'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  test('home: word of the day comes from taught words; story of the day is the next unread story', () {
    final words = taughtWords(path);
    expect(words, containsAll(['mbũri', 'maitũ', 'irio']));
    final index = KnowledgeIndex(study);
    for (var d = 0; d < 30; d++) {
      final entry = index.daily(DateTime(2026, 12, 1 + d), only: words)!;
      expect(words, contains(exactKey(entry.card.form)));
      expect(entry.card.form, isNot(contains('!')));
      expect(entry.card.meaning, isNot(contains('!')));
    }
    expect(storyOfTheDay(path, {}, 0)!.$1.id, 'story-asb-i-love');
    expect(storyOfTheDay(path, {'story-asb-i-love'}, 0)!.$1.id, 'story-asb-dennis-dog');
    final all = {for (final l in path.units.last.lessons) l.id};
    final again = storyOfTheDay(path, all, 3)!;
    expect(again.$2, isTrue);
  });

  testWidgets('Lessons tab links to library, proverbs, readings and songs', (tester) async {
    final dir = Directory.systemTemp.createTempSync('gikuyu_explore_test');
    addTearDown(() => dir.deleteSync(recursive: true));
    tester.view.physicalSize = const Size(390, 4000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(ProviderScope(overrides: [
      learnerPathProvider.overrideWith((_) async => path),
      readingPositionsProvider.overrideWithValue(ReadingPositions(file: () async => File('${dir.path}/reading.json'))),
      grammarProgressProvider.overrideWith((_) => GrammarProgress(file: () async => File('${dir.path}/progress.json'))),
    ], child: const MaterialApp(home: Scaffold(body: LessonsScreen()))));
    await tester.pumpAndSettle();
    for (final (key, title) in [('explore_readings', 'Stories & cultural readings'), ('explore_songs', 'Songs to sing along to.')]) {
      await tester.tap(find.byKey(Key(key)));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.text(title), findsOneWidget, reason: key);
      Navigator.of(tester.element(find.text(title))).pop();
      await tester.pumpAndSettle();
    }
    expect(find.byKey(const Key('explore_library')), findsOneWidget);
    expect(find.byKey(const Key('explore_proverbs')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
