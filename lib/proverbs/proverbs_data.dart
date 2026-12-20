import 'dart:convert';
import 'dart:io';
import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

class WordByWordEntry {
  const WordByWordEntry({required this.word, required this.translation});
  final String word;
  final String translation;

  factory WordByWordEntry.fromJson(Map<String, dynamic> j) =>
      WordByWordEntry(word: j['word'] as String, translation: j['translation'] as String);
}

class Proverb {
  const Proverb({required this.id, required this.kikuyu, required this.meaning,
    this.whenToUse, this.example, this.sourceUrl, this.community, this.wordByWord = const []});
  final int id;
  final String kikuyu, meaning;
  final String? whenToUse, example, sourceUrl, community;
  final List<WordByWordEntry> wordByWord;

  factory Proverb.fromJson(Map<String, dynamic> j) {
    final approved = j['linguisticReview'] == 'approved' && j['rightsReview'] == 'approved';
    final wbyw = (j['word_by_word'] as List?)
        ?.cast<Map<String, dynamic>>()
        .map(WordByWordEntry.fromJson)
        .toList() ??
        <WordByWordEntry>[];
    return Proverb(id: j['id'] as int, kikuyu: j['kikuyu'] as String, meaning: j['meaning'] as String,
      whenToUse: approved ? j['whenToUse'] as String? : null,
      example: approved ? j['example'] as String? : null,
      sourceUrl: approved ? j['sourceUrl'] as String? : null,
      community: approved ? j['community'] as String? : null,
      wordByWord: wbyw);
  }

  String get copyText => [kikuyu, meaning,
    if (whenToUse != null) 'When to use: $whenToUse',
    if (example != null) 'Illustrative example: $example',
    if (community != null) 'Traditional knowledge: $community',
    if (sourceUrl != null) 'Research source: $sourceUrl',
  ].join('\n');
}

List<Proverb> decodeProverbs(String raw) => (jsonDecode(raw) as List)
    .cast<Map<String, dynamic>>()
    .where((e) => (e['id'] as int) <= 100 || (e['linguisticReview'] == 'approved' && e['rightsReview'] == 'approved'))
    .map(Proverb.fromJson)
    .toList();

final proverbsProvider = FutureProvider<List<Proverb>>((ref) async =>
    decodeProverbs(await rootBundle.loadString('assets/proverbs/proverbs.json')));

/// Favourite proverb ids, saved in a small JSON file so no database change is needed.
class ProverbFavorites extends StateNotifier<Set<int>> {
  ProverbFavorites({Future<File> Function()? file}) : _resolve=file??_defaultFile, super(const <int>{}) {
    ready = _load();
  }
  final Future<File> Function() _resolve;
  late final Future<void> ready;
  Future<void> _pending=Future.value();
  final _early=<int,bool>{};
  bool _loaded=false, _readFailed=false;
  String? persistenceWarning;
  static Future<File> _defaultFile() async =>
      File(p.join((await getApplicationDocumentsDirectory()).path, 'proverb_favorites.json'));

  Future<void> _load() async {
    try {
      final f=await _resolve();
      final ids=await f.exists()?(jsonDecode(await f.readAsString()) as List).cast<int>().toSet():<int>{};
      for(final change in _early.entries) { if(change.value) {ids.add(change.key);} else {ids.remove(change.key);} }
      if(mounted) state=ids;
    } catch (_) { _readFailed=true; persistenceWarning='Favourites could not be read; the original file is protected.'; }
    finally { _loaded=true; _early.clear(); }
  }
  Future<void> flush() async { await ready; await _pending; }
  void _save() {
    final task=_pending.then((_) async {
      await ready;
      if(!mounted || _readFailed) return;
      final f=await _resolve();
      await f.parent.create(recursive:true);
      final tmp=File('${f.path}.tmp');
      await tmp.writeAsString(jsonEncode(state.toList()..sort()),flush:true);
      await tmp.rename(f.path);
      persistenceWarning=null;
    });
    _pending=task.catchError((Object _) { persistenceWarning='Favourites could not be saved.'; if(mounted)state={...state}; });
  }

  void toggle(int id) {
    final next=!state.contains(id);
    if(!_loaded) _early[id]=next;
    state = next ? {...state,id} : ({...state}..remove(id));
    _save();
  }

  /// Used by swipe-right: never un-favourites.
  void add(int id) {
    if (state.contains(id)) return;
    if(!_loaded) _early[id]=true;
    state = {...state, id};
    _save();
  }
}

final proverbFavoritesProvider =
    StateNotifierProvider<ProverbFavorites, Set<int>>((ref) => ProverbFavorites());