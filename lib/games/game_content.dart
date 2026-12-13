import 'dart:math';
import '../lessons/study_content.dart';
import '../knowledge/knowledge_index.dart';

enum GameMode { bubbles, matching, spelling, sentences, grammar, nounClasses, prefixes }

class GameRound {
  const GameRound(this.prompt, this.answer, this.options, {this.hint = '', this.pairs = const {}});
  final String prompt, answer, hint;
  final List<String> options;
  final Map<String, String> pairs;
}

/// Only source-linked cards and existing questions are used. No translations
/// or grammatical sentences are invented; ambiguous vocabulary is excluded.
List<GameRound> buildGameRounds(StudyContent study, GameMode mode, {Set<String>? topicIds, Random? random, int limit = 5}) {
  final rng = random ?? Random();
  final cards = [for (final e in study.slides.entries) if (topicIds == null || topicIds.contains(e.key.split(':').first)) ...e.value];
  final allPairs = study.slides.values.expand((c) => c).where((c) => c.kind == 'pair').toList();
  final formMeanings = <String, Set<String>>{}, meaningForms = <String, Set<String>>{};
  for (final c in allPairs) {
    formMeanings.putIfAbsent(c.form.toLowerCase(), () => {}).add(c.meaning.toLowerCase());
    meaningForms.putIfAbsent(c.meaning.toLowerCase(), () => {}).add(c.form.toLowerCase());
  }
  final seen = <String>{};
  final pairs = cards.where((c) => c.kind == 'pair' && c.form.length <= 24 && c.meaning.length <= 55 &&
    !c.form.contains(RegExp(r'\s|[,/()]')) && formMeanings[c.form.toLowerCase()]?.length == 1 &&
    meaningForms[c.meaning.toLowerCase()]?.length == 1 && seen.add(c.form.toLowerCase())).toList()..shuffle(rng);
  final rounds = <GameRound>[];
  if (mode == GameMode.bubbles && pairs.length >= 4) {
    for (final c in pairs.take(limit)) {
      final distractors = pairs.where((p) => p.form != c.form).toList()..shuffle(rng);
      final choices = [c.form, ...distractors.take(3).map((p) => p.form)]..shuffle(rng);
      rounds.add(GameRound('Which word means “${c.meaning}”?', c.form, choices, hint: '${c.form} — ${c.meaning}'));
    }
  } else if (mode == GameMode.matching) {
    for (var i = 0; i + 2 < pairs.length && rounds.length < limit; i += 3) {
      final group = pairs.skip(i).take(3);
      final map = {for (final c in group) c.form: c.meaning};
      rounds.add(GameRound('Match each Gĩkũyũ word with its meaning.', '', map.values.toList()..shuffle(rng), pairs: map));
    }
  } else if (mode == GameMode.spelling) {
    for (final c in pairs.where((c) => c.form.contains(RegExp('[ĩũ]'))).take(limit)) {
      final indices = [for (var i = 0; i < c.form.length; i++) if ('ĩũ'.contains(c.form[i])) i];
      final i = indices[rng.nextInt(indices.length)];
      rounds.add(GameRound('${c.form.substring(0,i)}_${c.form.substring(i+1)}\n${c.meaning}', c.form[i], ['i','ĩ','u','ũ']..shuffle(rng), hint: c.form));
    }
  } else if (mode == GameMode.sentences) {
    final examples = cards.where((c) => c.kind == 'example' && !c.form.contains(RegExp(r'[*…/(),\n]|--')) && c.meaning.length <= 130).toList()..shuffle(rng);
    final used = <String>{};
    for (final c in examples) {
      final words = c.form.trim().split(RegExp(r'\s+'));
      if (words.length < 3 || words.length > 8 || words.toSet().length != words.length || !used.add(c.form)) continue;
      rounds.add(GameRound('Build the recorded sentence for:\n${c.meaning}', words.join(' '), [...words]..shuffle(rng), hint: c.form));
      if (rounds.length == limit) break;
    }
  } else if (mode == GameMode.nounClasses || mode == GameMode.prefixes) {
    final nounCards = study.slides.values.expand((v) => v).where((c) => c.kind == 'nounClass' && c.nounClass != null && c.prefix != null).toList();
    final options = nounCards.map((c) => mode == GameMode.nounClasses ? c.nounClass! : c.prefix!).toSet();
    final seen = <String>{};
    final scoped = cards.where((c) => c.kind == 'nounClass' && c.nounClass != null && c.prefix != null).toList()..shuffle(rng);
    for (final c in scoped) {
      final answer = mode == GameMode.nounClasses ? c.nounClass! : c.prefix!;
      if (mode == GameMode.prefixes && answer == '--') continue;
      // A form such as tata can belong to multiple classes. Do not ask an
      // ambiguous question even if the source lists distinct glosses.
      if (mode == GameMode.nounClasses && nounCards.where((n) => exactKey(n.form) == exactKey(c.form)).map((n) => n.nounClass).toSet().length != 1) continue;
      final key = mode == GameMode.nounClasses ? c.form : c.nounClass!;
      if (!seen.add(key)) continue;
      final distractors = options.where((o) => o != answer && o != '--').toList()..shuffle(rng);
      if (distractors.length < 3) continue;
      rounds.add(GameRound(mode == GameMode.nounClasses ? 'Which noun class contains “${c.form}” (${c.meaning})?' : 'Which prefix or prefix set is recorded for class ${c.nounClass}?', answer, [answer,...distractors.take(3)]..shuffle(rng), hint: 'Class ${c.nounClass} · ${c.prefix} · ${c.form} (${c.meaning})'));
      if (rounds.length >= limit) break;
    }
  } else if (mode == GameMode.grammar) {
    final questions = study.questions.where((q) => (topicIds == null || topicIds.contains(q.lessonId)) && (q.kind == 'concept' || q.kind == 'nounClass')).toList()..shuffle(rng);
    // Some units have no concept questions: use existing source-checked questions.
    if (questions.isEmpty) questions.addAll(study.questions.where((q) => topicIds == null || topicIds.contains(q.lessonId)).toList()..shuffle(rng));
    final index=KnowledgeIndex(study);
    final seenPrompts=<String>{};
    for(final q in questions) {
      final item=index.practice(q,rng);
      if(item==null||!seenPrompts.add(exactKey(item.prompt)))continue;
      rounds.add(GameRound(item.prompt,item.options[item.correctIndex],[...item.options]..shuffle(rng)));
      if(rounds.length==limit)break;
    }
  }
  return rounds;
}
