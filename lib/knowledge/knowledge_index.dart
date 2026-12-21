import 'dart:convert';
import 'dart:math';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../lessons/study_content.dart';
import '../models/practice.dart';

/// Search folding is for discovery only, never for grading or exact translation.
String exactKey(String s) => s.trim().toLowerCase().replaceAll('i\u0303','ĩ').replaceAll('u\u0303','ũ').replaceAll('’', "'").replaceAll(RegExp(r'\s+'), ' ');
String searchKey(String s) => exactKey(s).replaceAll('ĩ','i').replaceAll('ũ','u').replaceAll('\u0303','');

class KnowledgeEntry {
  const KnowledgeEntry(this.card, this.lessonId, this.slideIndex);
  final TeachingCard card;
  final String lessonId;
  final int slideIndex;
  String get id => jsonEncode([card.kind, card.form, card.meaning, card.nounClass]);
  bool get lexical => card.kind != 'example';
  String get label => switch (card.kind) {'nounClass' => 'Noun class ${card.nounClass}', 'numeral' => 'Number', 'questionWord' => 'Question word', 'example' => 'Worked example', _ => 'Recorded word or phrase'};
}

class KnowledgeIndex {
  KnowledgeIndex(StudyContent study) {
    for (final e in study.slides.entries) {
      final i = e.key.lastIndexOf(':');
      for (final c in e.value) {
        if (c.form.trim().isEmpty || c.meaning.trim().isEmpty) continue;
        final entry = KnowledgeEntry(c, e.key.substring(0,i), int.parse(e.key.substring(i+1)));
        _all.add(entry);
        _entries.putIfAbsent(entry.id, () => entry);
        if (entry.lexical) {
          _forms.putIfAbsent(exactKey(c.form), () => {}).add(exactKey(c.meaning));
          _meanings.putIfAbsent(exactKey(c.meaning), () => {}).add(exactKey(c.form));
        }
      }
    }
  }
  final _all = <KnowledgeEntry>[];
  final _entries = <String,KnowledgeEntry>{};
  final _forms = <String,Set<String>>{}, _meanings = <String,Set<String>>{};
  List<KnowledgeEntry> get entries => _entries.values.toList(growable:false);
  KnowledgeEntry? byId(String id) => _entries[id];
  List<KnowledgeEntry> search(String query, {bool examples = false}) {
    final q = searchKey(query);
    final result = entries.where((e) => (examples ? !e.lexical : e.lexical) && (q.isEmpty || searchKey(e.card.form).contains(q) || searchKey(e.card.meaning).contains(q))).toList();
    int rank(KnowledgeEntry e) => exactKey(e.card.form)==exactKey(query) || exactKey(e.card.meaning)==exactKey(query) ? 0 : searchKey(e.card.form).startsWith(q) || searchKey(e.card.meaning).startsWith(q) ? 1 : 2;
    result.sort((a,b) { final r=rank(a).compareTo(rank(b)); return r!=0?r:exactKey(a.card.form).compareTo(exactKey(b.card.form)); });
    return result;
  }
  /// Accept a bare term or a simple explicit lookup request, not free-form translation.
  List<KnowledgeEntry> lookup(String question) {
    final direct=exactMatches(question);
    if(direct.isNotEmpty)return direct;
    final q=question.trim().replaceFirst(RegExp(r'[?]+$'),'');
    final m=RegExp(r'^(?:what does (.+) mean|what is (.+) in (?:gĩkũyũ|gikuyu|kikuyu)|translate (.+))$',caseSensitive:false).firstMatch(q);
    final term=m==null?q:(m.group(1)??m.group(2)??m.group(3)!);
    return exactMatches(term.trim().replaceFirst(RegExp(r'^[“"]'),'').replaceFirst(RegExp(r'[”"]$'),''));
  }
  List<KnowledgeEntry> exactMatches(String query) {
    final q = exactKey(query);
    if(q.isEmpty) return [];
    return entries.where((e)=>e.lexical && (exactKey(e.card.form)==q || exactKey(e.card.meaning)==q)).toList();
  }
  /// One word a day. [only] limits the pool to these forms (by [exactKey]),
  /// e.g. the words the learning path teaches; ignored if nothing matches.
  KnowledgeEntry? daily(DateTime now, {Set<String>? only}) {
    var pool = entries.where((e)=>e.card.kind=='pair' && !e.card.form.contains(RegExp(r'[:\s!?]')) && !e.card.meaning.contains('!') && _forms[exactKey(e.card.form)]?.length==1).toList();
    if (only != null) {
      final taught = pool.where((e) => only.contains(exactKey(e.card.form))).toList();
      if (taught.isNotEmpty) pool = taught;
    }
    if(pool.isEmpty) return null;
    return pool[DateTime.utc(now.year,now.month,now.day).difference(DateTime.utc(2020)).inDays % pool.length];
  }
  /// Improve only questions that can be tied to a lexical record and a unique
  /// answer. Keep the original prompt/answer/explanation for existing source IDs.
  /// Never invent distractors; use other recorded items of the same category.
  PracticeQuestion? practice(StudyQuestion q, Random rng) {
    final original = q.asPractice('local_${q.id}');
    if(q.kind!='translation' && q.kind!='reverse') return original;
    final match = RegExp('“([^”]+)”').firstMatch(q.prompt);
    if(match==null) return original;
    final reverse = q.kind=='reverse';
    final asked=exactKey(match.group(1)!);
    final answer=exactKey(q.options[q.correctIndex]);
    final matches = _all.where((e)=>e.lexical && e.lessonId==q.lessonId && e.slideIndex==q.slideIndex && e.card.evidence==q.evidence && exactKey(reverse?e.card.meaning:e.card.form)==asked && exactKey(reverse?e.card.form:e.card.meaning)==answer).toList();
    if(matches.isEmpty) return original;
    final meanings = reverse?_meanings[asked]:_forms[asked];
    if(meanings==null || meanings.length!=1) return null;
    final target = matches.first;
    final candidates = _all.where((e)=>e.card.kind==target.card.kind && e.lessonId==target.lessonId && exactKey(e.card.form)!=exactKey(target.card.form) && exactKey(e.card.meaning)!=exactKey(target.card.meaning)).toList()..shuffle(rng);
    final seen = {answer}; final distractors=<String>[];
    for(final e in candidates) {
      final option=reverse?e.card.form:e.card.meaning;
      if(seen.add(exactKey(option))) distractors.add(option);
      if(distractors.length==3) break;
    }
    if(distractors.length<3) return original;
    final correct=q.options[q.correctIndex];
    final options=[correct,...distractors]..shuffle(rng);
    return original.copyWith(options:options,correctIndex:options.indexOf(correct));
  }
}
final knowledgeProvider = FutureProvider<KnowledgeIndex>((ref) async => KnowledgeIndex(await ref.watch(studyContentProvider.future)));
