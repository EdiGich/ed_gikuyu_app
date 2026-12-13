import 'dart:convert';
import 'dart:io';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gikuyu_app/domain/tutor_engine.dart';
import 'package:gikuyu_app/lessons/lesson_data.dart';
import 'package:gikuyu_app/services/tutor_history.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late GrammarRetriever retriever;
  setUpAll(() async {
    retriever = GrammarRetriever(LessonBundle.fromJson(jsonDecode(
      await rootBundle.loadString('assets/lessons/lessons.json')) as Map<String,dynamic>));
  });
  test('Model is unchanged and retrieval is bounded, exact and local', () {
    expect(GeminiTutorEngine.defaultModel, 'gemini-3.8-flash');
    final hits = retriever.search('What is the difference between tua and kua?');
    expect(hits.any((e)=>e.lesson.id=='1.1.1' && e.text.contains('tua') && e.text.contains('kua')), isTrue);
    expect(hits.length, lessThanOrEqualTo(GrammarRetriever.maxExcerpts));
    expect(hits.fold<int>(0,(n,e)=>n+e.text.length), lessThanOrEqualTo(GrammarRetriever.maxContextChars));
    for (final e in hits) {
      expect(e.text.length, lessThanOrEqualTo(GrammarRetriever.maxExcerptChars));
      expect(e.lesson.slides[e.slideIndex].body, contains(e.text));
      expect(e.cite(e.text).matches(retriever.bundle), isTrue);
    }
    expect(retriever.search('Explain more', previousQuestion:'tua kua').map((e)=>e.id),
      retriever.search('tua kua').map((e)=>e.id));
    expect(retriever.search('zzzzunknownterm987xyz'), isEmpty);
  });
  test('One structured request; validate source IDs and exact quotes', () async {
    final hits = retriever.search('tua kua');
    final hit = hits.firstWhere((e)=>e.lesson.id=='1.1.1' && e.text.contains('tua') && e.text.contains('kua'));
    final quote = hit.text.split('\n').firstWhere((s)=>s.contains('tua')).trim();
    var calls = 0;
    final engine = GeminiTutorEngine(apiKey:'test-key', retriever:retriever, transport:(request) async {
      calls++;
      final serialized = jsonEncode(request);
      expect(serialized, isNot(contains('test-key')));
      expect(serialized, contains('grammarExcerpts'));
      expect(serialized, contains(hit.id));
      expect(serialized, isNot(contains('Greeting a neighbour')));
      return jsonEncode({'title':'Minimal pairs','explanation':'Compare the words.','examples':[{'kikuyu':'tua','english':'spit!'}],
        'sourceReferences':[{'reference':hit.id,'quote':quote}, {'reference':'fake:1','quote':quote}, {'reference':hit.id,'quote':'Invented text'}]});
    });
    final answer=await engine.sendMessage(userMessage:'tua kua');
    expect(calls,1); expect(answer.citations.length,1); expect(answer.citations.single.quote,quote);
    expect(answer.examples.single.kikuyu,'tua'); expect(answer.offlineReference,isFalse);
    expect(TutorResponse.parseCloud('{"explanation":"No citation","sourceReferences":[{"reference":"fake:1","quote":"invented quote"}]}',hits,engine.model).citations,isEmpty);
    expect(()=>TutorResponse.parseCloud('{"title":"Empty"}',hits,engine.model),throwsFormatException);
  });
  test('History context is capped and excludes other modes and offline turns', () {
    final turns = List.generate(8,(i)=>TutorTurn(question:'tua $i ${List.filled(600,'x').join()}',mode:TutorMode.teaching,
      response:TutorResponse(explanation:List.filled(800,'a').join()),createdAt:DateTime(2026)));
    turns.add(TutorTurn(question:'other mode',mode:TutorMode.conversation,response:const TutorResponse(explanation:'chat'),createdAt:DateTime(2026)));
    turns.add(TutorTurn(question:'local turn',mode:TutorMode.teaching,response:const TutorResponse(explanation:'local',offlineReference:true),createdAt:DateTime(2026)));
    final history = GeminiTutorEngine.compactHistory(turns,TutorMode.teaching);
    expect(history.length,lessThanOrEqualTo(3));
    expect(history.fold<int>(0,(n,h)=>n+h['learner']!.runes.length+h['tutor']!.runes.length),lessThanOrEqualTo(2400));
    expect(jsonEncode(history),isNot(contains('other mode'))); expect(jsonEncode(history),isNot(contains('local turn')));
  });
  test('Quota failure is not retried; offline mode needs no key', () async {
    var calls=0;
    final engine=GeminiTutorEngine(apiKey:'test-key',retriever:retriever,transport:(_)async{calls++;throw TutorFailure.forStatus(429);});
    await expectLater(engine.sendMessage(userMessage:'tua kua'),throwsA(isA<TutorFailure>().having((e)=>e.quota,'quota',true)));
    expect(calls,1);
    final offline=await OfflineGrammarTutorEngine(retriever).sendMessage(userMessage:'tua kua');
    expect(offline.offlineReference,isTrue); expect(offline.citations,isNotEmpty); expect(offline.explanation,contains('No AI'));
    final noKey=GeminiTutorEngine(apiKey:'',retriever:retriever,transport:(_)async{fail('No request expected');});
    await expectLater(noKey.sendMessage(userMessage:'test'),throwsA(isA<TutorFailure>()));
  });
  test('History survives reopening, stores structured content and clears locally', () async {
    final dir=await Directory.systemTemp.createTemp('tutor_test_');
    addTearDown(()=>dir.delete(recursive:true));
    final file=File('${dir.path}/history.json');
    final store=TutorHistory(file:()async=>file);
    final answer=await OfflineGrammarTutorEngine(retriever).sendMessage(userMessage:'tua kua');
    final turn=TutorTurn(question:'tua kua',mode:TutorMode.teaching,response:answer,createdAt:DateTime(2026));
    await store.save(List.filled(101,turn));
    final reopened=TutorHistory(file:()async=>file);
    final loaded=await reopened.load();
    expect(loaded.length,100); expect(loaded.last.question,'tua kua');
    expect(loaded.last.response.citations.first.matches(retriever.bundle),isTrue);
    await reopened.clear(); expect(await reopened.load(),isEmpty);
  });
}
