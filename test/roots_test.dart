import 'dart:io';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gikuyu_app/games/game_content.dart';
import 'package:gikuyu_app/idioms/idioms_data.dart';
import 'package:gikuyu_app/lessons/study_content.dart';
import 'package:gikuyu_app/roots/roots_content.dart';
import 'package:gikuyu_app/screens/roots_screen.dart';
import 'package:gikuyu_app/theme/app_theme.dart';
import 'package:gikuyu_app/widgets/ui_kit.dart';

const _empty = StudyContent({}, []);

void main() {
  test('every roots question has one right and three distinct wrong answers', () {
    for (final q in allRootsQuestions) {
      expect(q.wrong.length, 3, reason: q.question);
      expect({q.answer, ...q.wrong}.length, 4, reason: q.question);
      expect(q.why.trim(), isNotEmpty);
    }
    expect(mutahiDialects.length, 7);
  });

  test('the idiom and roots games build rounds, but never inside a topic challenge', () {
    final idioms = decodeIdioms(File('assets/idioms/idioms.json').readAsStringSync()).idioms;
    final rounds = buildGameRounds(_empty, GameMode.idioms, idioms: idioms, limit: 10, random: Random(1));
    expect(rounds.length, 10);
    for (final r in rounds) {
      expect(r.options.toSet().length, 4);
      expect(r.options, contains(r.answer));
      final saying = r.prompt.split('\n').last;
      expect(idioms.firstWhere((i) => i.kikuyu == saying).meaning, r.answer);
    }
    final roots = buildGameRounds(_empty, GameMode.roots, limit: 8, random: Random(1));
    expect(roots.length, 8);
    expect(roots.every((r) => r.options.contains(r.answer) && r.options.length == 4), isTrue);
    expect(buildGameRounds(_empty, GameMode.idioms, idioms: idioms, topicIds: {'1'}), isEmpty);
    expect(buildGameRounds(_empty, GameMode.roots, topicIds: {'1'}), isEmpty);
  });

  for (final (width, scale, dark) in [(390.0, 1.0, false), (320.0, 2.0, true)]) {
    testWidgets('roots page reads, checks and fits at ($width, $scale)', (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = Size(width, 860);
      addTearDown(tester.view.reset);
      await tester.pumpWidget(ProviderScope(child: MaterialApp(theme: dark ? AppTheme.dark() : AppTheme.light(),
        builder: (context, child) => MediaQuery(data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(scale)), child: child!),
        home: const RootsScreen())));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('roots_hero')), findsOneWidget);
      final list = find.byKey(const Key('roots_list'));

      // Answer the first section's quick check with the right answer.
      final check = find.byKey(const Key('roots_check_bantu'));
      final right = find.descendant(of: check, matching: find.widgetWithText(AnswerTile, 'Bantu'));
      await tester.dragUntilVisible(right, list, const Offset(0, -200));
      await tester.pumpAndSettle();
      await tester.tap(right);
      await tester.pumpAndSettle();
      expect(find.descendant(of: check, matching: find.byType(ResultTile)), findsOneWidget);
      expect(find.text(rootsSections.first.check.why), findsOneWidget);

      final scroll = find.descendant(of: list, matching: find.byType(Scrollable)).first;
      for (final key in ['roots_dialects', 'roots_quiz', 'roots_source']) {
        await tester.scrollUntilVisible(find.byKey(Key(key)), 300, scrollable: scroll, maxScrolls: 300);
        await tester.pumpAndSettle();
      }
      expect(tester.takeException(), isNull);
    });
  }
}
