import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import '../curriculum/curriculum_models.dart';
import '../models/practice.dart';
import '../services/practice_lifecycle.dart';

part 'app_database.g.dart';

class Units extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get titleKikuyu => text()();
  TextColumn get titleSwahili => text()();
  TextColumn get description => text()();
  IntColumn get totalLessons => integer().withDefault(const Constant(6))();
  IntColumn get completedLessons => integer().withDefault(const Constant(0))();
  BoolColumn get isDownloaded => boolean().withDefault(const Constant(true))();
}

class Flashcards extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get unitId => integer().references(Units, #id)();
  TextColumn get kikuyuPhrase => text()(); // keep UTF-8 diacritics: ĩ ũ
  TextColumn get swahiliTranslation => text()();
  TextColumn get englishTranslation => text()();
  TextColumn get phoneticGuide => text()();
  TextColumn get grammarNote => text()();
  TextColumn get audioAssetPath => text().nullable()();
  // --- curriculum (schema v3) ---
  TextColumn get lessonId => text().nullable()();              // e.g. 'u2l1'
  TextColumn get cardType => text().withDefault(const Constant('vocab'))();
  TextColumn get status => text().withDefault(const Constant('draft'))(); // verified | grounded | draft
  TextColumn get sourceRef => text().nullable()();             // 'seed' | 'excerpt:2.2.4.1' | 'none'
  TextColumn get exampleKikuyu => text().withDefault(const Constant(''))();
  TextColumn get exampleEnglish => text().withDefault(const Constant(''))();
  // curriculum card content (schema v4)
  TextColumn get frontJson => text().nullable()();             // JSON of CardFaceModel
  TextColumn get backJson => text().nullable()();              // JSON of CardFaceModel
  // SM-2 state
  IntColumn get repetitions => integer().withDefault(const Constant(0))();
  RealColumn get easeFactor => real().withDefault(const Constant(2.5))();
  IntColumn get intervalDays => integer().withDefault(const Constant(1))();
  DateTimeColumn get nextReviewAt => dateTime().withDefault(currentDateAndTime)();
}

class SavedTutorNotes extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get userPrompt => text()();
  TextColumn get aiCorrection => text()();
  TextColumn get swahiliEquivalent => text()();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
}

/// Lessons table for curriculum-generated flashcards
class Lessons extends Table {
  TextColumn get id => text()(); // curriculum lesson id, e.g. 'u2l1'
  IntColumn get unitId => integer().references(Units, #id)();
  IntColumn get position => integer()();
  TextColumn get title => text()();
  /// pending | generated | seed_only (generation failed or no key; retry later)
  TextColumn get status => text().withDefault(const Constant('pending'))();
  DateTimeColumn get generatedAt => dateTime().nullable()();
  @override
  Set<Column> get primaryKey => {id};
}

/// Practice sessions table
@DataClassName('PracticeSessionRow')
class PracticeSessions extends Table {
  TextColumn get id => text()(); // e.g. 'daily_20240115' or 'gen_20240115_1'
  TextColumn get source => text().withDefault(const Constant('generated'))(); // 'daily' | 'generated'
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
  IntColumn get currentIndex => integer().withDefault(const Constant(0))();
  BoolColumn get isCompleted => boolean().withDefault(const Constant(false))();
  DateTimeColumn get completedAt => dateTime().nullable()();
  IntColumn get score => integer().nullable()();
  @override
  Set<Column> get primaryKey => {id};
}

/// Practice questions table
@DataClassName('PracticeQuestionRow')
class PracticeQuestions extends Table {
  TextColumn get id => text()();
  TextColumn get sessionId => text().references(PracticeSessions, #id)();
  TextColumn get prompt => text()();
  TextColumn get optionsJson => text()(); // JSON array of options
  IntColumn get correctIndex => integer()();
  TextColumn get explanation => text()();
  TextColumn get swahili => text()();
  TextColumn get type => text().withDefault(const Constant('multipleChoice'))(); // 'multipleChoice' | 'cloze'
  TextColumn get clozeAnswer => text().nullable()();
  BoolColumn get isArchived => boolean().withDefault(const Constant(false))();
  BoolColumn get isAnswered => boolean().withDefault(const Constant(false))();
  IntColumn get userAnswer => integer().nullable()();
  DateTimeColumn get answeredAt => dateTime().nullable()();
  // SM-2 fields for archived review
  IntColumn get repetitions => integer().withDefault(const Constant(0))();
  RealColumn get easeFactor => real().withDefault(const Constant(2.5))();
  IntColumn get intervalDays => integer().withDefault(const Constant(1))();
  DateTimeColumn get nextReview => dateTime().nullable()();
  @override
  Set<Column> get primaryKey => {id};
}

@DriftDatabase(tables: [Units, Flashcards, SavedTutorNotes, Lessons, PracticeSessions, PracticeQuestions])
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(_open());
  AppDatabase.forTesting(QueryExecutor executor) : super(executor);

