import 'dart:convert';
import 'dart:math';
import 'package:drift/native.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gikuyu_app/data/app_database.dart';
import 'package:gikuyu_app/lessons/lesson_data.dart';
import 'package:gikuyu_app/lessons/study_content.dart';
import 'package:gikuyu_app/models/practice.dart';
import 'package:gikuyu_app/services/practice_lifecycle.dart';
import 'package:gikuyu_app/services/practice_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late StudyContent study;
  late LessonBundle bundle;
  late AppDatabase db;
  late PracticeService service;

  setUpAll(() async {
    bundle = LessonBundle.fromJson(jsonDecode(await rootBundle.loadString('assets/lessons/lessons.json')) as Map<String,dynamic>);
    final raw = jsonDecode(await rootBundle.loadString('assets/lessons/study_content.json')) as Map<String,dynamic>;
    expect(raw['sourceSha256'], bundle.sourceSha256);
    study = StudyContent.fromJson(raw);
  });
  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    service = PracticeService(db, study, bundle, () async => null, random: Random(3));
  });
  tearDown(() async => db.close());

  test('Source cards and every question preserve evidence and valid answer options', () {
    expect(study.questions.length, greaterThanOrEqualTo(750));
    expect(study.slides.length, greaterThanOrEqualTo(600));
    expect(study.questions.map((q) => q.id).toSet().length, study.questions.length);
    for (final entry in study.slides.entries) {
      final parts = entry.key.split(':');
      final body = bundle.lesson(parts.first)!.slides[int.parse(parts.last)].body;
      for (final c in entry.value) { expect(body, contains(c.evidence)); }
    }
    for (final q in study.questions) {
      expect(bundle.lesson(q.lessonId)!.slides[q.slideIndex].body, contains(q.evidence));
      expect(q.options.length, 4);
      expect(q.options.toSet().length, 4);
      expect(q.correctIndex, inInclusiveRange(0, 3));
    }
    final cards = study.cardsFor('1.1.1', 1);
    expect(cards.map((c) => c.form), containsAll(['tua','kua','mbũtũ','mbũkũ','mata','maka']));
  });

  for (final count in [5,10,20,30]) {
    test('Offline session of $count questions completes without wrapping', () async {
      // A key resolver which throws ensures offline generation does not even read a key.
      final offline = PracticeService(db, study, bundle, () async => throw StateError('Offline must not request a key'), random: Random(4));
      var session = (await offline.start(source: PracticeSource.daily, count: count)).session;
      expect(session.questions.length, count);
      expect(session.questions.map((q) => q.id).toSet().length, count);
      expect(session.questions.map((q) => q.prompt).toSet().length, count);
      for (var i = 0; i < count; i++) {
        expect(session.currentIndex, i);
        expect(session.isCompleted, isFalse);
        expect(session.currentQuestion.isAnswered, isFalse);
        final q = session.currentQuestion;
        session = await db.recordPracticeAnswer(session.id, i, q.correctIndex);
        expect(session.answeredCount, i + 1);
        final resumed = (await db.latestIncompletePractice())!;
        expect(resumed.currentIndex, i);
        expect(resumed.currentQuestion.userAnswer, q.correctIndex);
        expect(resumed.questions.map((q) => q.id), session.questions.map((q) => q.id));
        session = await db.advancePractice(session.id, i);
      }
      expect(session.isCompleted, isTrue);
      expect(session.score, count);
      expect(session.currentIndex, count - 1);
      expect(await db.latestIncompletePractice(), isNull);
      final persisted = (await db.getPracticeSession(session.id))!;
      expect(persisted.score, count);
      expect(persisted.isCompleted, isTrue);
      expect(persisted.completedAt, isNotNull);
      await expectLater(db.advancePractice(session.id, count - 1), throwsStateError);
    });
  }

  test('Unanswered questions cannot advance and duplicate answer is rejected', () async {
    final s = (await service.start(source: PracticeSource.daily, count: 5)).session;
    expect(() => PracticeLifecycle.advance(s, DateTime.now()), throwsStateError);
    await expectLater(db.advancePractice(s.id, 0), throwsStateError);
    await db.recordPracticeAnswer(s.id, 0, 0);
    await expectLater(db.recordPracticeAnswer(s.id, 0, 1), throwsStateError);
    await db.advancePractice(s.id, 0);
    await expectLater(db.advancePractice(s.id, 0), throwsStateError);
  });

  test('Wrong answer is due for revision; review reschedules the archived original', () async {
    var s = (await service.start(source: PracticeSource.daily, count: 5)).session;
    final original = s.currentQuestion.id;
    final wrong = (s.currentQuestion.correctIndex + 1) % s.currentQuestion.options.length;
    s = await db.recordPracticeAnswer(s.id, 0, wrong);
    expect(await service.dueCount(), 1);
    final revision = (await service.start(source: PracticeSource.review, count: 5)).session;
    expect(revision.questions.length, 1);
    expect(revision.currentQuestion.id, endsWith('|review|$original'));
    final reviewed = await db.recordPracticeAnswer(revision.id, 0, revision.currentQuestion.correctIndex);
    expect(reviewed.correctCount, 1);
    final finished = await db.advancePractice(revision.id, 0);
    expect(finished.score, 1);
    expect(finished.isCompleted, isTrue);
    expect(await service.dueCount(), 0);
  });

  test('Missing Gemini key falls back to a labelled offline session', () async {
    final build = await service.start(source: PracticeSource.generated, count: 5);
    expect(build.session.source, PracticeSource.daily);
    expect(build.session.questions.length, 5);
    expect(build.notice, contains('offline'));
  });

  test('AI validation rejects duplicate options, invented evidence, invalid index and reference', () {
    final slide = bundle.lesson('1.1.1')!.slides[1];
    final valid = <String,dynamic>{'prompt': 'What does tua mean in this example?',
      'options': ['spit!', 'die!', 'army', 'rabbit'], 'correctIndex': 0,
      'explanation': 'The minimal pair contrasts tua and kua.', 'reference': '1.1.1:2',
      'evidence': 'tua       ‘spit!’'};
    expect(slide.body, contains(valid['evidence']));
    final invalid = [
      {...valid, 'prompt': 'Bad options', 'options': ['spit!', 'SPIT!', 'army', 'rabbit']},
      {...valid, 'prompt': 'Bad evidence', 'evidence': 'Invented quotation.'},
      {...valid, 'prompt': 'Bad index', 'correctIndex': 5},
      {...valid, 'prompt': 'Bad reference', 'reference': 'unknown'},
      {...valid, 'prompt': 'Wrong source answer', 'correctIndex': 1},
    ];
    final result = AiPracticeValidator.parse(jsonEncode({'questions': [valid, ...invalid, valid]}), {'1.1.1:2': slide}, 10);
    expect(result.length, 1);
    expect(result.first.options[result.first.correctIndex], 'spit!');
    expect(result.first.explanation, contains('AI-generated'));
  });

  test('Saved AI question can be reused offline; answers reset and IDs do not collide', () async {
    const q = PracticeQuestion(id: 'p3_cached_000|ai', prompt: 'Example question', options: ['one','two','three','four'], correctIndex: 0, explanation: 'Source note', swahili: '', isAnswered: true, userAnswer: 0);
    await db.createPracticeSession(PracticeSession(id: 'p3_cached', createdAt: DateTime.now(), questions: [q], source: PracticeSource.generated));
    final cached = await service.start(source: PracticeSource.cached, count: 5);
    expect(cached.session.questions.length, 1);
    expect(cached.session.questions.first.id, isNot(q.id));
    expect(cached.session.questions.first.isAnswered, isFalse);
    expect(cached.session.questions.first.options[cached.session.questions.first.correctIndex], 'one');
    expect(cached.notice, contains('adjusted'));
  });

  test('Backup preserves practice sessions and answers', () async {
    final s = (await service.start(source: PracticeSource.daily, count: 5)).session;
    await db.recordPracticeAnswer(s.id, 0, 0);
    final backup = await db.exportJson();
    final restored = AppDatabase.forTesting(NativeDatabase.memory());
    try {
      await restored.importJson(backup);
      final r = (await restored.getPracticeSession(s.id))!;
      expect(r.currentQuestion.isAnswered, isTrue);
      expect(r.currentQuestion.userAnswer, 0);
      expect(r.questions.map((q) => q.id), s.questions.map((q) => q.id));
    } finally { await restored.close(); }
  });
}
