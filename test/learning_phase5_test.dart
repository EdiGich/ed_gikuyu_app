import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:drift/native.dart';
import 'package:gikuyu_app/data/app_database.dart';
import 'package:gikuyu_app/domain/tutor_content.dart';
import 'package:gikuyu_app/grammar_path/grammar_path_data.dart';
import 'package:gikuyu_app/learning/learning_navigation.dart';
import 'package:gikuyu_app/learning/learning_summary.dart';
import 'package:gikuyu_app/lessons/lesson_data.dart';
import 'package:gikuyu_app/lessons/reading_position.dart';
import 'package:gikuyu_app/lessons/study_content.dart';
import 'package:gikuyu_app/models/practice.dart';
import 'package:gikuyu_app/services/practice_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late LessonBundle bundle;
  late StudyContent study;
  late List<PathChapter> chapters;
  final now = DateTime(2026,12,8,15);
  setUpAll(() async {
    bundle=LessonBundle.fromJson(jsonDecode(await rootBundle.loadString('assets/lessons/lessons.json')) as Map<String,dynamic>);
    study=StudyContent.fromJson(jsonDecode(await rootBundle.loadString('assets/lessons/study_content.json')) as Map<String,dynamic>);
    final path=jsonDecode(await rootBundle.loadString('assets/curriculum/grammar_path.json')) as Map<String,dynamic>;
    chapters=(path['chapters'] as List).map((e)=>PathChapter.fromJson(e as Map<String,dynamic>)).toList();
  });
  LearningSummary summary({Set<String> learned=const {},ReadingSnapshot reading=const ReadingSnapshot({}),List<PracticeSession> sessions=const [],List<TutorTurn> turns=const [],int due=0}) => LearningSummary.build(
    chapters:chapters,learned:learned,bundle:bundle,study:study,reading:reading,sessions:sessions,turns:turns,due:due,savedNotes:0,now:now);
  PracticeSession attempt(String id,PracticeQuestion q,DateTime date,{bool completed=true})=>PracticeSession(id:id,createdAt:date,source:PracticeSource.daily,questions:[q],isCompleted:completed,completedAt:completed?date:null);

  test('Fresh install has no invented statistics; completion agrees with Lessons', () {
    final s=summary();
    expect(s.totalTopics,156);
    expect(s.learnedTopics,0);
    expect(s.answered,0);
    expect(s.accuracy,isNull);
    expect(s.due,0);
    expect(s.activeDays,isEmpty);
    expect(s.resumeTopic?.node.id,chapters.first.leaves.first.id);
    expect(s.resumePage,isNull);
    expect(s.incompleteSession,isNull);
    expect(s.reviews,isEmpty);
  });
  test('Resume the most recent unfinished lesson and ignore invalid legacy positions', () {
    final s=summary(reading:const ReadingSnapshot({'1.1.1':2,'2.1.1.1':99999},latestId:'1.1.1'));
    expect(s.resumeTopic?.node.id,'1.1.1');
    expect(s.resumePage,2);
    final learned=summary(learned:{'1.1.1','obsolete'},reading:const ReadingSnapshot({'1.1.1':2},latestId:'1.1.1'));
    expect(learned.learnedTopics,1);
    expect(learned.resumeTopic?.node.id,isNot('1.1.1'));
  });
  test('Every local question retains source attribution after answer shuffling and session ID change', () {
    final index=LearningSourceIndex(study,bundle);
    for(final q in study.questions){
      final p=q.asPractice('p3_example_000|local');
      final shuffled=p.options.reversed.toList();
      final source=index.resolve(p.copyWith(options:shuffled,correctIndex:shuffled.indexOf(p.options[p.correctIndex])));
      expect(source?.lessonId,q.lessonId,reason:q.id);
      expect(source?.slideIndex,q.slideIndex,reason:q.id);
    }
  });
  test('Validated AI citations resolve, but changed evidence is rejected', () {
    final q=study.questions.first;
    final slide=bundle.lesson(q.lessonId)!.slides[q.slideIndex];
    final p=q.asPractice('p3_ai_000|ai').copyWith(explanation:'Teaching explanation\n\nSource excerpt: ${q.evidence}\nGrammar ${q.lessonId}:${q.slideIndex+1} · ${slide.sourceLabel}\nAI-generated; not native-speaker verified.');
    final index=LearningSourceIndex(study,bundle);
    expect(index.resolve(p)?.lessonId,q.lessonId);
    expect(index.resolve(p.copyWith(explanation:p.explanation.replaceFirst(q.evidence,'invented evidence'))),isNull);
  });
  test('Mistake recommendations clear after a correct later attempt, without erasing history', () {
    final q=study.questions.first.asPractice('p3_a_000|local');
    final wrong=(q.correctIndex+1)%q.options.length;
    final first=attempt('p3_a',q.copyWith(isAnswered:true,userAnswer:wrong,answeredAt:now.subtract(const Duration(days:1))),now.subtract(const Duration(days:1)));
    final s=summary(sessions:[first],due:1);
    expect(s.reviews.single.missed,1);
    expect(s.correct,0);
    expect(s.reviews.single.example.prompt,q.prompt);
    final draft=mistakeTutorQuestion(s.reviews.single.example,s.reviews.single.exampleSource);
    expect(draft,contains(q.options[wrong]));
    expect(draft,contains(q.options[q.correctIndex]));
    final second=attempt('p3_b',q.copyWith(id:'p3_b_000|review|p3_a_000|local',isAnswered:true,userAnswer:q.correctIndex,answeredAt:now),now);
    final updated=summary(sessions:[first,second]);
    expect(updated.reviews,isEmpty);
    expect(updated.answered,2);
    expect(updated.accuracy,.5);
    expect(updated.todayAnswers,1);
    expect(updated.week.where(updated.activeDays.contains).length,2);
  });
  test('Unattributed answers count in accuracy but not recommendations', () {
    final q=study.questions.first.asPractice('p3_x_000|local').copyWith(explanation:'Unmatched evidence',isAnswered:true,userAnswer:0,answeredAt:now);
    final s=summary(sessions:[attempt('p3_x',q,now)]);
    expect(s.answered,1);expect(s.unattributed,1);expect(s.reviews,isEmpty);
  });
  test('Resume session from database and build real offline stats without key access', () async {
    final db=AppDatabase.forTesting(NativeDatabase.memory());
    try {
      final service=PracticeService(db,study,bundle,() async => throw StateError('Offline must not request a key'));
      var session=(await service.start(source:PracticeSource.daily,count:5,topic:'1.1.1')).session;
      session=await db.recordPracticeAnswer(session.id,0,(session.currentQuestion.correctIndex+1)%session.currentQuestion.options.length);
      final s=summary(sessions:await db.getAllPracticeSessions(),due:await service.dueCount());
      expect(s.incompleteSession?.id,session.id);
      expect(s.incompleteSession?.answeredCount,1);
      expect(s.reviews.single.topic.node.id,'1.1.1');
      expect(s.due,1);
    } finally { await db.close(); }
  });
  test('Exact reference prioritizes requested source, including appendix IDs', () {
    final retriever=GrammarRetriever(bundle);
    for(final id in ['1.1.1','A','G','orthography']){
      final result=retriever.search('Explain this passage. ${grammarReference(id,0)}');
      expect(result.first.lesson.id,id);
      expect(result.first.slideIndex,0);
      expect(result.every((excerpt)=>excerpt.lesson.id==id),isTrue);
      expect(retriever.search('Why?',previousQuestion:grammarReference(id,0)).first.lesson.id,id);
      expect(result.length,lessThanOrEqualTo(GrammarRetriever.maxExcerpts));
      expect(result.fold<int>(0,(sum,e)=>sum+e.text.length),lessThanOrEqualTo(GrammarRetriever.maxContextChars));
    }
  });
  test('Reading metadata preserves legacy positions and records real activity', () async {
    final dir=await Directory.systemTemp.createTemp('gikuyu_reading_phase5');
    try {
      final f=File('${dir.path}/reading.json');
      await f.writeAsString('{"1.1.1":2}');
      final store=ReadingPositions(file:() async=>f,clock:()=>now);
      expect((await store.snapshot()).latestId,isNull);
      expect((await store.snapshot()).days,isEmpty);
      await Future.wait([store.save('A',3),store.save('G',2)]);
      final restored=await ReadingPositions(file:() async=>f).snapshot();
      expect(restored.positions,{'1.1.1':2,'A':3,'G':2});
      expect(restored.latestId,'G');
      expect(restored.days,{learningDay(now)});
    } finally {await dir.delete(recursive:true);}
  });
  test('Queued completion saves preserve early changes and existing IDs', () async {
    final dir=await Directory.systemTemp.createTemp('gikuyu_ticks_phase5');
    try {
      final f=File('${dir.path}/ticks.json');
      await f.writeAsString('["1.1.1","A"]');
      final gate=Completer<File>();
      final progress=GrammarProgress(file:()=>gate.future);
      progress.setMany(['A'],false);progress.setMany(['G'],true);
      gate.complete(f);await progress.ready;await progress.flush();
      expect(progress.completedIds,{'1.1.1','G'});
      expect(jsonDecode(await f.readAsString()),['1.1.1','G']);
      progress.dispose();
      await f.writeAsString('invalid JSON');
      final corrupted=GrammarProgress(file:() async=>f);await corrupted.ready;
      corrupted.toggle('B');await corrupted.flush();
      expect(corrupted.persistenceWarning,isNotNull);
      expect(await f.readAsString(),'invalid JSON');
      corrupted.dispose();
    } finally {await dir.delete(recursive:true);}
  });
}
