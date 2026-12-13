import 'dart:convert';
import 'package:google_generative_ai/google_generative_ai.dart';
import 'card_validator.dart';
import 'curriculum_models.dart';

class GenerationOutcome {
  GenerationOutcome(this.cards, this.warnings, {this.error});
  final List<GeneratedCard> cards;
  final Map<int, List<String>> warnings;
  /// Set when Gemini failed; [cards] then holds seed items only.
  final String? error;
}

/// Turns one curriculum lesson into flashcards using Gemini structured output.
/// Plug in the key from your Settings screen:  LessonGenerator.withKey(key)
class LessonGenerator {
  LessonGenerator(this._model, {this.maxRetries = 1});
  factory LessonGenerator.withKey(String apiKey, {String model = 'gemini-3.8-flash'}) =>
      LessonGenerator(GenerativeModel(
        model: model,
        apiKey: apiKey,
        generationConfig: GenerationConfig(
          temperature: 0.2, // low: we want faithful, repeatable content
          responseMimeType: 'application/json',
          responseSchema: _schema,
        ),
        systemInstruction: Content.system(_system),
      ));

  final GenerativeModel _model;
  final int maxRetries;

  static const _system = '''
You are a careful curriculum writer for Gĩkũyũ (Kikuyu) learners who speak English and Kiswahili.
You are NOT a native-speaker authority. Accuracy matters more than quantity.
Hard rules:
1. Use ONLY Kikuyu forms that appear in the SEED ITEMS, the GRAMMAR EXCERPT, or the KNOWN WORDS. If a form is not there and you are not certain it is correct, leave it out.
2. Every seed item must appear as its own card, spelled exactly as given.
3. Always write ĩ and ũ with the precomposed letters. Use ng' (curly apostrophe). Never mark tone; the standard orthography does not.
4. Example sentences may contain only KNOWN WORDS, this lesson's cards, and the words nĩ and na.
5. Never invent pronunciation. Leave "phonetic" empty unless it is a plain vowel/consonant description you are sure of.
6. sourceRef: "seed", "excerpt:<section number>", or "none" if the form is not in the supplied material.
7. grammarNote: one short sentence in English that explains the pattern shown on the card.
Reply with JSON only.''';

  static final _schema = Schema.object(
    properties: {
      'cards': Schema.array(
        items: Schema.object(
          properties: {
            'kikuyu': Schema.string(description: 'The Gĩkũyũ word or phrase, exactly spelled'),
            'english': Schema.string(),
            'swahili': Schema.string(description: 'Kiswahili translation'),
            'phonetic': Schema.string(description: 'Empty unless certain'),
            'cardType': Schema.enumString(
                enumValues: ['vocab', 'phrase', 'numeral', 'noun_class', 'sound', 'grammar', 'cloze']),
            'grammarNote': Schema.string(),
            'exampleKikuyu': Schema.string(),
            'exampleEnglish': Schema.string(),
            'sourceRef': Schema.string(),
          },
          requiredProperties: ['kikuyu', 'english', 'swahili', 'cardType', 'grammarNote', 'sourceRef'],
        ),
      ),
    },
    requiredProperties: ['cards'],
  );

  /// Exposed for tests and for debugging what is actually sent.
  static String buildPrompt({
    required LessonSpec lesson,
    required String excerpt,
    required Set<String> knownWords,
    required List<String> orthographyRules,
    String? feedback,
  }) {
    final b = StringBuffer()
      ..writeln('LESSON: ${lesson.title} (${lesson.id})')
      ..writeln('LEARNER LEVEL: absolute beginner; new items only from this lesson.')
      ..writeln('OBJECTIVES:')
      ..writeln(lesson.objectives.map((o) => '- $o').join('\n'))
      ..writeln('CARD BUDGET: at most ${lesson.cardBudget} cards (seed items count).')
      ..writeln('ALLOWED CARD TYPES: ${lesson.cardTypes.join(', ')}')
      ..writeln('ORTHOGRAPHY RULES:')
      ..writeln(orthographyRules.map((r) => '- $r').join('\n'));
    if (lesson.teachingNotes.isNotEmpty) b.writeln('TEACHING NOTES: ${lesson.teachingNotes}');
    b.writeln('\nSEED ITEMS (must all appear, spelled exactly):');
    b.writeln(lesson.seedItems.isEmpty
        ? '(none)'
        : lesson.seedItems.map((s) => '- ${s.kikuyu} = ${s.en}${s.note == null ? '' : ' (${s.note})'}').join('\n'));
    b.writeln('\nKNOWN WORDS (learner has seen these):');
    b.writeln(knownWords.isEmpty ? '(none)' : (knownWords.toList()..sort()).join(', '));
    b.writeln('\nGRAMMAR EXCERPT:');
    b.writeln(excerpt.isEmpty ? '(none supplied)' : excerpt);
    if (lesson.needsNativeReview) {
      b.writeln('\nNOTE: no grammar source covers this lesson. Offer only phrases you are highly confident are '
          'standard everyday Gĩkũyũ; prefer fewer cards. A native speaker will review them.');
    }
    if (feedback != null) b.writeln('\nYOUR PREVIOUS ANSWER WAS REJECTED. Fix these problems:\n$feedback');
    return b.toString();
  }

  Future<GenerationOutcome> generate({
    required LessonSpec lesson,
    required String excerpt,
    required Set<String> knownWords,
    required List<String> orthographyRules,
  }) async {
    String? feedback;
    List<GeneratedCard> cards = [];
    ValidationResult? result;
    try {
      for (var attempt = 0; attempt <= maxRetries; attempt++) {
        final prompt = buildPrompt(
            lesson: lesson, excerpt: excerpt, knownWords: knownWords,
            orthographyRules: orthographyRules, feedback: feedback);
        final res = await _model.generateContent([Content.text(prompt)]);
        final json = jsonDecode((res.text ?? '{}').replaceAll(RegExp(r'```json|```'), '').trim());
        cards = (json['cards'] as List? ?? const [])
            .map((e) => GeneratedCard.fromJson(e as Map<String, dynamic>))
            .toList();
        for (final c in cards) {
          c.kikuyu = Kik.fix(c.kikuyu);
          c.exampleKikuyu = Kik.fix(c.exampleKikuyu);
        }
        result = CardValidator.validate(lesson, cards, knownWords);
        if (result.ok) break;
        feedback = result.errors.map((e) => '- $e').join('\n');
      }
    } catch (e) {
      return GenerationOutcome(seedOnly(lesson), const {}, error: e.toString());
    }
    if (result == null || !result.ok) {
      // Keep only what is trustworthy rather than store a bad lesson.
      return GenerationOutcome(seedOnly(lesson), const {},
          error: 'Validation failed: ${result?.errors.join('; ')}');
    }
    CardValidator.assignStatus(lesson, cards, excerpt, result.warnings);
    return GenerationOutcome(cards, result.warnings);
  }

  /// Offline-safe fallback: the verified seed items alone.
  static List<GeneratedCard> seedOnly(LessonSpec l) => [
        for (final s in l.seedItems)
          GeneratedCard(
            kikuyu: Kik.fix(s.kikuyu), english: s.en, sourceRef: 'seed',
            status: CardStatus.verified, grammarNote: s.note ?? '',
            cardType: l.cardTypes.first,
          ),
      ];
}