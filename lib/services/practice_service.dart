import 'dart:convert';
import 'dart:math';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_generative_ai/google_generative_ai.dart';
import '../data/app_database.dart';
import '../lessons/lesson_data.dart';
import '../lessons/study_content.dart';
import '../learning/learner_path.dart';
import '../models/practice.dart';
import '../providers.dart';
import '../knowledge/knowledge_index.dart';
import '../learning/adaptive_practice.dart';

/// API responses are untrusted; each question must cite exact text from a supplied slide.
/// This is structural/source validation, not native-speaker certification.
class AiPracticeValidator {
  static List<PracticeQuestion> parse(String raw, Map<String, SourceSlide> context, int limit) {
    final root = jsonDecode(raw);
    if (root is! Map || root['questions'] is! List) throw const FormatException('Invalid AI question bundle');
    final result = <PracticeQuestion>[];
    final seen = <String>{};
    for (final value in root['questions'] as List) {
      if (value is! Map) continue;
      final prompt = value['prompt']; final options = value['options']; final index = value['correctIndex'];
      final explanation = value['explanation']; final reference = value['reference']; final evidence = value['evidence'];
      if (prompt is! String || prompt.trim().isEmpty || prompt.length > 400 || options is! List ||
          options.length != 4 || options.any((v) => v is! String || v.trim().isEmpty || v.length > 200) ||
          index is! int || index < 0 || index >= 4 || explanation is! String || explanation.trim().isEmpty ||
          explanation.length > 1000 || reference is! String || evidence is! String || evidence.trim().length < 8 ||
          evidence.length > 1000) continue;
      final opts = options.cast<String>().map((v) => v.trim()).toList();
      if (opts.map((v) => v.toLowerCase()).toSet().length != 4) continue;
      final slide = context[reference];
      if (slide == null || !slide.body.contains(evidence) || !evidence.toLowerCase().contains(opts[index].toLowerCase())) continue;
      if (!seen.add(prompt.trim().toLowerCase())) continue;
      result.add(PracticeQuestion(id: 'ai_${result.length}', prompt: prompt.trim(), options: opts,
        correctIndex: index, explanation: '${explanation.trim()}\n\nSource excerpt: $evidence\nGrammar $reference · ${slide.sourceLabel}\nAI-generated; not native-speaker verified.', swahili: ''));
      if (result.length >= limit) break;
    }
    return result;
  }
}

class PracticeBuild {
  const PracticeBuild(this.session, {this.notice});
  final PracticeSession session;
  final String? notice;
}

class PracticeService {
  PracticeService(this.db, this.study, this.bundle, this.getKey, {Random? random, this.path}) : _random = random ?? Random();

  /// Lets a curriculum lesson id be used as a topic: it expands to the
  /// grammar sections that lesson draws on.
  final LearnerPath? path;
  List<String> _sections(String topic) => path?.lesson(topic)?.sources ?? [topic];
  bool _inTopic(String id, String? topic) => topic == null || _sections(topic).any((s) => id == s || id.startsWith('$s.'));
  final AppDatabase db;
  final StudyContent study;
  final LessonBundle bundle;
  final Future<String?> Function() getKey;
  final Random _random;
  late final KnowledgeIndex _index = KnowledgeIndex(study);
  static const modelName = String.fromEnvironment('GEMINI_PRACTICE_MODEL', defaultValue: 'gemini-3.8-flash');