  @override
  int get schemaVersion => 5;

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onCreate: (m) async => m.createAll(),
        onUpgrade: (m, from, to) async {
          if (from < 2) {
            // v1 -> v2: curriculum tables were added in v2 but are now deprecated
            // We don't create them anymore, but we need to handle migration from v1
            // The old curriculum tables (if they exist) will be ignored
          }
          if (from < 3) {
            // v2 -> v3: curriculum-generated flashcards system
            await m.createTable(lessons);
            await m.addColumn(flashcards, flashcards.lessonId);
            await m.addColumn(flashcards, flashcards.cardType);
            await m.addColumn(flashcards, flashcards.status);
            await m.addColumn(flashcards, flashcards.sourceRef);
            await m.addColumn(flashcards, flashcards.exampleKikuyu);
            await m.addColumn(flashcards, flashcards.exampleEnglish);
            // The v1 hand-written seed cards were never verified: drop the ones never reviewed.
            await (delete(flashcards)..where((c) => c.repetitions.equals(0))).go();
          }
          if (from < 4) {
            // v3 -> v4: add frontJson and backJson columns for curriculum card content
            await m.addColumn(flashcards, flashcards.frontJson);
            await m.addColumn(flashcards, flashcards.backJson);
          }
          if (from < 5) {
            // v4 -> v5: practice sessions and questions tables
            await m.createTable(practiceSessions);
            await m.createTable(practiceQuestions);
          }
        },
      );



  // ===== CURRICULUM DAO METHODS =====

  Future<void> syncUnitsAndLessons(Curriculum c) async {
    await batch((b) {
      for (final u in c.units) {
        b.insert(
          units,
          UnitsCompanion.insert(
            id: Value(u.id), titleKikuyu: u.titleKikuyu, titleSwahili: u.titleSw,
            description: u.titleEn, totalLessons: Value(u.lessons.length),
            isDownloaded: const Value(false),
          ),
          mode: InsertMode.insertOrIgnore,
        );
        for (final l in u.lessons) {
          b.insert(
            lessons,
            LessonsCompanion.insert(id: l.id, unitId: u.id, position: l.position, title: l.title),
            mode: InsertMode.insertOrIgnore,
          );
        }
      }
    });
  }

  Future<Lesson?> lessonRow(String id) =>
      (select(lessons)..where((l) => l.id.equals(id))).getSingleOrNull();

  Future<List<Flashcard>> cardsForLesson(String lessonId) =>
      (select(flashcards)..where((c) => c.lessonId.equals(lessonId))).get();

