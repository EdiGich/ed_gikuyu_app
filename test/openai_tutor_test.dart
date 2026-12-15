import 'dart:convert';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gikuyu_app/domain/tutor_engine.dart';
import 'package:gikuyu_app/lessons/lesson_data.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late GrammarRetriever retriever;
  setUpAll(() async {
    retriever = GrammarRetriever(LessonBundle.fromJson(jsonDecode(
      await rootBundle.loadString('assets/lessons/lessons.json')) as Map<String,dynamic>));
  });
  test('OpenAI sends one bounded grounded request without embedding credentials', () async {
    var calls=0;
    final engine=OpenAITutorEngine(apiKey:'test-secret',retriever:retriever,transport:(request) async {
      calls++;
      expect(request['store'],false);
      expect(request['response_format'],{'type':'json_object'});
      expect(jsonEncode(request),contains('grammarExcerpts'));
      expect(jsonEncode(request),isNot(contains('test-secret')));
      return jsonEncode({'title':'Grammar','explanation':'Compare the words.','sourceReferences':[]});
    });
    final answer=await engine.sendMessage(userMessage:'tua kua');
    expect(calls,1);
    expect(answer.model,'openai:${engine.model}');
    expect(answer.offlineReference,false);
  });
  test('Missing key does not send a request', () async {
    final engine=OpenAITutorEngine(apiKey:'',retriever:retriever,transport:(_) async {fail('Unexpected request');});
    await expectLater(engine.sendMessage(userMessage:'Hello'),throwsA(isA<TutorFailure>()));
  });
  test('Reject truncated responses and sanitize rate limit errors', () {
    expect(()=>OpenAITutorEngine.extractContent({'choices':[{'finish_reason':'length'}]}),throwsFormatException);
    expect(OpenAITutorEngine.extractContent({'choices':[{'finish_reason':'stop','message':{'content':'{}'}}]}),'{}');
    expect(OpenAITutorEngine.failureForStatus(429).quota,true);
  });
}