  List<StudyQuestion> localPool(String? topic) => topic == null ? study.questions : study.questions.where((q) => _inTopic(q.lessonId, topic)).toList();
  String _dedup(PracticeQuestion q) => q.prompt.trim().toLowerCase();
  bool _valid(PracticeQuestion q) => q.type == QuestionType.multipleChoice && q.options.length >= 2 &&
      q.correctIndex >= 0 && q.correctIndex < q.options.length && q.prompt.trim().isNotEmpty &&
      q.options.every((v) => v.trim().isNotEmpty) && q.options.map((v) => v.toLowerCase().trim()).toSet().length == q.options.length;
  List<PracticeQuestion> _local(String? topic) {
    final pool = [...localPool(topic)]..shuffle(_random);
    return pool.map((q) => _index.practice(q, _random)).whereType<PracticeQuestion>().toList();
  }
  PracticeQuestion _fromRow(PracticeQuestionRow row) => PracticeQuestion(id: row.id, prompt: row.prompt,
    options: (jsonDecode(row.optionsJson) as List).cast<String>(), correctIndex: row.correctIndex,
    explanation: row.explanation, swahili: row.swahili);
  Future<List<PracticeQuestion>> _cached() async {
    final sessions = await db.getAllPracticeSessions();
    final list = <PracticeQuestion>[];
    for (final session in sessions) {
      if (!session.id.startsWith('p3_')) continue;
      for (final q in session.questions) {
        if (q.id.endsWith('|ai') && _valid(q)) list.add(q);
      }
    }
    return list..shuffle(_random);
  }
  Future<List<PracticeQuestion>> _review() async {
    // Deduplicate all attempts by prompt before checking due time, so a previously
    // rescheduled card is not immediately offered from an older duplicate row.
    final rows = await db.getArchivedQuestions();
    final latest = <String, PracticeQuestionRow>{};
    rows.sort((a,b) {
      final order = (b.answeredAt ?? DateTime.fromMillisecondsSinceEpoch(0)).compareTo(a.answeredAt ?? DateTime.fromMillisecondsSinceEpoch(0));
      return order != 0 ? order : b.id.compareTo(a.id);
    });
    for (final row in rows) {
      if (!row.id.startsWith('p3_')) continue;
      latest.putIfAbsent(row.prompt.trim().toLowerCase(), () => row);
    }
    final now = DateTime.now();
    final due = latest.values.where((r) => r.nextReview == null || !r.nextReview!.isAfter(now)).toList()
      ..sort((a,b) => (a.nextReview ?? now).compareTo(b.nextReview ?? now));
    return due.map(_fromRow).where(_valid).toList();
  }
  Future<int> dueCount() async => (await _review()).length;
  Future<int> cachedCount() async => (await _cached()).map(_dedup).toSet().length;

  Future<List<PracticeQuestion>> _generate(String? topic, int count) async {
    final key = (await getKey())?.trim() ?? '';
    if (key.isEmpty) throw StateError('Configure your Gemini API key in Settings');
    final lessons = bundle.lessons.values.where((l) => !l.referenceOnly && _inTopic(l.id, topic)).toList()..shuffle(_random);
    final sources = <String, SourceSlide>{};
    var chars = 0;
    for (final lesson in lessons) {
      final indices = List<int>.generate(lesson.slides.length, (i) => i)..shuffle(_random);
      for (final i in indices.take(topic == null ? 2 : 8)) {
        final slide = lesson.slides[i];
        if (slide.body.length < 100 || chars + slide.body.length > 24000) continue;
        sources['${lesson.id}:${i+1}'] = slide;
        chars += slide.body.length;
        if (sources.length >= 24) break;
      }
      if (sources.length >= 24) break;
    }
    if (sources.isEmpty) throw StateError('No usable grammar context for this topic');
    final model = GenerativeModel(model: modelName, apiKey: key,
      generationConfig: GenerationConfig(temperature: 0.25, responseMimeType: 'application/json', responseSchema: Schema.object(properties: {
        'questions': Schema.array(items: Schema.object(properties: {
          'prompt': Schema.string(), 'options': Schema.array(items: Schema.string()),
          'correctIndex': Schema.integer(), 'explanation': Schema.string(), 'reference': Schema.string(), 'evidence': Schema.string(),
        }, requiredProperties: ['prompt','options','correctIndex','explanation','reference','evidence'])),
      }, requiredProperties: ['questions'])),
      systemInstruction: Content.system('Write Gĩkũyũ study questions only from the supplied grammar excerpts. Do not invent translations or pronunciation. Each has exactly four distinct options, one unambiguous correct answer and an English explanation. Copy an exact contiguous evidence substring that includes the exact correct option; reference must be the supplied key. Keep ĩ and ũ unchanged. Return JSON only.'));
    final contextText = sources.entries.map((e) => '[${e.key}]\n${e.value.body}').join('\n\n');
    final prompt = 'Create up to $count different multiple-choice questions. Use simple vocabulary, source sentence translations or grammar facts. Do not use placeholders.\n$contextText';
    final response = await model.generateContent([Content.text(prompt)]).timeout(const Duration(seconds: 45));
    return AiPracticeValidator.parse(response.text ?? '', sources, count);
  }