  /// Insert new cards, update content of existing ones, and NEVER touch their SM-2 progress.
  Future<void> saveLessonCards(LessonSpec spec, List<GeneratedCard> cards, {required String status}) =>
      transaction(() async {
        final existing = {for (final c in await cardsForLesson(spec.id)) c.kikuyuPhrase.toLowerCase(): c};
        for (final g in cards) {
          final companion = FlashcardsCompanion(
            unitId: Value(spec.unitId), lessonId: Value(spec.id),
            kikuyuPhrase: Value(g.kikuyu), englishTranslation: Value(g.english),
            swahiliTranslation: Value(g.swahili), phoneticGuide: Value(g.phonetic),
            grammarNote: Value(g.grammarNote), cardType: Value(g.cardType),
            status: Value(g.status.name), sourceRef: Value(g.sourceRef),
            exampleKikuyu: Value(g.exampleKikuyu), exampleEnglish: Value(g.exampleEnglish),
          );
          final old = existing[g.kikuyu.toLowerCase()];
          if (old == null) {
            await into(flashcards).insert(companion);
          } else {
            await (update(flashcards)..where((f) => f.id.equals(old.id))).write(companion);
          }
        }
        await (update(lessons)..where((l) => l.id.equals(spec.id))).write(
            LessonsCompanion(status: Value(status), generatedAt: Value(DateTime.now())));
        final done = await (select(lessons)
              ..where((l) => l.unitId.equals(spec.unitId) & l.status.equals('pending').not()))
            .get();
        await (update(units)..where((u) => u.id.equals(spec.unitId)))
            .write(UnitsCompanion(completedLessons: Value(done.length)));
      });

  // ===== CORE DAO METHODS =====

  Stream<List<Unit>> watchUnits() => (select(units)..orderBy([(u) => OrderingTerm.asc(u.id)])).watch();

  Stream<List<Flashcard>> watchDue() => (select(flashcards)
        ..where((c) => c.nextReviewAt.isSmallerOrEqualValue(DateTime.now())))
      .watch();

  Stream<List<SavedTutorNote>> watchNotes() =>
      (select(savedTutorNotes)..orderBy([(n) => OrderingTerm.desc(n.createdAt)])).watch();

  Future<void> saveNote(String prompt, String correction, String swahili) =>
      into(savedTutorNotes).insert(SavedTutorNotesCompanion.insert(
          userPrompt: prompt, aiCorrection: correction, swahiliEquivalent: swahili));

  Future<void> markDownloaded(int unitId, bool value) =>
      (update(units)..where((u) => u.id.equals(unitId))).write(UnitsCompanion(isDownloaded: Value(value)));

  /// SM-2. quality: 0 (blackout) .. 5 (perfect).
  Future<void> review(Flashcard c, int quality) async {
    var reps = c.repetitions, interval = c.intervalDays, ease = c.easeFactor;
    if (quality < 3) {
      reps = 0;
      interval = 1;
    } else {
      reps++;
      interval = reps == 1 ? 1 : reps == 2 ? 6 : (interval * ease).round();
    }
    ease = max(1.3, ease + 0.1 - (5 - quality) * (0.08 + (5 - quality) * 0.02));
    await (update(flashcards)..where((f) => f.id.equals(c.id))).write(FlashcardsCompanion(
      repetitions: Value(reps),
      easeFactor: Value(ease),
      intervalDays: Value(interval),
      nextReviewAt: Value(DateTime.now().add(Duration(days: interval))),
    ));
  }

  // ---- No-sign-in backup: one JSON file the user can share / move to a new phone ----
  /// Consistent snapshot of every table, including generated lesson metadata.
  Future<String> exportJson() => transaction(() async {
    final data = {
      'version': 3,
      'practiceSessions': (await select(practiceSessions).get()).map((e) => e.toJson()).toList(),
      'practiceQuestions': (await select(practiceQuestions).get()).map((e) => e.toJson()).toList(),
      'units': (await select(units).get()).map((e) => e.toJson()).toList(),
      'lessons': (await select(lessons).get()).map((e) => e.toJson()).toList(),
      'flashcards': (await select(flashcards).get()).map((e) => e.toJson()).toList(),
      'savedTutorNotes': (await select(savedTutorNotes).get()).map((e) => e.toJson()).toList(),
    };
    return const JsonEncoder.withIndent('  ').convert(data);
  });

