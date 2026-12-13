import 'dart:convert';
import 'dart:io';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import '../domain/tutor_content.dart';

/// Private local history. No API key, sync, or schema migration.
class TutorHistory {
  TutorHistory({Future<File> Function()? file}) : _resolve = file ?? _defaultFile;
  final Future<File> Function() _resolve;
  static const maxTurns = 100;
  Future<void> _pending = Future.value();
  static Future<File> _defaultFile() async => File(p.join(
    (await getApplicationSupportDirectory()).path, 'tutor_history_v1.json'));

  Future<List<TutorTurn>> load() async {
    await _pending;
    final f = await _resolve();
    if (!await f.exists()) return [];
    final decoded = jsonDecode(await f.readAsString());
    if (decoded is! Map || decoded['version'] != 1 || decoded['turns'] is! List) {
      throw const FormatException('Invalid tutor history');
    }
    final turns = (decoded['turns'] as List).map((e) => TutorTurn.fromJson(e as Map<String,dynamic>)).toList();
    if (turns.any((t) => t.question.isEmpty || !t.response.hasContent)) {
      throw const FormatException('Invalid tutor turn');
    }
    return turns.reversed.take(maxTurns).toList().reversed.toList();
  }

  Future<void> save(List<TutorTurn> turns) {
    final snapshot = turns.reversed.take(maxTurns).toList().reversed.map((t)=>t.toJson()).toList();
    final task = _pending.then((_) async {
      final file = await _resolve();
      await file.parent.create(recursive: true);
      final temp = File('${file.path}.tmp');
      await temp.writeAsString(jsonEncode({'version':1,'turns':snapshot}), flush:true);
      await temp.rename(file.path);
    });
    _pending = task.catchError((Object _) {});
    return task;
  }
  Future<void> clear() => save(const []);
}
