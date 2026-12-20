import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gikuyu_app/games/game_content.dart';
import 'package:gikuyu_app/games/game_progress.dart';
import 'package:gikuyu_app/games/puzzle_boards.dart';
import 'package:gikuyu_app/lessons/study_content.dart';
import 'package:gikuyu_app/proverbs/proverbs_data.dart';

void main() {
  final study = StudyContent.fromJson(jsonDecode(File('assets/lessons/study_content.json').readAsStringSync()) as Map<String,dynamic>);
  final proverbs = decodeProverbs(File('assets/proverbs/proverbs.json').readAsStringSync());

  test('word search contains the exact target in every difficulty and seed', () {
    for (final level in GameDifficulty.values) {
      final rounds = buildGameRounds(study, GameMode.wordSearch, random: Random(18), difficulty: level, limit: 50);
      expect(rounds, isNotEmpty);
      for (final round in rounds) {
        for (var seed = 0; seed < 10; seed++) {
          final grid = buildWordGrid(round.answer, Random(seed), difficulty: level);
          final size = sqrt(grid.length).round();
          expect(size * size, grid.length);
          expect(List.generate(grid.length, (i) => i).any((start) => List.generate(grid.length, (i) => i).any((end) => wordGridMatches(grid, wordGridLine(size, start, end), round.answer))), isTrue, reason: round.answer);
        }
      }
    }
    expect(wordGridLine(5, 0, 6), [0, 6]);
    expect(wordGridLine(5, 6, 0), [6, 0]);
    expect(wordGridLine(5, 4, 20), [4, 8, 12, 16, 20]);
    expect(wordGridLine(5, 0, 7), isEmpty);
  });

  test('new games use only existing content and preserve round identities', () {
    for (final level in GameDifficulty.values) {
      final memory = buildGameRounds(study, GameMode.memory, difficulty: level, random: Random(9));
      expect(memory, isNotEmpty);
      for (final round in memory) {
        expect(round.pairs.length, level.index + 2);
        expect(round.pairs.values.toSet(), round.options.toSet());
        final reordered = GameRound(round.prompt, round.answer, round.options.reversed.toList(), pairs: Map.fromEntries(round.pairs.entries.toList().reversed));
        expect(round.identity(GameMode.memory), reordered.identity(GameMode.memory));
      }
      final words = buildGameRounds(study, GameMode.scramble, difficulty: level, random: Random(7), limit: 100);
      expect(words, isNotEmpty);
      for (final round in words) {
        expect(round.options.join(), isNot(round.answer));
        expect(round.options.toList()..sort(), round.answer.split('')..sort());
        expect(study.slides.values.expand((cards) => cards).any((c) => c.kind == 'pair' && c.form == round.answer), isTrue);
      }
    }
    final sayings = buildGameRounds(study, GameMode.proverbs, proverbs: proverbs, random: Random(7));
    expect(sayings, isNotEmpty);
    for (final round in sayings) {
      expect(proverbs.any((p) => round.prompt.endsWith(p.kikuyu) && round.answer == p.meaning), isTrue);
      expect(round.options.toSet().length, 4);
    }
    expect(buildGameRounds(study, GameMode.proverbs, topicIds: {'1.1'}, proverbs: proverbs), isEmpty);
    expect(buildGameRounds(study, GameMode.memory, limit: 0), isEmpty);
    for (final mode in GameMode.values) {
      final rounds = buildGameRounds(study, mode, proverbs: proverbs, random: Random(22), limit: 100);
      expect(rounds.map((r) => r.identity(mode)).toSet().length, rounds.length, reason: mode.name);
    }
  });

  test('latest round outcomes persist and revision does not increase XP', () async {
    final dir = await Directory.systemTemp.createTemp('gikuyu_round_results');
    addTearDown(() => dir.delete(recursive: true));
    final file = File('${dir.path}/games.json');
    await file.writeAsString(jsonEncode({'old': {'day': '2026-12-17', 'xp': 30, 'perfect': false}}));
    GameProgressStore open() => GameProgressStore(file: () async => file, now: () => DateTime(2026, 12, 18));
    final store = open();
    expect(await store.record('first', 1, 2, mode: GameMode.scramble, combo: 1, outcomes: {'a': true, 'b': false}), 10);
    expect(await store.record('review', 1, 1, mode: GameMode.scramble, combo: 1, outcomes: {'b': true}, review: true), 0);
    expect(await store.record('review', 1, 1, mode: GameMode.scramble, combo: 1, outcomes: {'b': true}, review: true), 0);
    final reopened = await open().snapshot();
    expect(reopened.xp, 40);
    expect(reopened.latestOutcomes(GameMode.scramble), {'a': true, 'b': true});
    expect(reopened.attempts['review']!.review, isTrue);
    expect(reopened.events.length, 3);
    expect(() => store.record('bad', 1, 2, mode: GameMode.scramble, outcomes: {'a': true}), throwsArgumentError);
    expect(() => GameAttempt.fromJson({'mode': 'scramble', 'correct': 1, 'total': 2, 'combo': 1, 'outcomes': {'a': true}}), throwsFormatException);
  });

  testWidgets('word search is playable by tapping endpoints in both themes', (tester) async {
    final round = GameRound('Find goat', 'mbũri', const [], grid: ['m', 'b', 'ũ', 'r', 'i', ...List.filled(20, 'a')]);
    expect(round.grid.length, 25);
    for (final brightness in Brightness.values) {
      bool? result;
      await tester.pumpWidget(MaterialApp(key: ValueKey(brightness), theme: ThemeData(brightness: brightness), home: Scaffold(body: WordSearchBoard(round: round, accent: Colors.green, onResult: (correct) => result = correct))));
      await tester.tap(find.text('m'));
      await tester.pump();
      await tester.tap(find.text('i'));
      await tester.pump();
      expect(result, isTrue);
      expect(tester.takeException(), isNull);
    }
  });

  testWidgets('memory card starts hidden and reveals only selected card', (tester) async {
    const round = GameRound('Match', '', ['goat', 'rabbit'], pairs: {'mbũri': 'goat', 'mbũkũ': 'rabbit'});
    await tester.pumpWidget(MaterialApp(home: Scaffold(body: MemoryBoard(round: round, accent: Colors.purple, onResult: (_) {}))));
    expect(find.text('Card 1'), findsOneWidget);
    expect(find.textContaining('mbũri'), findsNothing);
    await tester.tap(find.text('Card 1'));
    await tester.pump();
    expect(find.text('Card 1'), findsNothing);
    expect(find.text('Find its matching card.'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}