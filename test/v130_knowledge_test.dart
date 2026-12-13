import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'package:flutter_test/flutter_test.dart';
import 'package:gikuyu_app/domain/tutor_engine.dart';
import 'package:gikuyu_app/knowledge/knowledge_index.dart';
import 'package:gikuyu_app/knowledge/personal_library.dart';
import 'package:gikuyu_app/learning/learning_summary.dart';
import 'package:gikuyu_app/lessons/lesson_data.dart';
import 'package:gikuyu_app/lessons/study_content.dart';

void main(){
  final study=StudyContent.fromJson(jsonDecode(File('assets/lessons/study_content.json').readAsStringSync()) as Map<String,dynamic>);
  final bundle=LessonBundle.fromJson(jsonDecode(File('assets/lessons/lessons.json').readAsStringSync()) as Map<String,dynamic>);
  final index=KnowledgeIndex(study);
  test('Dictionary preserves exact meanings and diacritics; loose search only discovers',(){
    expect(index.search('mbuku').map((e)=>e.card.form),containsAll(['mbuku','mbũkũ']));
    expect(index.exactMatches('mbuku').map((e)=>e.card.meaning),contains('book'));
    expect(index.exactMatches('mbuku').map((e)=>e.card.meaning),isNot(contains('rabbit')));
    expect(index.exactMatches('mbũkũ').map((e)=>e.card.meaning),contains('rabbit'));
    expect(index.exactMatches('mbu\u0303ku\u0303').map((e)=>e.card.meaning),contains('rabbit'));
    expect(index.lookup('What does mbũkũ mean?').map((e)=>e.card.meaning),contains('rabbit'));
    expect(index.exactMatches('tata').map((e)=>e.card.meaning),containsAll(['aunt','aunts']));
    expect(index.entries.map((e)=>e.id).toSet().length,index.entries.length);
    for(final e in index.entries){expect(bundle.lesson(e.lessonId)!.slides[e.slideIndex].body,contains(e.card.evidence));}
    expect(index.daily(DateTime(2026,12,12))!.id,index.daily(DateTime(2026,12,12,20))!.id);
  });
  test('Practice keeps source identity while improving eligible options',(){
    final source=LearningSourceIndex(study,bundle);var changed=0;var excluded=0;
    for(final q in study.questions){
      final p=index.practice(q,Random(9));if(p==null){excluded++;continue;}
      expect(p.options.length,4);expect(p.options.map(exactKey).toSet().length,4);
      expect(p.options[p.correctIndex],q.options[q.correctIndex]);expect(p.prompt,q.prompt);expect(p.explanation,q.explanation);
      expect(source.resolve(p)?.lessonId,q.lessonId);expect(source.resolve(p)?.slideIndex,q.slideIndex);
      if(p.options.toSet().difference(q.options.toSet()).isNotEmpty)changed++;
    }
    expect(changed,greaterThan(0));expect(excluded,greaterThan(0));
  });
  test('Offline vocabulary answers are exact and cited; unknowns remain retrieval',()async{
    final engine=OfflineGrammarTutorEngine(GrammarRetriever(bundle,knowledge:index));
    final answer=await engine.sendMessage(userMessage:'What does mbũkũ mean?');
    expect(answer.offlineReference,isTrue);expect(answer.examples.map((e)=>e.english),contains('rabbit'));
    expect(answer.citations,isNotEmpty);expect(answer.citations.every((c)=>c.matches(bundle)),isTrue);
    final unknown=await engine.sendMessage(userMessage:'zzzzunknownterm987xyz');
    expect(unknown.examples,isEmpty);expect(unknown.citations,isEmpty);
  });
  test('Saved library persists, serializes concurrent writes and schedules review',()async{
    final dir=await Directory.systemTemp.createTemp('gikuyu_library');
    try{
      final f=File('${dir.path}/library.json');var now=DateTime(2026,12,12,12);
      final store=LibraryStore(file:()async=>f,clock:()=>now);
      await Future.wait([store.toggleWord('a'),store.toggleWord('b'),store.toggleBookmark('1.2.2:1')]);
      final reopened=LibraryStore(file:()async=>f,clock:()=>now);
      expect((await reopened.snapshot()).dueCount(now),2);
      await reopened.grade('a',true);await reopened.grade('a',true);
      var s=await reopened.snapshot();expect(s.words['a']!.repetitions,1);expect(s.dueCount(now),1);
      now=now.add(const Duration(days:1));await reopened.grade('a',true);
      s=await reopened.snapshot();expect(s.words['a']!.due,now.add(const Duration(days:3)));
      await reopened.grade('b',false);expect((await reopened.snapshot()).words['b']!.repetitions,0);
      expect(s.bookmarks,contains('1.2.2:1'));await reopened.toggleWord('a');await reopened.toggleBookmark('1.2.2:1');
      s=await reopened.snapshot();expect(s.words.containsKey('a'),isFalse);expect(s.bookmarks,isEmpty);
    }finally{await dir.delete(recursive:true);}
  });
}
