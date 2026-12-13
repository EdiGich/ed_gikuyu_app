import 'dart:convert';
import 'dart:io';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import '../lessons/reading_position.dart';

class GameProgress {
  const GameProgress(this.events);
  final Map<String, ({String day, int xp, bool perfect})> events;
  int get xp => events.values.fold(0, (sum, e) => sum + e.xp);
  int get todayXp => events.values.where((e) => e.day == learningDay(DateTime.now())).fold(0, (sum,e) => sum+e.xp);
  int get perfect => events.values.where((e) => e.perfect).length;
  Set<String> get days => events.values.map((e) => e.day).toSet();
  int get streak {
    final n = DateTime.now();
    var day = DateTime(n.year,n.month,n.day);
    if (!days.contains(learningDay(day))) day = DateTime(day.year,day.month,day.day-1);
    var count = 0;
    while (days.contains(learningDay(day))) { count++; day = DateTime(day.year,day.month,day.day-1); }
    return count;
  }
}

class GameProgressStore {
  GameProgressStore({Future<File> Function()? file}) : _file = file ?? _defaultFile;
  final Future<File> Function() _file;
  Future<void> _pending = Future.value();
  static Future<File> _defaultFile() async => File(p.join((await getApplicationDocumentsDirectory()).path, 'games_v1.json'));
  Future<GameProgress> _read(File file) async {
    if (!await file.exists()) return const GameProgress({});
    final data = jsonDecode(await file.readAsString()) as Map<String,dynamic>;
    return GameProgress(data.map((id, v) => MapEntry(id,(day: v['day'] as String, xp: v['xp'] as int, perfect: v['perfect'] as bool))));
  }
  Future<GameProgress> snapshot() async { await _pending; return _read(await _file()); }
  Future<void> record(String id, int correct, int total) {
    if (total < 1 || correct < 0 || correct > total) throw ArgumentError('Invalid game result');
    final task = _pending.then((_) async {
      final f = await _file(); final previous = await _read(f);
      if (previous.events.containsKey(id)) return;
      final events = {...previous.events, id: (day: learningDay(DateTime.now()), xp: correct * 10 + 30 + (correct == total ? 50 : 0), perfect: correct == total)};
      await f.parent.create(recursive: true);
      final tmp = File('${f.path}.tmp');
      await tmp.writeAsString(jsonEncode(events.map((key,e) => MapEntry(key, {'day': e.day, 'xp': e.xp, 'perfect': e.perfect}))), flush: true);
      await tmp.rename(f.path);
    });
    _pending = task.catchError((Object _) {});
    return task;
  }
}
final gameProgressStoreProvider = Provider((_) => GameProgressStore());
final gameProgressProvider = FutureProvider<GameProgress>((ref) => ref.watch(gameProgressStoreProvider).snapshot());
