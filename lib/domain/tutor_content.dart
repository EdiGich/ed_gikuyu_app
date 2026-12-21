import 'dart:convert';
import 'dart:math' as math;
import '../lessons/lesson_data.dart';
import '../knowledge/knowledge_index.dart';

enum TutorMode { teaching, conversation, translation, correction, assessment }

extension TutorModeLabel on TutorMode {
  String get label => switch (this) {
    TutorMode.teaching => 'Teaching', TutorMode.conversation => 'Conversation',
    TutorMode.translation => 'Translation', TutorMode.correction => 'Correction',
    TutorMode.assessment => 'Assessment',
  };
}

String boundedText(String value, int limit) => value.runes.length <= limit
    ? value : String.fromCharCodes(value.runes.take(limit));
String _text(Object? value, [int limit = 1800]) => value is String
    ? boundedText(value.trim(), limit) : '';
List<T> _items<T>(Object? value, T? Function(Map<String, dynamic>) parse, int max) {
  if (value is! List) return [];
  return value.whereType<Map<String, dynamic>>().take(max).map(parse).whereType<T>().toList();
}

class TutorExample {
  const TutorExample(this.kikuyu, this.english, this.swahili, this.note);
  final String kikuyu, english, swahili, note;
  static TutorExample? parse(Map<String,dynamic> j) {
    final k = _text(j['kikuyu'], 400), e = _text(j['english'], 500);
    if (k.isEmpty || e.isEmpty) return null;
    return TutorExample(k, e, _text(j['swahili'], 500), _text(j['note'], 500));
  }
  Map<String,dynamic> toJson() => {'kikuyu':kikuyu,'english':english,'swahili':swahili,'note':note};
}

class TutorBreakdown {
  const TutorBreakdown(this.form, this.meaning);
  final String form, meaning;
  static TutorBreakdown? parse(Map<String,dynamic> j) {
    final f = _text(j['form'], 200), m = _text(j['meaning'], 400);
    return f.isEmpty || m.isEmpty ? null : TutorBreakdown(f,m);
  }
  Map<String,dynamic> toJson() => {'form':form,'meaning':meaning};
}

/// A source citation records exactly which bundled slide and quote were used.
class TutorCitation {
  const TutorCitation({required this.lessonId, required this.slideIndex,
    required this.title, required this.sourceLabel, required this.quote, required this.sourceSha});
  final String lessonId, title, sourceLabel, quote, sourceSha;
  final int slideIndex;
  String get id => '$lessonId:${slideIndex+1}';
  Map<String,dynamic> toJson() => {'lessonId':lessonId,'slideIndex':slideIndex,
    'title':title,'sourceLabel':sourceLabel,'quote':quote,'sourceSha':sourceSha};
  static TutorCitation? parse(Map<String,dynamic> j) {
    final id = _text(j['lessonId'],100), quote = _text(j['quote'],1800), index = j['slideIndex'];
    if (id.isEmpty || quote.isEmpty || index is! int || index < 0) return null;
    return TutorCitation(lessonId:id,slideIndex:index,title:_text(j['title'],200),
      sourceLabel:_text(j['sourceLabel'],200),quote:quote,sourceSha:_text(j['sourceSha'],100));
  }
  bool matches(LessonBundle bundle) {
    final slides = bundle.lesson(lessonId)?.slides;
    return sourceSha == bundle.sourceSha256 && slides != null && slideIndex < slides.length &&
        slides[slideIndex].body.contains(quote);
  }
}

