// Plain data classes for assets/curriculum/curriculum.json and for Gemini output.

class SeedItem {
  const SeedItem({required this.kikuyu, required this.en, this.note});
  final String kikuyu, en;
  final String? note;

  factory SeedItem.fromJson(Map<String, dynamic> j) =>
      SeedItem(kikuyu: j['kikuyu'], en: j['en'], note: j['note']);

  Map<String, dynamic> toJson() => {'kikuyu': kikuyu, 'en': en, if (note != null) 'note': note};
}

class LessonSpec {
  const LessonSpec({
    required this.id,
    required this.unitId,
    required this.position,
    required this.title,
    required this.objectives,
    required this.sourceSections,
    required this.seedItems,
    required this.cardTypes,
    required this.cardBudget,
    required this.needsNativeReview,
    required this.dependsOn,
    required this.teachingNotes,
  });

  final String id;
  final int unitId;
  final int position;
  final String title;
  final List<String> objectives;
  final List<String> sourceSections;
  final List<SeedItem> seedItems;
  final List<String> cardTypes;
  final int cardBudget;
  final bool needsNativeReview;
  final List<String> dependsOn;
  final String teachingNotes;

  factory LessonSpec.fromJson(Map<String, dynamic> j, int unitId, int position) => LessonSpec(
        id: j['id'],
        unitId: unitId,
        position: position,
        title: j['title'],
        objectives: List<String>.from(j['objectives']),
        sourceSections: List<String>.from(j['sourceSections']),
        seedItems: (j['seedItems'] as List).map((e) => SeedItem.fromJson(e)).toList(),
        cardTypes: List<String>.from(j['cardTypes']),
        cardBudget: j['cardBudget'],
        needsNativeReview: j['needsNativeReview'] ?? false,
        dependsOn: List<String>.from(j['dependsOn']),
        teachingNotes: j['teachingNotes'] ?? '',
      );
}

class UnitSpec {
  const UnitSpec({required this.id, required this.titleKikuyu, required this.titleEn, required this.titleSw, required this.level, required this.lessons});
  final int id;
  final String titleKikuyu, titleEn, titleSw, level;
  final List<LessonSpec> lessons;
}

class Curriculum {
  const Curriculum({required this.version, required this.orthographyRules, required this.units});
  final int version;
  final List<String> orthographyRules;
  final List<UnitSpec> units;

  Iterable<LessonSpec> get allLessons => units.expand((u) => u.lessons);

  LessonSpec? lesson(String id) {
    for (final l in allLessons) {
      if (l.id == id) return l;
    }
    return null;
  }

  factory Curriculum.fromJson(Map<String, dynamic> j) => Curriculum(
        version: j['version'],
        orthographyRules: List<String>.from(j['orthography']['rules']),
        units: (j['units'] as List).map((u) {
          final id = u['id'] as int;
          var pos = 0;
          return UnitSpec(
            id: id,
            titleKikuyu: u['titleKikuyu'],
            titleEn: u['titleEn'],
            titleSw: u['titleSw'],
            level: u['level'],
            lessons: (u['lessons'] as List).map((l) => LessonSpec.fromJson(l, id, pos++)).toList(),
          );
        }).toList(),
      );
}

/// verified = seed item from the grammar; grounded = found in the excerpt; draft = AI only.
enum CardStatus { verified, grounded, draft }

class GeneratedCard {
  GeneratedCard({
    required this.kikuyu,
    required this.english,
    this.swahili = '',
    this.phonetic = '',
    this.cardType = 'vocab',
    this.grammarNote = '',
    this.exampleKikuyu = '',
    this.exampleEnglish = '',
    this.sourceRef = 'none',
    this.status = CardStatus.draft,
  });

  String kikuyu, english, swahili, phonetic, cardType, grammarNote, exampleKikuyu, exampleEnglish, sourceRef;
  CardStatus status;

  factory GeneratedCard.fromJson(Map<String, dynamic> j) => GeneratedCard(
        kikuyu: (j['kikuyu'] ?? '').toString().trim(),
        english: (j['english'] ?? '').toString().trim(),
        swahili: (j['swahili'] ?? '').toString().trim(),
        phonetic: (j['phonetic'] ?? '').toString().trim(),
        cardType: (j['cardType'] ?? 'vocab').toString(),
        grammarNote: (j['grammarNote'] ?? '').toString().trim(),
        exampleKikuyu: (j['exampleKikuyu'] ?? '').toString().trim(),
        exampleEnglish: (j['exampleEnglish'] ?? '').toString().trim(),
        sourceRef: (j['sourceRef'] ?? 'none').toString(),
      );

  Map<String, dynamic> toJson() => {
        'kikuyu': kikuyu,
        'english': english,
        'swahili': swahili,
        'phonetic': phonetic,
        'cardType': cardType,
        'grammarNote': grammarNote,
        'exampleKikuyu': exampleKikuyu,
        'exampleEnglish': exampleEnglish,
        'sourceRef': sourceRef,
        'status': status.name,
      };
}