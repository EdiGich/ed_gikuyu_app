import 'dart:convert';
import 'dart:math';
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gikuyu_app/audio/pronunciation.dart';
import 'package:gikuyu_app/data/app_database.dart';
import 'package:gikuyu_app/games/game_content.dart';
import 'package:gikuyu_app/learning/adaptive_practice.dart';
import 'package:gikuyu_app/lessons/learner_content.dart';
import 'package:gikuyu_app/lessons/lesson_data.dart';
import 'package:gikuyu_app/lessons/study_content.dart';
import 'package:gikuyu_app/models/practice.dart';
import 'package:gikuyu_app/services/practice_service.dart';
import 'package:gikuyu_app/theme/app_theme.dart';
import 'package:gikuyu_app/widgets/common.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late LessonBundle bundle;
  late StudyContent study;
  setUpAll(() async {
    bundle=LessonBundle.fromJson(jsonDecode(await rootBundle.loadString('assets/lessons/lessons.json')) as Map<String,dynamic>);
    study=StudyContent.fromJson(jsonDecode(await rootBundle.loadString('assets/lessons/study_content.json')) as Map<String,dynamic>);
  });
  test('daily challenge is saved and reused; mistake practice uses latest wrong answer',() async {
    final db=AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(db.close);
    final service=PracticeService(db,study,bundle,() async => null,random:Random(5));
    final initial=(await service.start(source:PracticeSource.daily,count:5)).session;
    final wrong=initial.currentQuestion;
    await db.recordPracticeAnswer(initial.id,0,(wrong.correctIndex+1)%wrong.options.length);
    final missed=(await service.start(source:PracticeSource.mistakes,count:5)).session;
    expect(missed.questions.map(practiceIdentity),[practiceIdentity(wrong)]);
    final challenge=(await service.start(source:PracticeSource.challenge,count:30)).session;
    expect(challenge.questions.length,5);
    expect(challenge.questions.map(practiceIdentity),contains(practiceIdentity(wrong)));
    expect((await service.start(source:PracticeSource.challenge,count:5)).session.id,challenge.id);
    await db.recordPracticeAnswer(missed.id,0,missed.currentQuestion.correctIndex);
    expect(latestMistakes(await db.getAllPracticeSessions(),{practiceIdentity(wrong)}),isEmpty);
  });
  test('daily challenge is matched only on its local calendar day',(){
    final now=DateTime(2026,1,3,12);
    final q=study.questions.first.asPractice('q');
    final s=PracticeSession(id:'p3_test',createdAt:now,questions:[q],source:PracticeSource.challenge);
    expect(dailyChallengeFor([s],now)?.id,s.id);
    expect(dailyChallengeFor([s],now.add(const Duration(days:1))),isNull);
  });
  test('advanced grammar rounds have unique recorded answers',(){
    for(final mode in [GameMode.nounClasses,GameMode.prefixes]) {
      final rounds=buildGameRounds(study,mode,random:Random(2));
      expect(rounds.length,5);
      for(final round in rounds){expect(round.options.toSet().length,4);expect(round.options,contains(round.answer));}
    }
  });
  test('audio manifest rejects unknown or unreviewed audio and handles empty pack',(){
    final row={'entryId':'exact-id','asset':'assets/audio/sample.mp3','speakerCredit':'Speaker','license':'Permission on file','reviewed':true};
    String raw(Map<String,dynamic> item)=>jsonEncode({'version':1,'recordings':[item]});
    final assets={'assets/audio/sample.mp3'};
    expect(parseRecordings(raw(row),assets,{'exact-id'}).length,1);
    expect(()=>parseRecordings(raw({...row,'reviewed':false}),assets,{'exact-id'}),throwsFormatException);
    expect(()=>parseRecordings(raw(row),{}, {'exact-id'}),throwsFormatException);
    expect(()=>parseRecordings(raw(row),assets,{'wrong-id'}),throwsFormatException);
    expect(parseRecordings('{"version":1,"recordings":[]}',{},{}),isEmpty);
  });
  test('audio entry is hidden unless a validated non-empty pack is ready', () {
    expect(showPronunciationEntry(const AsyncData<Map<String, PronunciationRecording>>({})), isFalse);
    expect(showPronunciationEntry(const AsyncLoading<Map<String, PronunciationRecording>>()), isFalse);
    expect(showPronunciationEntry(AsyncError<Map<String, PronunciationRecording>>(FormatException('Invalid pack'), StackTrace.current)), isFalse);
    expect(showPronunciationEntry(const AsyncData<Map<String, PronunciationRecording>>({
      'id': PronunciationRecording('id', 'assets/audio/word.mp3', 'Speaker', 'License'),
    })), isTrue);
  });
  test('table reference cleanup leaves question identity unchanged',(){
    expect(learnerQuestionPrompt('In Table 1, which noun class?'),'Which noun class?');
    expect(learnerQuestionPrompt('Which prefix?'),'Which prefix?');
  });
  testWidgets('dark theme maps legacy card colors and supports large text', (tester) async {
    await tester.pumpWidget(MaterialApp(theme:AppTheme.dark(),home:Scaffold(body:Builder(builder:(context)=>MediaQuery(data:MediaQuery.of(context).copyWith(textScaler:TextScaler.linear(2)),child:const SingleChildScrollView(child:SurfaceCard(child:ScreenHeader(eyebrow:'Learn Gĩkũyũ',title:'Gĩkũyũ',trailing:PillTag('Offline'),subtitle:'Read and practise'))))))));
    expect(tester.takeException(),isNull);
    final context=tester.element(find.byType(ScreenHeader));
    expect(AppColors.adapt(context,AppColors.surface),isNot(AppColors.surface));
  });
}