  /// Legacy import merges; full restore replaces all tables in one transaction.
  Future<void> importJson(String json, {bool replace = false}) async {
    final m = jsonDecode(json) as Map<String, dynamic>;
    if (m['version'] != 1 && m['version'] != 2 && m['version'] != 3) throw const FormatException('Unknown database backup version');
    if (replace && m['version'] != 3) throw const FormatException('Full restore requires version 3');
    List<T> rows<T>(String key, T Function(Map<String,dynamic>) parse) =>
        (m[key] as List).map((e) => parse(e as Map<String,dynamic>)).toList();
    final u=rows('units',Unit.fromJson);
    final f=rows('flashcards',Flashcard.fromJson);
    final n=rows('savedTutorNotes',SavedTutorNote.fromJson);
    final l=m['version']==3?rows('lessons',Lesson.fromJson):<Lesson>[];
    final ps=m['practiceSessions'] is List?rows('practiceSessions',PracticeSessionRow.fromJson):<PracticeSessionRow>[];
    final pq=m['practiceQuestions'] is List?rows('practiceQuestions',PracticeQuestionRow.fromJson):<PracticeQuestionRow>[];
    if (replace) {
      if (m['practiceSessions'] is! List || m['practiceQuestions'] is! List) throw const FormatException('Missing practice records');
      final unitIds=u.map((e)=>e.id).toSet(), sessionIds=ps.map((e)=>e.id).toSet();
      if(unitIds.length!=u.length || sessionIds.length!=ps.length ||
        f.map((e)=>e.id).toSet().length!=f.length || n.map((e)=>e.id).toSet().length!=n.length ||
        l.map((e)=>e.id).toSet().length!=l.length || pq.map((e)=>e.id).toSet().length!=pq.length ||
        f.any((e)=>!unitIds.contains(e.unitId)) || l.any((e)=>!unitIds.contains(e.unitId)) ||
        pq.any((e)=>!sessionIds.contains(e.sessionId))) throw const FormatException('Invalid backup record links');
      for(final session in ps) { PracticeSource.values.byName(session.source); }
      for(final q in pq) {
        final type=QuestionType.values.byName(q.type);
        final options=(jsonDecode(q.optionsJson) as List).cast<String>();
        if(type==QuestionType.multipleChoice && (q.correctIndex<0 || q.correctIndex>=options.length)) throw const FormatException('Invalid answer index');
      }
    }
    await transaction(() async {
      if(replace) {
        await delete(practiceQuestions).go(); await delete(practiceSessions).go();
        await delete(flashcards).go(); await delete(lessons).go();
        await delete(units).go(); await delete(savedTutorNotes).go();
      }
      await batch((b) {
        b.insertAll(units,u,mode:InsertMode.insertOrReplace);
        b.insertAll(lessons,l,mode:InsertMode.insertOrReplace);
        b.insertAll(flashcards,f,mode:InsertMode.insertOrReplace);
        b.insertAll(savedTutorNotes,n,mode:InsertMode.insertOrReplace);
        b.insertAll(practiceSessions,ps,mode:InsertMode.insertOrReplace);
        b.insertAll(practiceQuestions,pq,mode:InsertMode.insertOrReplace);
      });
    });
  }

  // ===== PRACTICE DAO METHODS =====

  Future<void> createPracticeSession(PracticeSession session) async {
    await batch((b) {
      b.insert(practiceSessions, PracticeSessionsCompanion.insert(
        id: session.id,
        source: Value(session.source.name),
        createdAt: Value(session.createdAt),
        currentIndex: Value(session.currentIndex),
        isCompleted: Value(session.isCompleted),
        completedAt: session.completedAt != null ? Value(session.completedAt!) : const Value.absent(),
        score: session.score != null ? Value(session.score!) : const Value.absent(),
      ));
      for (final q in session.questions) {
        b.insert(practiceQuestions, PracticeQuestionsCompanion.insert(
          id: q.id,
          sessionId: session.id,
          prompt: q.prompt,
          optionsJson: jsonEncode(q.options),
          correctIndex: q.correctIndex,
          explanation: q.explanation,
          swahili: q.swahili,
          type: Value(q.type.name),
          clozeAnswer: Value(q.clozeAnswer),
          isArchived: Value(q.isArchived),
          isAnswered: Value(q.isAnswered),
          userAnswer: Value(q.userAnswer),
          answeredAt: Value(q.answeredAt),
          repetitions: Value(q.repetitions),
          easeFactor: Value(q.easeFactor),
          intervalDays: Value(q.intervalDays),
          nextReview: Value(q.nextReview),
        ));
      }
    });
  }

