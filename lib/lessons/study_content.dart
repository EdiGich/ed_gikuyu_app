import 'dart:convert';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'lesson_data.dart';
import '../models/practice.dart';

class TeachingCard {
  const TeachingCard({required this.kind, required this.form, required this.meaning,
    required this.evidence, this.morph, this.gloss, this.nounClass, this.prefix});
  final String kind, form, meaning, evidence;
  final String? morph, gloss, nounClass, prefix;
  factory TeachingCard.fromJson(Map<String, dynamic> j) => TeachingCard(
    kind: j['kind'] as String, form: j['form'] as String, meaning: j['meaning'] as String,
    evidence: j['evidence'] as String, morph: j['morph'] as String?, gloss: j['gloss'] as String?,
    nounClass: j['nounClass'] as String?, prefix: j['prefix'] as String?);
}

class StudyQuestion {
  const StudyQuestion({required this.id, required this.lessonId, required this.slideIndex,
    required this.kind, required this.prompt, required this.options,
    required this.correctIndex, required this.evidence, required this.explanation});
  final String id, lessonId, kind, prompt, evidence, explanation;
  final int slideIndex, correctIndex;
  final List<String> options;
  factory StudyQuestion.fromJson(Map<String, dynamic> j) {
    final q = StudyQuestion(id: j['id'] as String, lessonId: j['lessonId'] as String,
      slideIndex: j['slideIndex'] as int, kind: j['kind'] as String, prompt: j['prompt'] as String,
      options: (j['options'] as List).cast<String>(), correctIndex: j['correctIndex'] as int,
      evidence: j['evidence'] as String, explanation: j['explanation'] as String);
    if (q.prompt.trim().isEmpty || q.options.length != 4 || q.options.any((s) => s.trim().isEmpty) ||
      q.options.map((s) => s.trim().toLowerCase()).toSet().length != 4 ||
      q.correctIndex < 0 || q.correctIndex >= q.options.length || q.evidence.trim().isEmpty) {
      throw const FormatException('Invalid study question');
    }
    return q;
  }
  PracticeQuestion asPractice(String id) => PracticeQuestion(id: id, prompt: prompt,
    options: options, correctIndex: correctIndex, explanation: explanation, swahili: '');
}

class StudyContent {
  const StudyContent(this.slides, this.questions);
  final Map<String, List<TeachingCard>> slides;
  final List<StudyQuestion> questions;
  List<TeachingCard> cardsFor(String id, int index) => slides['$id:$index'] ?? const [];
  List<StudyQuestion> questionsFor(String id, {bool descendants = true}) => questions.where((q) =>
    q.lessonId == id || (descendants && q.lessonId.startsWith('$id.'))).toList();
  factory StudyContent.fromJson(Map<String, dynamic> j) {
    if (j['version'] != 1) throw const FormatException('Unsupported study content');
    return StudyContent((j['slides'] as Map<String, dynamic>).map((key, value) => MapEntry(key,
      (value as List).map((v) => TeachingCard.fromJson(v as Map<String, dynamic>)).toList())),
      (j['questions'] as List).map((v) => StudyQuestion.fromJson(v as Map<String, dynamic>)).toList());
  }
}

final studyContentProvider = FutureProvider<StudyContent>((ref) async {
  final bundle = await ref.watch(lessonBundleProvider.future);
  final data = jsonDecode(await rootBundle.loadString('assets/lessons/study_content.json')) as Map<String, dynamic>;
  if (data['sourceSha256'] != bundle.sourceSha256) {
    throw const FormatException('Study source checksum mismatch');
  }
  final content = StudyContent.fromJson(data);
  // Reject a stale overlay rather than silently teach from a different source.
  for (final entry in content.slides.entries) {
    final parts = entry.key.split(':');
    final lesson = bundle.lesson(parts.first);
    final index = int.parse(parts.last);
    if (lesson == null || index < 0 || index >= lesson.slides.length ||
        entry.value.any((c) => !lesson.slides[index].body.contains(c.evidence))) {
      throw const FormatException('Study slide evidence mismatch');
    }
  }
  for (final q in content.questions) {
    final lesson = bundle.lesson(q.lessonId);
    if (lesson == null || q.slideIndex < 0 || q.slideIndex >= lesson.slides.length ||
        !lesson.slides[q.slideIndex].body.contains(q.evidence)) {
      throw const FormatException('Practice evidence mismatch');
    }
  }
  return content;
});
