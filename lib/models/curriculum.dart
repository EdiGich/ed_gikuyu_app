import 'dart:convert';

/// Curriculum data models for the interactive learning system (JSON serialization)

class CurriculumModel {
  final String version;
  final CurriculumMetaModel meta;
  final List<CurriculumModuleModel> modules;

  const CurriculumModel({
    required this.version,
    required this.meta,
    required this.modules,
  });

  factory CurriculumModel.fromJson(Map<String, dynamic> json) => CurriculumModel(
        version: json['version'] as String,
        meta: CurriculumMetaModel.fromJson(json['meta'] as Map<String, dynamic>),
        modules: (json['modules'] as List)
            .map((m) => CurriculumModuleModel.fromJson(m as Map<String, dynamic>))
            .toList(),
      );

  Map<String, dynamic> toJson() => {
        'version': version,
        'meta': meta.toJson(),
        'modules': modules.map((m) => m.toJson()).toList(),
      };
}

class CurriculumMetaModel {
  final String targetLevel;
  final String source;
  final String defaultCharacter;
  final List<String> characters;

  const CurriculumMetaModel({
    required this.targetLevel,
    required this.source,
    required this.defaultCharacter,
    required this.characters,
  });

  factory CurriculumMetaModel.fromJson(Map<String, dynamic> json) => CurriculumMetaModel(
        targetLevel: json['targetLevel'] as String,
        source: json['source'] as String,
        defaultCharacter: json['defaultCharacter'] as String,
        characters: (json['characters'] as List).cast<String>(),
      );

  Map<String, dynamic> toJson() => {
        'targetLevel': targetLevel,
        'source': source,
        'defaultCharacter': defaultCharacter,
        'characters': characters,
      };
}

class CurriculumModuleModel {
  final String id;
  final String titleEn;
  final String titleKikuyu;
  final String titleSw;
  final int order;
  final List<CurriculumLessonModel> lessons;

  const CurriculumModuleModel({
    required this.id,
    required this.titleEn,
    required this.titleKikuyu,
    required this.titleSw,
    required this.order,
    required this.lessons,
  });

  factory CurriculumModuleModel.fromJson(Map<String, dynamic> json) => CurriculumModuleModel(
        id: json['id'] as String,
        titleEn: json['titleEn'] as String,
        titleKikuyu: json['titleKikuyu'] as String,
        titleSw: json['titleSw'] as String,
        order: json['order'] as int,
        lessons: (json['lessons'] as List)
            .map((l) => CurriculumLessonModel.fromJson(l as Map<String, dynamic>))
            .toList(),
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'titleEn': titleEn,
        'titleKikuyu': titleKikuyu,
        'titleSw': titleSw,
        'order': order,
        'lessons': lessons.map((l) => l.toJson()).toList(),
      };
}

class CurriculumLessonModel {
  final String id;
  final String titleEn;
  final String titleKikuyu;
  final String titleSw;
  final int order;
  final String concept;
  final String grammarRef;
  final List<String> vocab;
  final List<CurriculumCardModel> cards;

  const CurriculumLessonModel({
    required this.id,
    required this.titleEn,
    required this.titleKikuyu,
    required this.titleSw,
    required this.order,
    required this.concept,
    required this.grammarRef,
    required this.vocab,
    required this.cards,
  });

  factory CurriculumLessonModel.fromJson(Map<String, dynamic> json) => CurriculumLessonModel(
        id: json['id'] as String,
        titleEn: json['titleEn'] as String,
        titleKikuyu: json['titleKikuyu'] as String,
        titleSw: json['titleSw'] as String,
        order: json['order'] as int,
        concept: json['concept'] as String,
        grammarRef: json['grammarRef'] as String,
        vocab: (json['vocab'] as List).cast<String>(),
        cards: (json['cards'] as List)
            .map((c) => CurriculumCardModel.fromJson(c as Map<String, dynamic>))
            .toList(),
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'titleEn': titleEn,
        'titleKikuyu': titleKikuyu,
        'titleSw': titleSw,
        'order': order,
        'concept': concept,
        'grammarRef': grammarRef,
        'vocab': vocab,
        'cards': cards.map((c) => c.toJson()).toList(),
      };
}

enum CardType { conceptReveal, drill, dialogue, cultural, review }

class CurriculumCardModel {
  final String id;
  final CardType type;
  final CardFaceModel front;
  final CardFaceModel back;
  final String character;
  final int xpReward;

  const CurriculumCardModel({
    required this.id,
    required this.type,
    required this.front,
    required this.back,
    required this.character,
    required this.xpReward,
  });

  factory CurriculumCardModel.fromJson(Map<String, dynamic> json) => CurriculumCardModel(
        id: json['id'] as String,
        type: CardType.values.byName(json['type'] as String),
        front: CardFaceModel.fromJson(json['front'] as Map<String, dynamic>),
        back: CardFaceModel.fromJson(json['back'] as Map<String, dynamic>),
        character: json['character'] as String,
        xpReward: json['xpReward'] as int,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'type': type.name,
        'front': front.toJson(),
        'back': back.toJson(),
        'character': character,
        'xpReward': xpReward,
      };
}