  Future<PracticeBuild> start({required PracticeSource source, required int count, String? topic}) async {
    if (count < 1 || count > 30) throw ArgumentError('Session size must be 1–30');
    if (source == PracticeSource.challenge) count = 5;
    final adaptive = source == PracticeSource.challenge || source == PracticeSource.mistakes;
    final history = adaptive ? await db.getAllPracticeSessions() : <PracticeSession>[];
    if (source == PracticeSource.challenge) {
      final existing = dailyChallengeFor(history, DateTime.now());
      if (existing != null) return PracticeBuild(existing, notice: 'Today’s challenge is already saved.');
    }
    final selected = <({PracticeQuestion q, String origin})>[];
    final used = <String>{};
    void take(Iterable<PracticeQuestion> candidates, String origin, int target) {
      for (final q in candidates) {
        if (selected.length >= target) break;
        if (_valid(q) && used.add(_dedup(q))) selected.add((q: q, origin: origin));
      }
    }
    String? notice;
    if (adaptive) {
      final pool = _local(source == PracticeSource.challenge ? null : topic);
      final byKey = {for (final q in pool) practiceIdentity(q): q};
      final misses = latestMistakes(history, byKey.keys.toSet());
      // Reserve up to three rounds for mistakes, and fill the challenge with
      // fresh source-backed practice. Mistake-only mode never adds random items.
      take(misses.map((key) => byKey[key]!), 'local', source == PracticeSource.challenge ? 3 : count);
      if (source == PracticeSource.challenge) take(pool, 'local', count);
    } else if (source == PracticeSource.review) {
      take(await _review(), 'review', count);
    } else if (source == PracticeSource.cached) {
      take(await _cached(), 'ai', count);
    } else if (source == PracticeSource.daily) {
      take(_local(topic), 'local', count);
    } else {
      final target = source == PracticeSource.mixed ? (count + 1) ~/ 2 : count;
      try {
        take(await _generate(topic, target), 'ai', target);
        if (selected.length < target) notice = 'Some AI questions did not pass validation.';
      } catch (_) {
        notice = 'AI generation unavailable or invalid. Using offline curriculum where available.';
      }
      final aiCount = selected.length;
      take(_local(topic), 'local', count);
      if (aiCount == 0) {
        source = PracticeSource.daily;
      } else if (aiCount != selected.length) {
        source = PracticeSource.mixed;
      } else {
        source = PracticeSource.generated;
      }
      if (aiCount < target && selected.isNotEmpty) {
        final reason = notice ?? 'AI returned fewer usable questions.';
        notice = '$reason $aiCount AI, ${selected.length-aiCount} offline.';
      }
    }
    if (selected.isEmpty) throw StateError(source == PracticeSource.mistakes ? 'No outstanding source-backed mistakes in this selection. Try ordinary practice first.' : source == PracticeSource.review ? 'No questions are due for revision yet.' : source == PracticeSource.cached ? 'No saved AI questions yet. Generate a session first.' : 'No questions available for this topic. Select another topic or all topics.');
    if (selected.length < count) {
      final prefix = notice == null ? '' : '$notice ';
      notice = '${prefix}Only ${selected.length} distinct questions are available; the session length has been adjusted.';
    }
    if (source == PracticeSource.mixed) selected.shuffle(_random);
    final now = DateTime.now();
    final id = 'p3_${now.microsecondsSinceEpoch}_${_random.nextInt(1 << 30)}';
    final questions = <PracticeQuestion>[];
    for (var i = 0; i < selected.length; i++) {
      final entry = selected[i]; final q = entry.q;
      final choices = [...q.options]..shuffle(_random);
      final order = i.toString().padLeft(3, '0');
      final suffix = entry.origin == 'review' ? '|${q.id}' : '';
      final qid = '${id}_$order|${entry.origin}$suffix';
      questions.add(PracticeQuestion(id: qid, prompt: q.prompt, options: choices, correctIndex: choices.indexOf(q.options[q.correctIndex]), explanation: q.explanation, swahili: q.swahili));
    }
    final session = PracticeSession(id: id, createdAt: now, questions: questions, source: source);
    await db.createPracticeSession(session);
    return PracticeBuild(session, notice: notice);
  }
}

final practiceServiceProvider = FutureProvider<PracticeService>((ref) async {
  final db = ref.watch(dbProvider);
  final storage = ref.watch(secureStorageProvider);
  final pathFuture = ref.watch(learnerPathProvider.future);
  final bundleFuture = ref.watch(lessonBundleProvider.future);
  final studyFuture = ref.watch(studyContentProvider.future);
  return PracticeService(db, await studyFuture, await bundleFuture, storage.getGeminiApiKey, path: await pathFuture);
});
