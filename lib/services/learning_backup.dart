import 'dart:convert';
import 'dart:io';
import 'package:drift/native.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import '../data/app_database.dart';
import '../domain/tutor_content.dart';
import '../games/game_progress.dart';
import '../knowledge/personal_library.dart';

/// Explicit allowlist. Never traverses secure storage, arbitrary files or models.
class LearningBackup {
  LearningBackup(this.documents, this.support);
  final Directory documents, support;
  static const maxBytes = 20 * 1024 * 1024;
  static const stores = <String, bool>{
    'grammar_progress.json': false,
    'grammar_reading_v1.json': false,
    'proverb_favorites.json': false,
    'games_v1.json': false,
    'personal_library_v1.json': false,
    'tutor_history_v1.json': true,
  };
  static Future<LearningBackup> open() async => LearningBackup(
    await getApplicationDocumentsDirectory(), await getApplicationSupportDirectory());
  File _store(String name) => File(p.join(stores[name]! ? support.path : documents.path, name));
  File get pending => File(p.join(support.path, 'pending_learning_restore_v1.json'));
  File get recovery => File(p.join(documents.path, 'learning_before_restore_v1.json'));

  static Map<String,dynamic> _map(Object? data) => Map<String,dynamic>.from(data as Map);
  static bool _day(Object? value) => value is String && RegExp(r'^\d{4}-\d{2}-\d{2}$').hasMatch(value) && DateTime.tryParse(value)!=null;
  static Map<String,dynamic> decode(String text) {
    if(utf8.encode(text).length > maxBytes) throw const FormatException('Backup exceeds 20 MB');
    final root = _map(jsonDecode(text));
    if(root['format']!='gikuyu-learning-backup' || root['version']!=1) throw const FormatException('Unsupported full backup');
    DateTime.parse(root['createdAt'] as String);
    final db = _map(root['database']);
    if(db['version']!=3) throw const FormatException('Unsupported database snapshot');
    final files = _map(root['stores']);
    if(files.length!=stores.length || !stores.keys.every(files.containsKey)) throw const FormatException('Missing or unknown local stores');
    for(final name in stores.keys) {
      final value=files[name];
      if(value==null) continue; // absent store on original device
      switch(name) {
        case 'grammar_progress.json':
          if(value is! List || value.any((e)=>e is! String || e.isEmpty)) throw const FormatException('Invalid topic progress');
          break;
        case 'proverb_favorites.json':
          if(value is! List || value.any((e)=>e is! int || e<1)) throw const FormatException('Invalid favourites');
          break;
        case 'grammar_reading_v1.json':
          for(final e in _map(value).entries) {
            if(e.key=='_latest') { if(e.value is! String) throw const FormatException('Invalid reading cursor'); }
            else if(e.key=='_days') { if(e.value is! List || !(e.value as List).every(_day)) throw const FormatException('Invalid activity days'); }
            else if(e.key.startsWith('_') || e.value is! int || (e.value as int)<1) { throw const FormatException('Invalid reading position'); }
          }
          break;
        case 'games_v1.json':
          for(final e in _map(value).values) {
            final event=_map(e);
            if(!_day(event['day']) || event['xp'] is! int || (event['xp'] as int)<0 || event['perfect'] is! bool) throw const FormatException('Invalid game record');
            if (event['attempt'] != null) {
              final attempt = GameAttempt.fromJson(_map(event['attempt']));
              if (event['perfect'] != (attempt.correct == attempt.total) || (attempt.review && event['xp'] != 0)) throw const FormatException('Inconsistent game result');
            }
          }
          break;
        case 'personal_library_v1.json':
          final library=PersonalLibrary.fromJson(_map(value));
          if(library.words.values.any((r)=>r.repetitions<0)) throw const FormatException('Invalid review schedule');
          break;
        case 'tutor_history_v1.json':
          final history=_map(value);
          if(history['version']!=1 || history['turns'] is! List || (history['turns'] as List).length>100) throw const FormatException('Invalid tutor history');
          for(final e in history['turns'] as List) {
            final turn=TutorTurn.fromJson(_map(e));
            if(turn.question.isEmpty || !turn.response.hasContent) throw const FormatException('Invalid tutor turn');
          }
          break;
      }
    }
    return root;
  }

  Future<String> capture(AppDatabase db) async {
    final files=<String,dynamic>{};
    for(final name in stores.keys) {
      final file=_store(name);
      files[name]=await file.exists()?jsonDecode(await file.readAsString()):null;
    }
    final text=const JsonEncoder.withIndent('  ').convert({
      'format':'gikuyu-learning-backup','version':1,'createdAt':DateTime.now().toUtc().toIso8601String(),
      'database':jsonDecode(await db.exportJson()),'stores':files,
    });
    decode(text);
    return text;
  }
  static Future<void> _write(File file,String text) async {
    await file.parent.create(recursive:true);
    final temp=File('${file.path}.tmp');
    await temp.writeAsString(text,flush:true);
    await temp.rename(file.path);
  }

  /// Validate all DB rows on an isolated database before making a restore pending.
  Future<void> stage(String text) async {
    final root=decode(text);
    final scratch=AppDatabase.forTesting(NativeDatabase.memory());
    try { await scratch.importJson(jsonEncode(root['database']),replace:true); }
    finally { await scratch.close(); }
    if(await pending.exists()) throw StateError('A restore is already pending');
    final marker=File('${pending.path}.started');
    if(await marker.exists()) await marker.delete();
    // Canonicalize the staged object; no arbitrary file paths are read from it.
    await _write(pending,jsonEncode(root));
  }

  /// Call before providers/screens are constructed. Idempotent replay if interrupted.
  /// Retain the pre-restore snapshot and pending journal until the entire restore finishes.
  Future<void> applyPending(AppDatabase db) async {
    if(!await pending.exists()) return;
    final root=decode(await pending.readAsString());
    final marker=File('${pending.path}.started');
    if(!await marker.exists()) {
      await _write(recovery,await capture(db));
      await _write(marker,'1');
    }
    await db.importJson(jsonEncode(root['database']),replace:true);
    final files=_map(root['stores']);
    for(final name in stores.keys) {
      final target=_store(name);
      if(files[name]==null) { if(await target.exists()) await target.delete(); }
      else { await _write(target,jsonEncode(files[name])); }
    }
    await pending.delete();
    // Marker cleanup failure must not invalidate a completed restore.
    try { if(await marker.exists()) await marker.delete(); } catch (_) { }
  }
}
