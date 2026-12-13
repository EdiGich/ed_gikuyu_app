import '../data/app_database.dart';
import 'card_validator.dart';
import 'curriculum_models.dart';
import 'curriculum_repository.dart';
import 'lesson_generator.dart';

/// Loads lessons on demand: DB first (works offline), Gemini only when a lesson has no cards yet.
class LessonService {
  LessonService(this.db, this.repo, this.generator, {this.generatorResolver});
  final AppDatabase db;
  final CurriculumRepository repo;
  /// null = no API key / offline: lessons fall back to verified seed items.
  final LessonGenerator? generator;
  /// Looks up the current API key (user key or default) each time a lesson is generated.
  final Future<LessonGenerator?> Function()? generatorResolver;

  /// Create unit rows + lesson rows from curriculum.json (idempotent).
  Future<void> syncCurriculum() async {
    final c = await repo.load();
    await db.syncUnitsAndLessons(c);
  }

  Future<List<Flashcard>> ensureLesson(String lessonId, {bool regenerate = false}) async {
    final c = await repo.load();
    final spec = c.lesson(lessonId)!;
    final existing = await db.cardsForLesson(lessonId);
    final row = await db.lessonRow(lessonId);
    if (!regenerate && existing.isNotEmpty && row?.status != 'seed_only') return existing;

    final known = await _knownWords(spec);
    final gen = generator ?? await generatorResolver?.call();
    GenerationOutcome out;
    if (gen == null) {
      out = GenerationOutcome(LessonGenerator.seedOnly(spec), const {}, error: 'No API key');
    } else {
      out = await gen.generate(
        lesson: spec,
        excerpt: await repo.excerptFor(spec),
        knownWords: known,
        orthographyRules: c.orthographyRules,
      );
    }
    await db.saveLessonCards(spec, out.cards, status: out.error == null ? 'generated' : 'seed_only');
    return db.cardsForLesson(lessonId);
  }

  /// Download = make sure every lesson of a unit has cards stored locally.
  Future<void> ensureUnit(int unitId, {void Function(double)? onProgress}) async {
    final c = await repo.load();
    final unit = c.units.firstWhere((u) => u.id == unitId);
    final lessons = unit.lessons;
    for (var i = 0; i < lessons.length; i++) {
      await ensureLesson(lessons[i].id);
      onProgress?.call((i + 1) / lessons.length);
    }
    await db.markDownloaded(unitId, true);
  }

  /// Words from the lessons this one depends on, so examples stay at i + 1.
  Future<Set<String>> _knownWords(LessonSpec spec) async {
    final words = <String>{};
    for (final dep in spec.dependsOn) {
      for (final card in await db.cardsForLesson(dep)) {
        words.addAll(Kik.tokens(card.kikuyuPhrase));
      }
    }
    return words;
  }
}