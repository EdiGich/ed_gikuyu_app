import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import '../lessons/reading_position.dart';
import 'game_content.dart';

class GameAttempt {
  const GameAttempt(this.mode, this.correct, this.total, this.combo, {this.outcomes = const {}, this.review = false});
  final GameMode mode;
  final int correct, total, combo;
  final Map<String, bool> outcomes;
  final bool review;
  Map<String, dynamic> toJson() => {'mode': mode.name, 'correct': correct, 'total': total, 'combo': combo, if (outcomes.isNotEmpty) 'outcomes': outcomes, if (review) 'review': true};
  factory GameAttempt.fromJson(Map<String, dynamic> j) {
    final attempt = GameAttempt(GameMode.values.byName(j['mode'] as String), j['correct'] as int, j['total'] as int, j['combo'] as int, outcomes: j['outcomes'] == null ? const {} : Map<String, bool>.from(j['outcomes'] as Map), review: j['review'] as bool? ?? false);
    if (attempt.total < 1 || attempt.correct < 0 || attempt.correct > attempt.total || attempt.combo < 0 || attempt.combo > attempt.correct ||
      (attempt.outcomes.isNotEmpty && (attempt.outcomes.length != attempt.total ||
        attempt.outcomes.values.where((correct) => correct).length != attempt.correct ||
        attempt.outcomes.keys.any((key) => key.isEmpty || key.length > 8192)))) {
      throw const FormatException('Invalid game attempt');
    }
    return attempt;
  }
}

class GameProgress {
  const GameProgress(this.events, {this.attempts = const {}});
  final Map<String, ({String day, int xp, bool perfect})> events;
  final Map<String, GameAttempt> attempts;
  int get xp => events.values.fold(0, (sum, e) => sum + e.xp);
  int xpOn(String day) => events.values.where((e) => e.day == day).fold(0, (sum, e) => sum + e.xp);
  int get todayXp => events.values.where((e) => e.day == learningDay(DateTime.now())).fold(0, (sum,e) => sum+e.xp);
  int get level => (xp / 500).floor() + 1;
  int get perfect => events.values.where((e) => e.perfect).length;
  Set<String> get days => events.values.map((e) => e.day).toSet();
  int get streak => learningStreak();
  int learningStreak({Set<String> additionalDays = const {}, DateTime? now}) {
    final allDays = {...days, ...additionalDays};
    final n = now ?? DateTime.now();
    var day = DateTime(n.year,n.month,n.day);
    if (!allDays.contains(learningDay(day))) day = DateTime(day.year,day.month,day.day-1);
    var count = 0;
    while (allDays.contains(learningDay(day))) { count++; day = DateTime(day.year,day.month,day.day-1); }
    return count;
  }
  ({int correct, int total, int bestCombo, int sessions}) stats(GameMode mode) {
    var correct = 0, total = 0, bestCombo = 0, sessions = 0;
    for (final attempt in attempts.values.where((a) => a.mode == mode)) {
      correct += attempt.correct;
      total += attempt.total;
      if (attempt.combo > bestCombo) bestCombo = attempt.combo;
      sessions++;
    }
    return (correct: correct, total: total, bestCombo: bestCombo, sessions: sessions);
  }
  /// Latest recorded result per distinct challenge, in saved session order.
  /// Old attempts without round data are intentionally excluded.
  Map<String, bool> latestOutcomes(GameMode mode) {
    final result = <String, bool>{};
    for (final attempt in attempts.values.where((a) => a.mode == mode)) {
      result.addAll(attempt.outcomes);
    }
    return result;
  }
  /// A session-length suggestion, not a linguistic mastery estimate.
  int recommendedRounds(GameMode mode) {
    final s = stats(mode);
    if (s.sessions == 0) return 5;
    final accuracy = s.correct / s.total;
    if (accuracy > 0.9) return 3;
    if (accuracy > 0.7) return 5;
    return 10;
  }
}

class GameProgressStore {
  GameProgressStore({Future<File> Function()? file, DateTime Function()? now}) : _file = file ?? _defaultFile, _now = now ?? DateTime.now;
  final Future<File> Function() _file;
  final DateTime Function() _now;
  Future<void> _pending = Future.value();
  static Future<File> _defaultFile() async => File(p.join((await getApplicationDocumentsDirectory()).path, 'games_v1.json'));
  Future<GameProgress> _read(File file) async {
    if (!await file.exists()) return const GameProgress({});
    final data = jsonDecode(await file.readAsString()) as Map<String,dynamic>;
    return GameProgress(
      data.map((id, v) => MapEntry(id, (day: v['day'] as String, xp: v['xp'] as int, perfect: v['perfect'] as bool))),
      attempts: {
        for (final entry in data.entries)
          if ((entry.value as Map<String, dynamic>)['attempt'] != null)
            entry.key: GameAttempt.fromJson((entry.value as Map<String, dynamic>)['attempt'] as Map<String, dynamic>),
      },
    );
  }
  Future<GameProgress> snapshot() async { await _pending; return _read(await _file()); }
  Future<int> record(String id, int correct, int total, {GameMode? mode, int combo = 0, Map<String, bool> outcomes = const {}, bool review = false}) {
    if (total < 1 || correct < 0 || correct > total || combo < 0 || combo > correct) throw ArgumentError('Invalid game result');
    final roundResults = Map<String, bool>.of(outcomes);
    if (((review || roundResults.isNotEmpty) && mode == null) ||
        (roundResults.isNotEmpty && (roundResults.length != total || roundResults.values.where((v) => v).length != correct || roundResults.keys.any((k) => k.isEmpty || k.length > 8192)))) {
      throw ArgumentError('Invalid round outcomes');
    }
    final task = _pending.then((_) async {
      final f = await _file(); final previous = await _read(f);
      final existing = previous.events[id];
      if (existing != null) return existing.xp;
      final day = learningDay(_now());
      final award = review ? 0 : min(baseXp(correct, total), max(0, dailyXpLimit - previous.xpOn(day)));
      final events = {...previous.events, id: (day: day, xp: award, perfect: correct == total)};
      final attempts = {...previous.attempts, if (mode != null) id: GameAttempt(mode, correct, total, combo, outcomes: roundResults, review: review)};
      await f.parent.create(recursive: true);
      final tmp = File('${f.path}.tmp');
      await tmp.writeAsString(jsonEncode(events.map((key,e) => MapEntry(key, {
        'day': e.day, 'xp': e.xp, 'perfect': e.perfect,
        if (attempts.containsKey(key)) 'attempt': attempts[key]!.toJson(),
      }))), flush: true);
      await tmp.rename(f.path);
      return award;
    });
    _pending = task.then<void>((_) {}, onError: (Object _) {});
    return task;
  }
  /// 10 XP per correct round; the daily cap limits the total.
  static int baseXp(int correct, int total) => correct * 10;
  static const dailyXpLimit = 50;
}
final gameProgressStoreProvider = Provider((_) => GameProgressStore());
final gameProgressProvider = FutureProvider<GameProgress>((ref) => ref.watch(gameProgressStoreProvider).snapshot());