enum QuizType { minimalPair, tapChoice, fillBlank }

class CardFaceModel {
  final String prompt;
  final List<CardExampleModel> examples;
  final String? explanation;
  final String? swahili;
  final String? grammarTip;
  final CardQuizModel? quiz;

  const CardFaceModel({
    required this.prompt,
    required this.examples,
    this.explanation,
    this.swahili,
    this.grammarTip,
    this.quiz,
  });

  factory CardFaceModel.fromJson(Map<String, dynamic> json) => CardFaceModel(
        prompt: json['prompt'] as String,
        examples: (json['examples'] as List)
            .map((e) => CardExampleModel.fromJson(e as Map<String, dynamic>))
            .toList(),
        explanation: json['explanation'] as String?,
        swahili: json['swahili'] as String?,
        grammarTip: json['grammarTip'] as String?,
        quiz: json['quiz'] != null
            ? CardQuizModel.fromJson(json['quiz'] as Map<String, dynamic>)
            : null,
      );

  Map<String, dynamic> toJson() => {
        'prompt': prompt,
        'examples': examples.map((e) => e.toJson()).toList(),
        if (explanation != null) 'explanation': explanation,
        if (swahili != null) 'swahili': swahili,
        if (grammarTip != null) 'grammarTip': grammarTip,
        if (quiz != null) 'quiz': quiz!.toJson(),
      };
}

class CardExampleModel {
  final String kikuyu;
  final String english;
  final String? ipa;
  final String? audioAsset;

  const CardExampleModel({
    required this.kikuyu,
    required this.english,
    this.ipa,
    this.audioAsset,
  });

  factory CardExampleModel.fromJson(Map<String, dynamic> json) => CardExampleModel(
        kikuyu: json['kikuyu'] as String,
        english: json['english'] as String,
        ipa: json['ipa'] as String?,
        audioAsset: json['audioAsset'] as String?,
      );

  Map<String, dynamic> toJson() => {
        'kikuyu': kikuyu,
        'english': english,
        if (ipa != null) 'ipa': ipa,
        if (audioAsset != null) 'audioAsset': audioAsset,
      };
}

class CardQuizModel {
  final QuizType type;
  final String question;
  final List<String> options;
  final String answer;
  final String explanation;

  const CardQuizModel({
    required this.type,
    required this.question,
    required this.options,
    required this.answer,
    required this.explanation,
  });

  factory CardQuizModel.fromJson(Map<String, dynamic> json) => CardQuizModel(
        type: QuizType.values.byName(json['type'] as String),
        question: json['question'] as String,
        options: (json['options'] as List).cast<String>(),
        answer: json['answer'] as String,
        explanation: json['explanation'] as String,
      );

  Map<String, dynamic> toJson() => {
        'type': type.name,
        'question': question,
        'options': options,
        'answer': answer,
        'explanation': explanation,
      };
}

/// Progress tracking models (for JSON serialization only - database uses drift-generated classes)

class ModuleProgressModel {
  final String moduleId;
  final String titleEn;
  final String titleKikuyu;
  final int order;
  final bool isUnlocked;
  final int completedLessons;
  final int totalLessons;
  final double progress;

  const ModuleProgressModel({
    required this.moduleId,
    required this.titleEn,
    required this.titleKikuyu,
    required this.order,
    required this.isUnlocked,
    required this.completedLessons,
    required this.totalLessons,
    required this.progress,
  });
}

class CurriculumCardWithProgressModel {
  final CurriculumCardModel card;
  final UserCurriculumProgressModel progress;

  const CurriculumCardWithProgressModel({
    required this.card,
    required this.progress,
  });
}

class UserCurriculumProgressModel {
  final int id;
  final int cardId;
  final bool isSeen;
  final bool isMastered;
  final int attempts;
  final int correctAttempts;
  final DateTime? lastReviewed;
  final DateTime? nextReview;
  final double easeFactor;
  final int intervalDays;
  final int repetitions;

  const UserCurriculumProgressModel({
    required this.id,
    required this.cardId,
    required this.isSeen,
    required this.isMastered,
    required this.attempts,
    required this.correctAttempts,
    required this.lastReviewed,
    required this.nextReview,
    required this.easeFactor,
    required this.intervalDays,
    required this.repetitions,
  });
}

class UserXPModel {
  final int id;
  final int totalXp;
  final int currentStreak;
  final int longestStreak;
  final DateTime? lastActiveDate;
  final String affinitiesJson;

  const UserXPModel({
    required this.id,
    required this.totalXp,
    required this.currentStreak,
    required this.longestStreak,
    required this.lastActiveDate,
    required this.affinitiesJson,
  });

  Map<String, int> get affinities => jsonDecode(affinitiesJson).cast<String, int>();
}