class TutorResponse {
  const TutorResponse({this.title = '', this.replyKikuyu = '', this.englishTranslation = '',
    this.swahiliTranslation = '', this.explanation = '', this.grammarTip = '',
    this.pronunciationGuide = '', this.correction = '', this.followUpQuestion = '',
    this.uncertainty = '', this.examples = const [], this.wordBreakdown = const [],
    this.citations = const [], this.offlineReference = false, this.model = '', this.notice = ''});
  final String title, replyKikuyu, englishTranslation, swahiliTranslation, explanation,
      grammarTip, pronunciationGuide, correction, followUpQuestion, uncertainty, model, notice;
  final List<TutorExample> examples;
  final List<TutorBreakdown> wordBreakdown;
  final List<TutorCitation> citations;
  final bool offlineReference;
  bool get hasContent => [replyKikuyu,englishTranslation,swahiliTranslation,explanation,grammarTip,correction,followUpQuestion]
      .any((s) => s.isNotEmpty) || examples.isNotEmpty || wordBreakdown.isNotEmpty;
  Map<String,dynamic> toJson() => {'title':title,'replyKikuyu':replyKikuyu,
    'englishTranslation':englishTranslation,'swahiliTranslation':swahiliTranslation,
    'explanation':explanation,'grammarTip':grammarTip,'pronunciationGuide':pronunciationGuide,
    'correction':correction,'followUpQuestion':followUpQuestion,'uncertainty':uncertainty,
    'examples':examples.map((e)=>e.toJson()).toList(),'wordBreakdown':wordBreakdown.map((e)=>e.toJson()).toList(),
    'citations':citations.map((e)=>e.toJson()).toList(),'offlineReference':offlineReference,'model':model,'notice':notice};
  factory TutorResponse.fromStored(Map<String,dynamic> j) => TutorResponse._read(j,
    citations:_items(j['citations'],TutorCitation.parse,6),offline:j['offlineReference']==true,
    model:_text(j['model'],100),notice:_text(j['notice'],600));
  factory TutorResponse._read(Map<String,dynamic> j, {required List<TutorCitation> citations,
    bool offline = false, String model = '', String notice = ''}) => TutorResponse(
    title:_text(j['title'],160),replyKikuyu:_text(j['replyKikuyu'],900),
    englishTranslation:_text(j['englishTranslation'],900),swahiliTranslation:_text(j['swahiliTranslation'],900),
    explanation:_text(j['explanation'],2400),grammarTip:_text(j['grammarTip'],900),
    pronunciationGuide:_text(j['pronunciationGuide'],700),correction:_text(j['correction'],1200),
    followUpQuestion:_text(j['followUpQuestion'],500),uncertainty:_text(j['uncertainty'],600),
    examples:_items(j['examples'],TutorExample.parse,5),wordBreakdown:_items(j['wordBreakdown'],TutorBreakdown.parse,8),
    citations:citations,offlineReference:offline,model:model,notice:notice);
  /// AI may only cite exact quotes from excerpts actually sent in this request.
  static TutorResponse parseCloud(String raw, List<GrammarExcerpt> excerpts, String model) {
    final clean = raw.trim().replaceFirst(RegExp(r'^```(?:json)?\s*',caseSensitive:false),'')
        .replaceFirst(RegExp(r'\s*```$'),'');
    final decoded = jsonDecode(clean);
    if (decoded is! Map<String,dynamic>) throw const FormatException('Expected a tutor response object');
    final allowed = {for (final e in excerpts) e.id:e};
    final citations = <TutorCitation>[];
    final seen = <String>{};
    final refs = decoded['sourceReferences'];
    if (refs is List) {
      for (final r in refs.whereType<Map<String,dynamic>>().take(8)) {
        final id = r['reference'];
        final quote = _text(r['quote'], 500);
        final e = allowed[id];
        if (e != null && quote.length >= 8 && e.text.contains(quote) && seen.add(e.id)) {
          citations.add(e.cite(quote));
        }
      }
    }
    final response = TutorResponse._read(decoded,citations:citations,model:model);
    if (!response.hasContent) throw const FormatException('Tutor response has no usable learning content');
    return response;
  }
  String get plainText => [title,replyKikuyu,
    if(englishTranslation.isNotEmpty) 'English: $englishTranslation',
    if(swahiliTranslation.isNotEmpty) 'Kiswahili: $swahiliTranslation', explanation,grammarTip,correction,
    for(final e in examples) '${e.kikuyu}\n${e.english}\n${e.swahili}\n${e.note}',
    for(final w in wordBreakdown) '${w.form}: ${w.meaning}',pronunciationGuide,uncertainty,
    if(!offlineReference) citations.isEmpty ? 'AI answer: no validated grammar quotation.' : 'AI answer: source quotations checked; interpretation is not independently verified.',
    for(final c in citations) '${c.title} (${c.id}, ${c.sourceLabel})\n${c.quote}',followUpQuestion,notice]
    .where((s)=>s.trim().isNotEmpty).join('\n\n');
}

