import 'dart:convert';
import 'dart:math';
import '../idioms/idioms_data.dart';
import '../proverbs/proverbs_data.dart';
import '../roots/roots_content.dart';
import '../lessons/study_content.dart';
import '../knowledge/knowledge_index.dart';

enum GameDifficulty { easy, standard, hard }

enum GameMode { bubbles, matching, spelling, sentences, grammar, nounClasses, prefixes, translation, stories, memory, wordSearch, scramble, proverbs, idioms, roots }

class GameRound {
  const GameRound(this.prompt, this.answer, this.options, {this.hint = '', this.pairs = const {}, this.grid = const []});
  final String prompt, answer, hint;
  final List<String> options;
  final Map<String, String> pairs;
  final List<String> grid;

  /// Independent of shuffled choices and random grid filler. This is a
  /// challenge identity, not a claim of linguistic proficiency.
  String identity(GameMode mode) => jsonEncode([
    mode.name, prompt, answer,
    for (final key in (pairs.keys.toList()..sort())) [key, pairs[key]],
  ]);
}

/// Appendices A–G hold the seven recorded readings; their existing
/// translation questions are the Stories game's source.
final _readingAppendix = RegExp(r'^[A-G](\.|$)');

/// Only source-linked cards and existing questions are used. No translations
/// or grammatical sentences are invented; ambiguous vocabulary is excluded.
List<GameRound> buildGameRounds(StudyContent study, GameMode mode, {Set<String>? topicIds, Random? random, int limit = 5, List<Proverb> proverbs = const [], List<Idiom> idioms = const [], GameDifficulty difficulty = GameDifficulty.standard}) {
  if (limit <= 0) return const [];
  final rng = random ?? Random();
  final cards = [for (final e in study.slides.entries) if (topicIds == null || topicIds.contains(e.key.split(':').first)) ...e.value];
  final allPairs = study.slides.values.expand((c) => c).where((c) => c.kind == 'pair').toList();
  final formMeanings = <String, Set<String>>{}, meaningForms = <String, Set<String>>{};
  for (final c in allPairs) {
    formMeanings.putIfAbsent(exactKey(c.form), () => {}).add(exactKey(c.meaning));
    meaningForms.putIfAbsent(exactKey(c.meaning), () => {}).add(exactKey(c.form));
  }
  final seen = <String>{};
  final pairs = cards.where((c) => c.kind == 'pair' && c.form.length <= 24 && c.meaning.length <= 55 &&
    !c.form.contains(RegExp(r'\s|[,/()]')) && formMeanings[exactKey(c.form)]?.length == 1 &&
    meaningForms[exactKey(c.meaning)]?.length == 1 && seen.add(exactKey(c.form))).toList()..shuffle(rng);
  final rounds = <GameRound>[];
  if (mode == GameMode.bubbles && pairs.length >= 4) {
    for (final c in pairs.take(limit)) {
      final distractors = pairs.where((p) => p.form != c.form).toList()..shuffle(rng);
      final choices = [c.form, ...distractors.take(3).map((p) => p.form)]..shuffle(rng);
      rounds.add(GameRound('Which word means \u201c${c.meaning}\u201d?', c.form, choices, hint: '${c.form} \u2014 ${c.meaning}'));
    }
  } else if (mode == GameMode.matching || mode == GameMode.memory) {
    final pairCount = mode == GameMode.matching ? 3 : switch (difficulty) {
      GameDifficulty.easy => 2, GameDifficulty.standard => 3, GameDifficulty.hard => 4,
    };
    for (var i = 0; i + pairCount <= pairs.length && rounds.length < limit; i += pairCount) {
      final group = pairs.skip(i).take(pairCount);
      final map = {for (final c in group) c.form: c.meaning};
      rounds.add(GameRound(mode == GameMode.memory ? 'Find the matching hidden cards.' : 'Match each Gĩkũyũ word with its meaning.', '', map.values.toList()..shuffle(rng), pairs: map));
    }
  } else if (mode == GameMode.wordSearch || mode == GameMode.scramble) {
    for (final c in pairs) {
      if (!RegExp(r'^[abdeghikmnoprstuwyĩũ]{3,7}$').hasMatch(c.form)) continue;
      final letters = c.form.split('');
      if (letters.toSet().length < 2) continue;
      if ((difficulty == GameDifficulty.easy && letters.length > 4) || (difficulty == GameDifficulty.hard && letters.length < 5)) continue;
      if (mode == GameMode.wordSearch) {
        rounds.add(GameRound('Find the word for \u201c${c.meaning}\u201d.', c.form, const [],
          hint: '${c.form} \u2014 ${c.meaning}', grid: buildWordGrid(c.form, rng, difficulty: difficulty)));
      } else {
        final shuffled = [...letters]..shuffle(rng);
        if (shuffled.join() == c.form) {
          final other = shuffled.indexWhere((letter) => letter != shuffled.first);
          final first = shuffled.first;
          shuffled[0] = shuffled[other];
          shuffled[other] = first;
        }
        rounds.add(GameRound('Build the word for \u201c${c.meaning}\u201d.', c.form, shuffled,
          hint: '${c.form} \u2014 ${c.meaning}'));
      }
      if (rounds.length >= limit) break;
    }
  } else if (mode == GameMode.proverbs) {
    // Cultural games have no grammar-topic association. Never leak into a
    // topic-specific challenge, and use only the existing runtime asset feed.
    if (topicIds != null) return const [];
    final meaningBySaying = <String, Set<String>>{};
    for (final proverb in proverbs) {
      meaningBySaying.putIfAbsent(exactKey(proverb.kikuyu), () => {}).add(exactKey(proverb.meaning));
    }
    final seen = <String>{};
    final eligible = proverbs.where((p) => p.kikuyu.trim().isNotEmpty && p.meaning.trim().isNotEmpty &&
      meaningBySaying[exactKey(p.kikuyu)]?.length == 1 && seen.add(exactKey(p.kikuyu))).toList()..shuffle(rng);
    for (final proverb in eligible.take(limit)) {
      final meanings = <String>{exactKey(proverb.meaning)};
      final other = eligible.where((p) => p.id != proverb.id).toList()..shuffle(rng);
      final options = [proverb.meaning];
      for (final candidate in other) {
        if (meanings.add(exactKey(candidate.meaning))) options.add(candidate.meaning);
        if (options.length == 4) break;
      }
      if (options.length != 4) continue;
      rounds.add(GameRound('What does this proverb mean?\n${proverb.kikuyu}', proverb.meaning,
        options..shuffle(rng), hint: proverb.whenToUse ?? ''));
    }
  } else if (mode == GameMode.idioms) {
    // Cultural, like proverbs: never part of a topic-specific challenge.
    if (topicIds != null) return const [];
    final seen = <String>{};
    final eligible = idioms.where((i) => seen.add(exactKey(i.kikuyu))).toList()..shuffle(rng);
    for (final idiom in eligible.take(limit)) {
      final meanings = <String>{exactKey(idiom.meaning)};
      final options = [idiom.meaning];
      for (final other in [...eligible]..shuffle(rng)) {
        if (meanings.add(exactKey(other.meaning))) options.add(other.meaning);
        if (options.length == 4) break;
      }
      if (options.length != 4) continue;
      rounds.add(GameRound('What does this idiom mean?\n${idiom.kikuyu}', idiom.meaning, options..shuffle(rng),
        hint: 'Literally: \u201c${idiom.literal}\u201d'));
    }
  } else if (mode == GameMode.roots) {
    if (topicIds != null) return const [];
    for (final q in ([...allRootsQuestions]..shuffle(rng)).take(limit)) {
      rounds.add(GameRound('Roots of Gĩkũyũ\n${q.question}', q.answer, [q.answer, ...q.wrong]..shuffle(rng), hint: q.why));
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
      rounds.add(GameRound(mode == GameMode.nounClasses ? 'Which noun class contains \u201c${c.form}\u201d (${c.meaning})?' : 'Which prefix or prefix set is recorded for class ${c.nounClass}?', answer, [answer,...distractors.take(3)]..shuffle(rng), hint: 'Class ${c.nounClass} \u00b7 ${c.prefix} \u00b7 ${c.form} (${c.meaning})'));
      if (rounds.length >= limit) break;
    }
  } else if (mode == GameMode.grammar) {
    final questions = study.questions.where((q) => (topicIds == null || topicIds.contains(q.lessonId)) && (q.kind == 'concept' || q.kind == 'nounClass')).toList()..shuffle(rng);
    // Some units have no concept questions: use existing source-checked questions.
    if (questions.isEmpty) questions.addAll(study.questions.where((q) => topicIds == null || topicIds.contains(q.lessonId)).toList()..shuffle(rng));
    final index = KnowledgeIndex(study);
    final seenPrompts = <String>{};
    for (final q in questions) {
      final item = index.practice(q, rng);
      if (item == null || !seenPrompts.add(exactKey(item.prompt))) continue;
      rounds.add(GameRound(item.prompt, item.options[item.correctIndex], [...item.options]..shuffle(rng)));
      if (rounds.length == limit) break;
    }
  } else if (mode == GameMode.translation) {
    final trans = study.questions.where((q) => (topicIds == null || topicIds.contains(q.lessonId)) && q.kind == 'translation').toList()..shuffle(rng);
    for (final q in trans.take(limit)) {
      final item = KnowledgeIndex(study).practice(q, rng);
      if (item == null) continue;
      rounds.add(GameRound(item.prompt, item.options[item.correctIndex], [...item.options]..shuffle(rng)));
    }
  } else if (mode == GameMode.stories) {
    final storyQs = study.questions.where((q) => (topicIds == null || topicIds.contains(q.lessonId)) && q.kind == 'translation' && _readingAppendix.hasMatch(q.lessonId)).toList()..shuffle(rng);
    for (final q in storyQs.take(limit)) {
      final item = KnowledgeIndex(study).practice(q, rng);
      if (item == null) continue;
      rounds.add(GameRound(item.prompt, item.options[item.correctIndex], [...item.options]..shuffle(rng)));
    }
  }
  return rounds;
}

