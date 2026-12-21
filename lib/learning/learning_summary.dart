import '../domain/tutor_content.dart';
import '../grammar_path/grammar_path_data.dart';
import '../lessons/lesson_data.dart';
import '../lessons/reading_position.dart';
import '../lessons/study_content.dart';
import '../models/practice.dart';
import 'adaptive_practice.dart';
import 'learner_path.dart';

class LearningSource {
  const LearningSource(this.lessonId, this.slideIndex);
  final String lessonId;
  final int slideIndex;
}

/// Session IDs are regenerated and options shuffled. Match the stored source-backed
/// explanation and answer rather than guessing a topic from the prompt alone.
class LearningSourceIndex {
  LearningSourceIndex(this.study, this.bundle) {
    for (final q in study.questions) {
      final key = _key(q.prompt, q.options[q.correctIndex], q.explanation);
      final previous = _local[key];
      if (!_local.containsKey(key)) {
        _local[key] = LearningSource(q.lessonId, q.slideIndex);
      } else if (previous?.lessonId != q.lessonId || previous?.slideIndex != q.slideIndex) {
        _local[key] = null; // ambiguous identity: do not attribute it
      }
    }
  }
  final StudyContent study;
  final LessonBundle bundle;
  final _local = <String,LearningSource?>{};
  static String _key(String prompt, String answer, String explanation) => '$prompt\u0000$answer\u0000$explanation';
  LearningSource? resolve(PracticeQuestion q) {
    if (q.correctIndex < 0 || q.correctIndex >= q.options.length) return null;
    final local = _local[_key(q.prompt, q.options[q.correctIndex], q.explanation)];
    if (local != null) return local;
    // Phase 3 AI validation stores exact excerpts and a canonical 1-based slide ref.
    final marker = RegExp(r'\n\nSource excerpt: ([\s\S]+)\nGrammar ([A-Za-z0-9_.-]+):(\d+) · [^\n]+\nAI-generated; not native-speaker verified\.$').firstMatch(q.explanation);
    if (marker == null) return null;
    final id = marker.group(2)!;
    final index = int.parse(marker.group(3)!) - 1;
    final lesson = bundle.lesson(id);
    final evidence = marker.group(1)!;
    if (lesson == null || index < 0 || index >= lesson.slides.length || !lesson.slides[index].body.contains(evidence) ||
        !evidence.toLowerCase().contains(q.options[q.correctIndex].toLowerCase())) return null;
    return LearningSource(id,index);
  }
}

class LearningTopic {
  const LearningTopic(this.chapter, this.node);
  final PathChapter chapter;
  final PathNode node;
}

class TopicReview {
  const TopicReview(this.topic, this.attempted, this.missed, this.localCount, this.example, this.exampleSource);
  final LearningTopic topic;
  final int attempted, missed, localCount;
  final PracticeQuestion example;
  final LearningSource exampleSource;
}

class LearningSummary {
  const LearningSummary({required this.totalTopics, required this.learnedTopics, required this.completedSessions,
    required this.answered, required this.correct, required this.todayAnswers, this.todayCorrect = 0, required this.due,
    required this.savedNotes, required this.tutorTurns, required this.activeDays, required this.week,
    required this.reviews, required this.resumeTopic, required this.resumePage, required this.incompleteSession,
    required this.unattributed, required this.warnings, this.todayChallenge});
  final int totalTopics, learnedTopics, completedSessions, answered, correct, todayAnswers, due, savedNotes, tutorTurns, unattributed;
  final int todayCorrect;
  final Set<String> activeDays;
  final List<String> week;
  final List<TopicReview> reviews;
  final LearningTopic? resumeTopic;
  final int? resumePage;
  final PracticeSession? incompleteSession, todayChallenge;
  final List<String> warnings;
  double get completion => totalTopics == 0 ? 0 : learnedTopics / totalTopics;
  double? get accuracy => answered == 0 ? null : correct / answered;

