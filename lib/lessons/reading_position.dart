import 'dart:convert';
import 'dart:io';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

class ReadingSnapshot {
  const ReadingSnapshot(this.positions, {this.latestId, this.days = const {}});
  final Map<String, int> positions;
  final String? latestId;
  final Set<String> days;
}

String learningDay(DateTime time) {
  final d = time.toLocal();
  return '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
}

/// Preserves the old flat id -> page format. Reserved keys add dated activity.
class ReadingPositions {
  ReadingPositions({Future<File> Function()? file, DateTime Function()? clock})
      : _resolve = file ?? _defaultFile, _clock = clock ?? DateTime.now;
  final Future<File> Function() _resolve;
  final DateTime Function() _clock;
  Future<void> _pending = Future.value();
  static Future<File> _defaultFile() async => File(p.join((await getApplicationDocumentsDirectory()).path, 'grammar_reading_v1.json'));
  Future<Map<String, dynamic>> _read(File f) async {
    if (!await f.exists()) return {};
    return jsonDecode(await f.readAsString()) as Map<String, dynamic>;
  }
  Future<ReadingSnapshot> snapshot() async {
    await _pending;
    final values = await _read(await _resolve());
    final positions = <String,int>{};
    for (final e in values.entries) {
      if (!e.key.startsWith('_') && e.value is int && (e.value as int) > 0) positions[e.key] = e.value as int;
    }
    final latest = values['_latest'];
    final days = values['_days'];
    return ReadingSnapshot(positions, latestId: latest is String && positions.containsKey(latest) ? latest : null,
      days: days is List ? days.whereType<String>().where((d) => RegExp(r'^\d{4}-\d{2}-\d{2}$').hasMatch(d)).toSet() : {});
  }
  Future<int?> get(String id) async {
    try { return (await snapshot()).positions[id]; } catch (_) { return null; }
  }
  Future<void> save(String id, int page) {
    if (id.startsWith('_') || page < 1) throw ArgumentError('Invalid reading position');
    final task = _pending.then((_) async {
      final f = await _resolve();
      final values = await _read(f);
      values[id] = page;
      values['_latest'] = id;
      final old = values['_days'];
      final days = <String>{if (old is List) ...old.whereType<String>(), learningDay(_clock())}.toList()..sort();
      values['_days'] = days.reversed.take(90).toList().reversed.toList();
      await f.parent.create(recursive: true);
      final temp = File('${f.path}.tmp');
      await temp.writeAsString(jsonEncode(values), flush: true);
      await temp.rename(f.path);
    });
    _pending = task.catchError((Object _) {});
    return task;
  }
}
final readingPositionsProvider = Provider((_) => ReadingPositions());
final readingSnapshotProvider = FutureProvider<ReadingSnapshot>((ref) => ref.watch(readingPositionsProvider).snapshot());