/// A compact square grid containing the target in one straight line. Both
/// forward and backward selections are accepted, including incidental matches.
List<String> buildWordGrid(String word, Random random, {GameDifficulty difficulty = GameDifficulty.standard}) {
  if (word.isEmpty) throw ArgumentError.value(word, 'word', 'Must not be empty');
  final size = max(difficulty == GameDifficulty.hard ? 8 : 5, word.length);
  const alphabet = 'aeiouĩũbdghkmnprstwy';
  final grid = List.generate(size * size, (_) => alphabet[random.nextInt(alphabet.length)]);
  final directions = [(0, 1), (1, 0),
    if (difficulty != GameDifficulty.easy) ...[(1, 1), (1, -1), (0, -1), (-1, 0), (-1, -1), (-1, 1)],
  ];
  final placements = <(int, int, int, int)>[];
  for (var row = 0; row < size; row++) {
    for (var col = 0; col < size; col++) {
      for (final (dr, dc) in directions) {
        final endRow = row + dr * (word.length - 1);
        final endCol = col + dc * (word.length - 1);
        if (endRow >= 0 && endRow < size && endCol >= 0 && endCol < size) {
          placements.add((row, col, dr, dc));
        }
      }
    }
  }
  final (row, col, dr, dc) = placements[random.nextInt(placements.length)];
  for (var i = 0; i < word.length; i++) {
    grid[(row + dr * i) * size + col + dc * i] = word[i];
  }
  return grid;
}

List<int> wordGridLine(int size, int start, int end) {
  if (size < 1 || start < 0 || end < 0 || start >= size * size || end >= size * size) return const [];
  final dr = end ~/ size - start ~/ size;
  final dc = end % size - start % size;
  if (dr != 0 && dc != 0 && dr.abs() != dc.abs()) return const [];
  return [for (var i = 0; i <= max(dr.abs(), dc.abs()); i++) start + i * (dr.sign * size + dc.sign)];
}

bool wordGridMatches(List<String> grid, List<int> line, String answer) {
  final text = line.map((i) => grid[i]).join();
  return text == answer || text.split('').reversed.join() == answer;
}