  static LearningSummary build({required List<PathChapter> chapters, required Set<String> learned,
    required LessonBundle bundle, required StudyContent study, required ReadingSnapshot reading,
    required List<PracticeSession> sessions, required List<TutorTurn> turns,
    required int due, required int savedNotes, required DateTime now, List<String> warnings = const [], LearnerPath? path}) {
    final topics = [for (final c in chapters) for (final n in flattenNodes(c.topics)) LearningTopic(c,n)];
    // Curriculum lessons when a learner path is given; grammar sections otherwise.
    bool exists(String id) => path?.lesson(id) != null || bundle.has(id);
    int pages(String id) => path?.lesson(id)?.pageCount ?? bundle.lesson(id)?.slides.length ?? 0;
    final leaves = topics.where((t) => t.node.isLeaf && exists(t.node.id)).toList();
    final byId = {for(final t in topics) t.node.id:t};
    // Practice questions are attributed to grammar sections: map them to the lesson teaching them.
    String topicFor(LearningSource source) => path?.lessonForSource(source.lessonId, source.slideIndex) ?? source.lessonId;
    int questionCount(String id) {
      final sections = path?.lesson(id)?.sources;
      if (sections == null) return study.questionsFor(id).length;
      return study.questions.where((q) => sections.any((s) => q.lessonId == s || q.lessonId.startsWith('$s.'))).length;
    }
    int? validPage(LearningTopic t) {
      final page = reading.positions[t.node.id];
      return page != null && page > 0 && page <= pages(t.node.id) ? page : null;
    }
    LearningTopic? next;
    final recent = byId[reading.latestId];
    if (recent != null && !learned.contains(recent.node.id) && validPage(recent) != null) next = recent;
    for (final t in leaves) {
      if (next != null) break;
      if (!learned.contains(t.node.id) && validPage(t) != null) next = t;
    }
    for (final t in leaves) {
      if (next != null) break;
      if (!learned.contains(t.node.id)) next = t;
    }
    final valid = sessions.where((s) => s.id.startsWith('p3_') && s.questions.isNotEmpty && s.currentIndex >= 0 && s.currentIndex < s.questions.length).toList()
      ..sort((a,b) { final c = b.createdAt.compareTo(a.createdAt); return c != 0 ? c : b.id.compareTo(a.id); });
    PracticeSession? incomplete;
    for (final s in valid) { if (!s.isCompleted) { incomplete = s; break; } }
    final index = LearningSourceIndex(study,bundle);
    final latest = <String,({PracticeQuestion q, LearningSource source, DateTime when})>{};
    final active = {...reading.days};
    for (final t in turns) { active.add(learningDay(t.createdAt)); }
    var answered=0, correct=0, today=0, todayCorrect=0, unattributed=0;
    final todayKey = learningDay(now);
    for (final s in valid) {
      for (final q in s.questions) {
        if (!q.isAnswered || q.userAnswer == null || q.correctIndex < 0 || q.correctIndex >= q.options.length || q.userAnswer! < 0 || q.userAnswer! >= q.options.length) continue;
        answered++;
        if (q.userAnswer == q.correctIndex) correct++;
        final date = q.answeredAt;
        if (date != null) { final day = learningDay(date); active.add(day); if (day == todayKey) { today++; if (q.userAnswer == q.correctIndex) todayCorrect++; } }
        final source = index.resolve(q);
        if (source == null || !byId.containsKey(topicFor(source))) { unattributed++; continue; }
        final key = '${topicFor(source)}\u0000${q.prompt}\u0000${q.options[q.correctIndex]}';
        final prior = latest[key];
        final when = date ?? s.createdAt;
        if (prior == null || when.isAfter(prior.when)) latest[key] = (q:q,source:source,when:when);
      }
    }
    final counts = <String, List<int>>{};
    final examples = <String, ({PracticeQuestion q, LearningSource source, DateTime when})>{};
    for (final item in latest.values) {
      final topic = topicFor(item.source);
      final count = counts.putIfAbsent(topic, () => [0,0]);
      count[0]++;
      if (item.q.userAnswer != item.q.correctIndex) {
        count[1]++;
        final prior = examples[topic];
        if (prior == null || item.when.isAfter(prior.when)) examples[topic] = item;
      }
    }
    final reviews = [for(final e in counts.entries) if(e.value[1]>0)
      TopicReview(byId[e.key]!,e.value[0],e.value[1],questionCount(e.key), examples[e.key]!.q, examples[e.key]!.source)]
      ..sort((a,b) { final c=b.missed.compareTo(a.missed); return c!=0?c:(b.missed/b.attempted).compareTo(a.missed/a.attempted); });
    final local = now.toLocal();
    final week = [for(var i=6;i>=0;i--) learningDay(DateTime(local.year,local.month,local.day-i))];
    return LearningSummary(totalTopics:leaves.length, learnedTopics:leaves.where((t)=>learned.contains(t.node.id)).length,
      completedSessions:valid.where((s)=>s.isCompleted).length, answered:answered, correct:correct,todayAnswers:today,todayCorrect:todayCorrect,due:due,
      savedNotes:savedNotes,tutorTurns:turns.length,activeDays:active,week:week,reviews:reviews,resumeTopic:next,
      resumePage:next==null?null:validPage(next),incompleteSession:incomplete,todayChallenge:dailyChallengeFor(valid,now),unattributed:unattributed,warnings:warnings);
  }
}
