import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import '../learning/learner_path.dart';

/// One entry of the grammar's table of contents (topic, subtopic, sub-subtopic...).
class PathNode {
  const PathNode({required this.id, required this.title, required this.children});
  final String id, title;
  final List<PathNode> children;

  bool get isLeaf => children.isEmpty;

  /// The learnable items below (or equal to) this node.
  List<PathNode> get leaves => isLeaf ? [this] : children.expand((c) => c.leaves).toList();

  factory PathNode.fromJson(Map<String, dynamic> j) => PathNode(
        id: j['id'] as String,
        title: j['title'] as String,
        children: (j['children'] as List).map((e) => PathNode.fromJson(e as Map<String, dynamic>)).toList(),
      );
}

/// A node on the Learning Path.
class PathChapter {
  const PathChapter({
    required this.id, required this.number, required this.title, required this.friendlyTitle,
    required this.blurb, required this.level, required this.icon, required this.topics,
  });
  final String id, title, friendlyTitle, blurb, level, icon;
  final int number;
  final List<PathNode> topics;

  List<PathNode> get leaves => topics.expand((t) => t.leaves).toList();

  factory PathChapter.fromUnit(LearnerUnit unit) => PathChapter(
        id: unit.id, number: unit.number, title: unit.titleKikuyu, friendlyTitle: unit.title,
        blurb: unit.blurb, level: unit.level, icon: unit.icon,
        topics: [for (final l in unit.lessons) PathNode(id: l.id, title: l.title, children: const [])],
      );

  factory PathChapter.fromJson(Map<String, dynamic> j) => PathChapter(
        id: j['id'] as String,
        number: j['number'] as int,
        title: j['title'] as String,
        friendlyTitle: j['friendlyTitle'] as String,
        blurb: j['blurb'] as String,
        level: j['level'] as String,
        icon: j['icon'] as String,
        topics: (j['topics'] as List).map((e) => PathNode.fromJson(e as Map<String, dynamic>)).toList(),
      );
}

IconData chapterIcon(String name) => switch (name) {
      'record_voice_over' => Icons.record_voice_over_rounded,
      'category' => Icons.widgets_rounded,
      'directions_run' => Icons.directions_run_rounded,
      'place' => Icons.pin_drop_rounded,
      'swap_horiz' => Icons.compare_arrows_rounded,
      'help_outline' => Icons.question_answer_rounded,
      'account_tree' => Icons.account_tree_rounded,
      'palette' => Icons.palette_rounded,
      'menu_book' => Icons.auto_stories_rounded,
      'waving_hand' => Icons.waving_hand_rounded,
      'groups' => Icons.groups_rounded,
      'tag' => Icons.tag_rounded,
      'pets' => Icons.pets_rounded,
      'restaurant' => Icons.restaurant_rounded,
      'schedule' => Icons.schedule_rounded,
      'block' => Icons.block_rounded,
      _ => Icons.circle_outlined,
    };

/// The learning path: one chapter per learner unit, one leaf node per lesson.
/// Built from the learner curriculum, not from the grammar's chapters.
final grammarPathProvider = FutureProvider<List<PathChapter>>((ref) async {
  final path = await ref.watch(learnerPathProvider.future);
  return [for (final unit in path.units) PathChapter.fromUnit(unit)];
});

/// Ids of the items the learner has ticked as learned. Saved in a small JSON file.
class GrammarProgress extends StateNotifier<Set<String>> {
  GrammarProgress({Future<File> Function()? file}) : _resolve = file ?? _defaultFile, super(const <String>{}) {
    ready = _load();
  }
  late final Future<void> ready;
  final Future<File> Function() _resolve;
  bool _readFailed = false;
  String? persistenceWarning;
  Future<void> flush() => _pending;
  bool _loaded = false;
  final _early = <String,bool>{};
  Future<void> _pending = Future.value();
  Set<String> get completedIds => state;

  static Future<File> _defaultFile() async =>
      File(p.join((await getApplicationDocumentsDirectory()).path, 'grammar_progress.json'));

  Future<void> _load() async {
    try {
      final f = await _resolve();
      if (await f.exists()) {
        final ids = (jsonDecode(await f.readAsString()) as List).cast<String>().toSet();
        for (final e in _early.entries) { if (e.value) { ids.add(e.key); } else { ids.remove(e.key); } }
        if (mounted) state = ids;
      }
    } catch (_) {
      _readFailed = true;
      persistenceWarning = 'Existing grammar progress could not be read. The original file will not be overwritten.';
    }
    finally { _loaded = true; _early.clear(); }
  }

  void _save() {
    final task = _pending.then((_) async {
      await ready;
      if (!mounted || _readFailed) return;
      final values = state.toList()..sort();
      final f = await _resolve();
      await f.parent.create(recursive: true);
      final temp = File('${f.path}.tmp');
      await temp.writeAsString(jsonEncode(values), flush: true);
      await temp.rename(f.path);
    });
    _pending = task.catchError((Object _) { persistenceWarning = 'Grammar completion changes could not be saved to disk.'; });
  }

  void toggle(String id) => setMany([id], !state.contains(id));

  void setMany(Iterable<String> ids, bool done) {
    final changed = ids.toSet();
    if (!_loaded) { for (final id in changed) { _early[id] = done; } }
    state = done ? {...state, ...changed} : state.where((e) => !changed.contains(e)).toSet();
    _save();
  }

}

final grammarProgressProvider =
    StateNotifierProvider<GrammarProgress, Set<String>>((ref) => GrammarProgress());

extension ChapterProgress on PathChapter {
  int doneCount(Set<String> done) => leaves.where((l) => done.contains(l.id)).length;
  double progress(Set<String> done) => leaves.isEmpty ? 0 : doneCount(done) / leaves.length;
  bool isComplete(Set<String> done) => leaves.isNotEmpty && doneCount(done) == leaves.length;
}
