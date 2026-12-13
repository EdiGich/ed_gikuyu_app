import '../models/practice.dart';

/// Only exact canonical question identities are eligible for adaptive practice.
String practiceIdentity(PracticeQuestion q) => '${q.prompt}\u0000${q.options[q.correctIndex]}\u0000${q.explanation}';

String challengeDay(DateTime value) {
  final day = value.toLocal();
  return '${day.year}-${day.month.toString().padLeft(2,'0')}-${day.day.toString().padLeft(2,'0')}';
}

PracticeSession? dailyChallengeFor(Iterable<PracticeSession> sessions, DateTime now) {
  final matches = sessions.where((s) => s.source == PracticeSource.challenge &&
      challengeDay(s.createdAt) == challengeDay(now) && s.questions.isNotEmpty &&
      s.currentIndex >= 0 && s.currentIndex < s.questions.length).toList()
    ..sort((a,b) => b.createdAt.compareTo(a.createdAt));
  return matches.isEmpty ? null : matches.first;
}

/// Latest answered attempt wins (including answers made in spaced revision).
/// Return most recently missed canonical IDs, never an old wrong attempt after
/// a newer correct answer. Ignore malformed and legacy unsupported records.
List<String> latestMistakes(Iterable<PracticeSession> sessions, Set<String> allowed) {
  final latest = <String, ({DateTime when, String id, bool correct})>{};
  for (final s in sessions.where((s) => s.id.startsWith('p3_'))) {
    for (final q in s.questions) {
      if (!q.isAnswered || q.userAnswer == null || q.correctIndex < 0 ||
          q.correctIndex >= q.options.length || q.userAnswer! < 0 || q.userAnswer! >= q.options.length) continue;
      final key = practiceIdentity(q);
      if (!allowed.contains(key)) continue;
      final when = q.answeredAt ?? s.createdAt;
      final old = latest[key];
      if (old == null || when.isAfter(old.when) || (when == old.when && q.id.compareTo(old.id) > 0)) {
        latest[key] = (when: when, id: q.id, correct: q.userAnswer == q.correctIndex);
      }
    }
  }
  final misses = latest.entries.where((e) => !e.value.correct).toList()
    ..sort((a,b) { final order = b.value.when.compareTo(a.value.when); return order == 0 ? a.key.compareTo(b.key) : order; });
  return misses.map((e) => e.key).toList();
}
