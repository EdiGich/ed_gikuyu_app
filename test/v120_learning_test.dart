import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'package:flutter_test/flutter_test.dart';
import 'package:gikuyu_app/games/game_content.dart';
import 'package:gikuyu_app/idioms/idioms_data.dart';
import 'package:gikuyu_app/games/game_progress.dart';
import 'package:gikuyu_app/lessons/learner_content.dart';
import 'package:gikuyu_app/lessons/lesson_data.dart';
import 'package:gikuyu_app/lessons/study_content.dart';
import 'package:gikuyu_app/proverbs/proverbs_data.dart';

void main() {
  final bundle = LessonBundle.fromJson(jsonDecode(File('assets/lessons/lessons.json').readAsStringSync()) as Map<String,dynamic>);
  final study = StudyContent.fromJson(jsonDecode(File('assets/lessons/study_content.json').readAsStringSync()) as Map<String,dynamic>);
  final proverbs = decodeProverbs(File('assets/proverbs/proverbs.json').readAsStringSync());
  test('learner cleanup removes book artifacts but preserves Gĩkũyũ', () {
    final raw = bundle.lesson('3.4.1')!.slides.first.body;
    final clean = learnerText(raw, title:'Reciprocal');
    expect(clean, isNot(contains('68 Jonas Wittke')));
    expect(clean, contains('Gĩkũyũ'));
    expect(clean, contains('-an'));
    expect(learnerText('Appendix B'), isEmpty);
    expect(learnerText('Chapter 3\nVerbs   Jonas Wittke'), isEmpty);
    expect(learnerPageFor([1,3,4],3),2);
    expect(learnerPageFor([1,3,4],2),2);
    expect(learnerPageFor([],2),0);
  });
  test('all existing teaching and question targets remain accessible', () {
    for(final q in study.questions) {
      final lesson = bundle.lesson(q.lessonId)!;
      expect(learnerSlideIndexes(lesson),contains(q.slideIndex),reason:q.id);
      expect(lesson.slides[q.slideIndex].body,contains(q.evidence));
    }
  });
  for(final mode in GameMode.values) {
    test('$mode generates finite source-linked rounds', () {
      final rounds=buildGameRounds(study,mode,random:Random(4),proverbs:proverbs,idioms:decodeIdioms(File('assets/idioms/idioms.json').readAsStringSync()).idioms);
      expect(rounds,isNotEmpty);expect(rounds.length,lessThanOrEqualTo(5));
      for(final round in rounds) {
        if (mode != GameMode.sentences && mode != GameMode.scramble) expect(round.options.toSet().length,round.options.length);
        if(mode==GameMode.matching || mode==GameMode.memory) {expect(round.pairs.values.toSet(),round.options.toSet());}
        else if(mode==GameMode.sentences) {expect(round.answer.split(' ')..sort(), [...round.options]..sort());}
        else if(mode==GameMode.scramble) {expect(round.answer.split('')..sort(), [...round.options]..sort());}
        else if(mode==GameMode.wordSearch) {expect(round.grid, isNotEmpty);}
        else {expect(round.options,contains(round.answer));}
      }
    });
  }
  test('game rewards persist, are idempotent and validate score', () async {
    final dir=await Directory.systemTemp.createTemp('gikuyu_game_test');
    try {
      final file=File('${dir.path}/game.json');
      final store=GameProgressStore(file:() async=>file);
      await store.record('one',3,3);await store.record('one',3,3);await store.record('two',1,3);
      final saved=await GameProgressStore(file:() async=>file).snapshot();
      expect(saved.events.length,2);expect(saved.xp,40);expect(saved.perfect,1);
      expect(()=>store.record('invalid',4,3),throwsArgumentError);
    } finally {await dir.delete(recursive:true);}
  });
}