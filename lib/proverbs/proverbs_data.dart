import 'dart:convert';
import 'dart:io';
import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

class Proverb {
  const Proverb({required this.id, required this.kikuyu, required this.meaning});
  final int id;
  final String kikuyu, meaning;

  factory Proverb.fromJson(Map<String, dynamic> j) =>
      Proverb(id: j['id'] as int, kikuyu: j['kikuyu'] as String, meaning: j['meaning'] as String);

  /// What the copy button puts on the clipboard, ready to paste into a web search.
  String get copyText => '$kikuyu\n$meaning';
}

final proverbsProvider = FutureProvider<List<Proverb>>((ref) async {
  final raw = await rootBundle.loadString('assets/proverbs/proverbs.json');
  return (jsonDecode(raw) as List)
      .map((e) => Proverb.fromJson(e as Map<String, dynamic>))
      .toList();
});

/// Favourite proverb ids, saved in a small JSON file so no database change is needed.
class ProverbFavorites extends StateNotifier<Set<int>> {
  ProverbFavorites() : super(const <int>{}) {
    _load();
  }

  Future<File> _file() async =>
      File(p.join((await getApplicationDocumentsDirectory()).path, 'proverb_favorites.json'));

  Future<void> _load() async {
    try {
      final f = await _file();
      if (!await f.exists()) return;
      final ids = (jsonDecode(await f.readAsString()) as List).map((e) => e as int);
      state = {...state, ...ids};
    } catch (_) {/* first run or unreadable file: start empty */}
  }

  Future<void> _save() async {
    try {
      await (await _file()).writeAsString(jsonEncode(state.toList()..sort()));
    } catch (_) {/* best effort */}
  }

  void toggle(int id) {
    state = state.contains(id) ? ({...state}..remove(id)) : {...state, id};
    _save();
  }

  /// Used by swipe-right: never un-favourites.
  void add(int id) {
    if (state.contains(id)) return;
    state = {...state, id};
    _save();
  }
}

final proverbFavoritesProvider =
    StateNotifierProvider<ProverbFavorites, Set<int>>((ref) => ProverbFavorites());