class TutorTurn {
  const TutorTurn({required this.question,required this.mode,required this.response,required this.createdAt});
  final String question;
  final TutorMode mode;
  final TutorResponse response;
  final DateTime createdAt;
  Map<String,dynamic> toJson() => {'question':question,'mode':mode.name,'response':response.toJson(),'createdAt':createdAt.toIso8601String()};
  factory TutorTurn.fromJson(Map<String,dynamic> j) => TutorTurn(question:_text(j['question'],1200),
    mode:TutorMode.values.byName(j['mode'] as String),response:TutorResponse.fromStored(j['response'] as Map<String,dynamic>),
    createdAt:DateTime.parse(j['createdAt'] as String));
}

class GrammarExcerpt {
  const GrammarExcerpt(this.lesson,this.slideIndex,this.text,this.sourceSha);
  final Lesson lesson;
  final int slideIndex;
  final String text, sourceSha;
  String get id => '${lesson.id}:${slideIndex+1}';
  TutorCitation cite(String quote) => TutorCitation(lessonId:lesson.id,slideIndex:slideIndex,
    title:lesson.title,sourceLabel:lesson.slides[slideIndex].sourceLabel,quote:quote,sourceSha:sourceSha);
  Map<String,String> toPrompt() => {'reference':id,'section':lesson.title,'excerpt':text};
}

