import 'curriculum_models.dart';

/// Text helpers shared by the generator and validator.
class Kik {
  /// Fix what LLMs often emit: combining tildes, straight apostrophes in ng'.
  static String fix(String s) => s
      .replaceAll('i\u0303', 'ĩ')
      .replaceAll('u\u0303', 'ũ')
      .replaceAll('I\u0303', 'Ĩ')
      .replaceAll('U\u0303', 'Ũ')
      .replaceAll("ng'", 'ng\'')
      .replaceAll('ng\u2019', 'ng\'')
      .replaceAll('Ng\'', 'Ng\'');

  static String norm(String s) => fix(s).toLowerCase().trim();

  static final _split = RegExp(r"[^a-zA-ZĩũĨŨ\']+");
  static List<String> tokens(String s) =>
      norm(s).split(_split).where((t) => t.isNotEmpty).toList();
}

class ValidationResult {
  ValidationResult(this.errors, this.warnings);
  /// Hard failures: retry the generation with these as feedback.
  final List<String> errors;
  /// Soft issues keyed by card index: the card is kept but stays "draft".
  final Map<int, List<String>> warnings;
  bool get ok => errors.isEmpty;
}

class CardValidator {
  // Letters of the standard orthography (see curriculum.json). j only occurs in "nj".
  static final _allowed = RegExp(r"^[abcdeghijkmnortuwyĩũ\'\- ,.?!]+$", caseSensitive: false);
  static final _suspiciousLetters = RegExp(r'[pfsvzlqx]', caseSensitive: false);
  static const _function = {'nĩ', 'na', 'wa', 'ya', 'a', 'o'};

  /// [knownWords] = words from earlier lessons (the learner has seen them).
  static ValidationResult validate(
    LessonSpec lesson,
    List<GeneratedCard> cards,
    Set<String> knownWords,
  ) {
    final errors = <String>[];
    final warnings = <int, List<String>>{};
    void warn(int i, String m) => warnings.putIfAbsent(i, () => []).add(m);

    if (cards.isEmpty) errors.add('No cards were returned.');
    if (cards.length > lesson.cardBudget + lesson.seedItems.length) {
      errors.add('Too many cards (${cards.length}); the budget is ${lesson.cardBudget}.');
    }

    final seen = <String>{};
    for (var i = 0; i < cards.length; i++) {
      final c = cards[i];
      if (c.kikuyu.isEmpty || c.english.isEmpty) errors.add('Card ${i + 1} is missing kikuyu or english.');
      if (!seen.add(Kik.norm(c.kikuyu))) errors.add('Duplicate card "${c.kikuyu}".');
      if (c.kikuyu.isNotEmpty && !_allowed.hasMatch(c.kikuyu)) {
        errors.add('"${c.kikuyu}" has characters outside the Gĩkũyũ orthography.');
      }
      if (_suspiciousLetters.hasMatch(c.kikuyu)) {
        warn(i, 'Contains a letter that is rare in native Gĩkũyũ words (loanword or error?).');
      }
    }

    // Every seed item must be present, unchanged.
    final have = cards.map((c) => Kik.norm(c.kikuyu)).toSet();
    for (final s in lesson.seedItems) {
      if (!have.contains(Kik.norm(s.kikuyu))) errors.add('Seed item "${s.kikuyu}" is missing.');
    }

    // Examples may only use words the learner already knows (i + 1).
    final known = {...knownWords, ..._function, ...have.expand((h) => Kik.tokens(h))};
    for (var i = 0; i < cards.length; i++) {
      final unknown = Kik.tokens(cards[i].exampleKikuyu).where((t) => !known.contains(t)).toSet();
      if (unknown.isNotEmpty) warn(i, 'Example uses unseen words: ${unknown.join(', ')}');
    }
    return ValidationResult(errors, warnings);
  }

  /// Decide each card's trust level. The model's own claims are NOT trusted.
  static void assignStatus(
    LessonSpec lesson,
    List<GeneratedCard> cards,
    String excerpt,
    Map<int, List<String>> warnings,
  ) {
    final seeds = {for (final s in lesson.seedItems) Kik.norm(s.kikuyu): s};
    final excerptTokens = Kik.tokens(excerpt).toSet();
    for (var i = 0; i < cards.length; i++) {
      final c = cards[i];
      final key = Kik.norm(c.kikuyu);
      if (seeds.containsKey(key)) {
        c.english = seeds[key]!.en; // the grammar's gloss wins over the model's
        c.sourceRef = 'seed';
        c.status = CardStatus.verified;
      } else if (!lesson.needsNativeReview &&
          excerpt.isNotEmpty &&
          Kik.tokens(c.kikuyu).every(excerptTokens.contains) &&
          !(warnings[i]?.isNotEmpty ?? false)) {
        c.status = CardStatus.grounded;
      } else {
        c.status = CardStatus.draft;
      }
    }
  }
}