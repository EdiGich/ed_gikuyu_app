import 'dart:convert';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../knowledge/knowledge_index.dart';

class PronunciationRecording {
  const PronunciationRecording(this.entryId, this.asset, this.speakerCredit, this.license);
  final String entryId, asset, speakerCredit, license;
}

/// Curator-supplied recordings only. This checks provenance metadata and exact
/// vocabulary identity; it does not independently certify speaker accuracy.
Map<String,PronunciationRecording> parseRecordings(String raw, Set<String> assets, Set<String> vocabularyIds) {
  final root=jsonDecode(raw);
  if(root is! Map || root['version']!=1 || root['recordings'] is! List) throw const FormatException('Invalid audio manifest');
  final result=<String,PronunciationRecording>{};
  for(final row in root['recordings'] as List) {
    if(row is! Map) throw const FormatException('Invalid recording');
    final id=row['entryId'], asset=row['asset'], speaker=row['speakerCredit'], license=row['license'];
    if(id is! String || !vocabularyIds.contains(id) || result.containsKey(id) || asset is! String || !RegExp(r'^assets/audio/[A-Za-z0-9_-]+\.(mp3|wav|m4a|ogg)$').hasMatch(asset) || !assets.contains(asset) || speaker is! String || speaker.trim().isEmpty || license is! String || license.trim().isEmpty || row['reviewed']!=true) throw const FormatException('Recording requires an exact vocabulary record, bundled audio and reviewed provenance');
    result[id]=PronunciationRecording(id,asset,speaker,license);
  }
  return result;
}

/// Hide the learner-facing entry until a non-empty validated pack is ready.
/// Loading, refresh and invalid packs must not expose unavailable audio.
bool showPronunciationEntry(AsyncValue<Map<String, PronunciationRecording>> state) =>
    state is AsyncData<Map<String, PronunciationRecording>> &&
    !state.isLoading && !state.hasError && state.value.isNotEmpty;

final pronunciationProvider=FutureProvider<Map<String,PronunciationRecording>>((ref) async {
  final knowledge=await ref.watch(knowledgeProvider.future);
  final manifest=await AssetManifest.loadFromAssetBundle(rootBundle);
  final raw=await rootBundle.loadString('assets/audio/manifest.json');
  return parseRecordings(raw,manifest.listAssets().toSet(),knowledge.entries.where((e)=>e.lexical).map((e)=>e.id).toSet());
});