/// Local lexical retrieval: no embeddings, remote search, or extra API calls.
class GrammarRetriever {
  GrammarRetriever(this.bundle,{this.knowledge}) {
    for (final lesson in bundle.lessons.values.where((l)=>!l.referenceOnly || l.id == 'reference-glossary')) {
      for (var i=0;i<lesson.slides.length;i++) {
        final body = lesson.slides[i].body;
        final words = _tokens(body);
        final title = _tokens(lesson.title);
        final all = {...words,...title};
        _docs.add((lesson:lesson,index:i,words:words,title:title));
        for(final word in all) { _df[word] = (_df[word]??0)+1; }
      }
    }
  }
  final LessonBundle bundle;
  final KnowledgeIndex? knowledge;
  final _docs = <({Lesson lesson,int index,Set<String> words,Set<String> title})>[];
  final _df = <String,int>{};
  static const maxExcerptChars = 1500, maxContextChars = 6500, maxExcerpts = 5;
  static const _stop = {'a','an','the','of','to','in','is','are','was','be','and','or','on','at','for','with','from','as','it','this','that','these','those','what','which','who','why','how','do','does','can','could','would','should','me','my','you','your','please','tell','teach','explain','give','show','more','another','example','examples','mean','meaning','translate','translation','difference','between','kikuyu','gĩkũyũ','gikuyu','english','swahili','kiswahili','grammar','language','word','words','sentence','sentences','about','learn','practice'};
  static String _normalize(String s) => s.toLowerCase().replaceAll('i\u0303','ĩ').replaceAll('u\u0303','ũ');
  static Set<String> _tokens(String s) => RegExp(r'[a-zĩũàáèéìíòóùúāēīōūɣŋʃʒθð]+|\d+(?:\.\d+)*',unicode:true)
      .allMatches(_normalize(s)).map((m)=>m.group(0)!).where((t)=>t.length>1 && !_stop.contains(t)).toSet();
  List<GrammarExcerpt> search(String question,{String? previousQuestion}) {
    final terms = _tokens(question);
    // Generic follow-ups inherit only the previous learner query, never model claims.
    final genericFollowUp = terms.isEmpty || terms.every((t)=> const {'again','why','yes','no','continue','correct','right','wrong','answer','next','please'}.contains(t));
    if(previousQuestion!=null && genericFollowUp) {
      terms.addAll(_tokens(previousQuestion));
    }
    // Explicit links from Lessons/Practice, including non-numeric appendix IDs.
    final refPattern = RegExp(r'Grammar reference: ([A-Za-z0-9_.-]+):(\d+)');
    final exact = refPattern.firstMatch(question) ?? (genericFollowUp && previousQuestion != null ? refPattern.firstMatch(previousQuestion) : null);
    final requestedId = exact?.group(1);
    final linkedIndex = int.tryParse(exact?.group(2) ?? '');
    final linkedId = _docs.any((d) => d.lesson.id == requestedId && d.index + 1 == linkedIndex) ? requestedId : null;
    if(terms.isEmpty && linkedId == null) return [];
    final sectionMatches = RegExp(r'\b\d+(?:\.\d+)+\b').allMatches(question).map((m)=>m.group(0)!).toSet();
    final scored = <({int doc,double score})>[];
    for(var i=0;i<_docs.length;i++) {
      final d = _docs[i]; var score = 0.0; var hits = 0;
      if (linkedId != null && d.lesson.id != linkedId) continue;
      for(final t in terms) {
        final inBody=d.words.contains(t), inTitle=d.title.contains(t);
        if(inBody || inTitle) {
          hits++;
          final weight=math.log(1+_docs.length/(1+(_df[t]??0)));
          score+=weight*((inBody?1:0)+(inTitle?1.3:0));
        }
      }
      if(sectionMatches.contains(d.lesson.id)) score+=18;
      if (linkedId == d.lesson.id && linkedIndex != null) {
        final distance = (linkedIndex - d.index - 1).abs();
        score += distance == 0 ? 1000 : math.max(0, 12 - distance * 3);
      }
      if(score>0) scored.add((doc:i,score:score+hits*1.5));
    }
    scored.sort((a,b)=>b.score.compareTo(a.score)!=0?b.score.compareTo(a.score):a.doc.compareTo(b.doc));
    final result=<GrammarExcerpt>[]; var used=0;
    final perLesson=<String,int>{};
    for(final s in scored) {
      if(result.length>=maxExcerpts || (linkedId == null && s.score<scored.first.score*.32)) break;
      final d=_docs[s.doc];
      if((perLesson[d.lesson.id]??0)>=3) continue;
      final body=d.lesson.slides[d.index].body;
      // Keep exact substrings, centered on the most informative matching line for long slides.
      var start=0;
      if(body.length>maxExcerptChars) {
        final lines=body.split('\n'); var offset=0, best=0.0;
        for(final line in lines) {
          final tokens=_tokens(line);
          final weight=terms.where(tokens.contains).fold<double>(0,(sum,t)=>sum+math.log(1+_docs.length/(1+(_df[t]??0))));
          if(weight>best){best=weight;start=math.max(0,offset-250);}
          offset+=line.length+1;
        }
        if(start>0){final newline=body.lastIndexOf('\n',start); start=newline<0?0:newline+1;}
      }
      var end=math.min(body.length,start+math.min(maxExcerptChars,maxContextChars-used)).toInt();
      if (end<body.length) {
        final lineEnd=body.lastIndexOf('\n',end);
        if(lineEnd>start+100) end=lineEnd;
      }
      // Stop when the context budget is spent; short slides (e.g. an
      // appendix heading) are still valid excerpts.
      if(maxContextChars-used<20) break;
      // Avoid bisecting a UTF-16 surrogate pair.
      final safeEnd=end<body.length && body.codeUnitAt(end)>=0xDC00 && body.codeUnitAt(end)<=0xDFFF?end-1:end;
      final text=body.substring(start,safeEnd).trim();
      if(text.isEmpty) continue;
      result.add(GrammarExcerpt(d.lesson,d.index,text,bundle.sourceSha256));
      used+=text.length; perLesson[d.lesson.id]=(perLesson[d.lesson.id]??0)+1;
    }
    return result;
  }
}