  Future<PracticeSession?> getPracticeSession(String id) async {
    final sessionRow = await (select(practiceSessions)..where((s) => s.id.equals(id))).getSingleOrNull();
    if (sessionRow == null) return null;
    final questions = await (select(practiceQuestions)..where((q) => q.sessionId.equals(id))..orderBy([(q) => OrderingTerm.asc(q.id)])).get();
    return PracticeSession(
      id: sessionRow.id,
      source: PracticeSource.values.byName(sessionRow.source),
      createdAt: sessionRow.createdAt,
      currentIndex: sessionRow.currentIndex,
      isCompleted: sessionRow.isCompleted,
      completedAt: sessionRow.completedAt,
      score: sessionRow.score,
      questions: questions.map((q) => PracticeQuestion(
        id: q.id,
        prompt: q.prompt,
        options: (jsonDecode(q.optionsJson) as List).cast<String>(),
        correctIndex: q.correctIndex,
        explanation: q.explanation,
        swahili: q.swahili,
        type: QuestionType.values.byName(q.type),
        clozeAnswer: q.clozeAnswer,
        isArchived: q.isArchived,
        isAnswered: q.isAnswered,
        userAnswer: q.userAnswer,
        answeredAt: q.answeredAt,
        repetitions: q.repetitions,
        easeFactor: q.easeFactor,
        intervalDays: q.intervalDays,
        nextReview: q.nextReview,
      )).toList(),
    );
  }

  Future<List<PracticeSession>> getAllPracticeSessions() => transaction(() async {
    final sessions = await select(practiceSessions).get();
    final rows = await (select(practiceQuestions)..orderBy([(q) => OrderingTerm.asc(q.id)])).get();
    final bySession = <String,List<PracticeQuestionRow>>{};
    for (final row in rows) { bySession.putIfAbsent(row.sessionId, () => []).add(row); }
    final result = <PracticeSession>[];
    for (final s in sessions) {
      final questions = bySession[s.id] ?? const <PracticeQuestionRow>[];
      final questionsList = questions.map((q) => PracticeQuestion(
        id: q.id,
        prompt: q.prompt,
        options: (jsonDecode(q.optionsJson) as List).cast<String>(),
        correctIndex: q.correctIndex,
        explanation: q.explanation,
        swahili: q.swahili,
        type: QuestionType.values.byName(q.type),
        clozeAnswer: q.clozeAnswer,
        isArchived: q.isArchived,
        isAnswered: q.isAnswered,
        userAnswer: q.userAnswer,
        answeredAt: q.answeredAt,
        repetitions: q.repetitions,
        easeFactor: q.easeFactor,
        intervalDays: q.intervalDays,
        nextReview: q.nextReview,
      )).toList();
      result.add(PracticeSession(
        id: s.id,
        source: PracticeSource.values.byName(s.source),
        createdAt: s.createdAt,
        currentIndex: s.currentIndex,
        isCompleted: s.isCompleted,
        completedAt: s.completedAt,
        score: s.score,
        questions: questionsList,
      ));
    }
    return result;
  });

  /// Only new, ordered sessions are resumed. Older prototype data is retained.
  Future<PracticeSession?> latestIncompletePractice() async {
    final rows = await (select(practiceSessions)
      ..where((s) => s.isCompleted.equals(false) & s.id.like('p3_%'))
      ..orderBy([(s) => OrderingTerm.desc(s.createdAt), (s) => OrderingTerm.desc(s.id)])).get();
    for (final row in rows) {
      if (!row.id.startsWith('p3_')) continue;
      final session = await getPracticeSession(row.id);
      if (session != null && session.questions.isNotEmpty && session.currentIndex >= 0 && session.currentIndex < session.questions.length) return session;
    }
    return null;
  }

  /// Atomically persist the answer and its review schedule, without moving the cursor.
  Future<PracticeSession> recordPracticeAnswer(String id, int expectedIndex, int choice) => transaction(() async {
    final current = await getPracticeSession(id);
    if (current == null || current.currentIndex != expectedIndex) throw StateError('Session changed');
    final now = DateTime.now();
    final next = PracticeLifecycle.answer(current, choice, now);
    final q = next.currentQuestion;
    final correct = q.userAnswer == q.correctIndex;
    final isReview = current.source == PracticeSource.review;
    await (update(practiceQuestions)..where((r) => r.id.equals(q.id))).write(PracticeQuestionsCompanion(
      isAnswered: const Value(true), userAnswer: Value(choice), answeredAt: Value(now),
      isArchived: Value(!isReview), nextReview: Value(isReview ? null : correct ? now.add(const Duration(days: 1)) : now),
      repetitions: Value(correct && !isReview ? 1 : 0), intervalDays: const Value(1)));
    if (isReview) {
      // Review clones retain the original archived row ID; only that row is rescheduled.
      final marker = q.id.indexOf('|review|');
      if (marker < 0) throw StateError('Review origin missing');
      final original = q.id.substring(marker + '|review|'.length);
      await reviewArchivedQuestion(original, correct ? 4 : 1);
    }
    return (await getPracticeSession(id))!;
  });

  Future<PracticeSession> advancePractice(String id, int expectedIndex) => transaction(() async {
    final current = await getPracticeSession(id);
    if (current == null || current.currentIndex != expectedIndex) throw StateError('Session changed');
    final next = PracticeLifecycle.advance(current, DateTime.now());
    await (update(practiceSessions)..where((s) => s.id.equals(id))).write(PracticeSessionsCompanion(
      currentIndex: Value(next.currentIndex), isCompleted: Value(next.isCompleted),
      completedAt: Value(next.completedAt), score: Value(next.score)));
    return next;
  });

  Future<List<PracticeQuestionRow>> getArchivedQuestions() async {
    return (select(practiceQuestions)..where((q) => q.isArchived.equals(true))).get();
  }

  Future<void> updateQuestionAnswer(PracticeQuestion question) async {
    await (update(practiceQuestions)..where((q) => q.id.equals(question.id))).write(PracticeQuestionsCompanion(
      isAnswered: Value(question.isAnswered),
      userAnswer: question.userAnswer != null ? Value(question.userAnswer!) : const Value.absent(),
      answeredAt: question.answeredAt != null ? Value(question.answeredAt!) : const Value.absent(),
      isArchived: Value(question.isArchived),
    ));
  }

  Future<void> reviewArchivedQuestion(String questionId, int quality) async {
    final question = await (select(practiceQuestions)..where((q) => q.id.equals(questionId))).getSingleOrNull();
    if (question == null) return;

    var reps = question.repetitions;
    var interval = question.intervalDays;
    double ease = question.easeFactor;

    if (quality < 3) {
      reps = 0;
      interval = 1;
    } else {
      reps++;
      interval = reps == 1 ? 1 : reps == 2 ? 6 : (interval * ease).round();
    }
    ease = max(1.3, ease + 0.1 - (5 - quality) * (0.08 + (5 - quality) * 0.02));

    final nextReview = DateTime.now().add(Duration(days: interval));

    await (update(practiceQuestions)..where((q) => q.id.equals(questionId))).write(PracticeQuestionsCompanion(
      repetitions: Value(reps),
      intervalDays: Value(interval),
      easeFactor: Value(ease),
      nextReview: Value(nextReview),
      isArchived: const Value(true),
    ));
  }

  Future<List<PracticeQuestionRow>> getDueArchivedQuestions() async {
    final now = DateTime.now();
    return (select(practiceQuestions)
          ..where((q) => q.isArchived.equals(true) & (q.nextReview.isNull() | q.nextReview.isSmallerOrEqualValue(now))))
        .get();
  }

  // ---- No-sign-in backup: one JSON file the user can share / move to a new phone ----
  }

LazyDatabase _open() => LazyDatabase(() async {
      final dir = await getApplicationDocumentsDirectory();
      return NativeDatabase.createInBackground(File(p.join(dir.path, 'gikuyu.sqlite')));
    });