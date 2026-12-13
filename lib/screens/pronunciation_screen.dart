import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:just_audio/just_audio.dart';
import '../audio/pronunciation.dart';
import '../knowledge/knowledge_index.dart';

class PronunciationScreen extends ConsumerStatefulWidget {
  const PronunciationScreen({super.key});
  @override ConsumerState<PronunciationScreen> createState()=>_PronunciationScreenState();
}
class _PronunciationScreenState extends ConsumerState<PronunciationScreen> {
  final _player=AudioPlayer();
  String? _active, _error;
  bool _loading=false;
  Future<void> _play(PronunciationRecording recording) async {
    if(_loading)return;
    setState((){_loading=true;_error=null;});
    try {
      await _player.stop();
      if(!mounted)return;
      await _player.setAsset(recording.asset);
      if(!mounted)return;
      setState(()=>_active=recording.entryId);
      unawaited(_player.play().catchError((Object error){if(mounted)setState(()=>_error='Playback failed. Try again.');}));
    } catch (_) {if(mounted)setState(()=>_error='Could not open the bundled recording.');}
    finally {if(mounted)setState(()=>_loading=false);}
  }
  @override void dispose(){unawaited(_player.dispose());super.dispose();}
  @override Widget build(BuildContext context)=>Scaffold(appBar:AppBar(title:const Text('Pronunciation recordings')),body:ref.watch(pronunciationProvider).when(
    loading:()=>const Center(child:CircularProgressIndicator()),error:(_,__)=>Center(child:TextButton(onPressed:()=>ref.invalidate(pronunciationProvider),child:const Text('Audio pack could not be validated. Retry'))),data:(recordings){
      final index=ref.watch(knowledgeProvider).valueOrNull;
      if(recordings.isEmpty)return const Padding(padding:EdgeInsets.all(24),child:Text('No reviewed Gĩkũyũ recordings are bundled yet. The offline player is ready for a curated audio pack; text lessons remain available.'));
      return ListView(padding:const EdgeInsets.all(16),children:[
        const Text('Play locally stored recordings. No internet or speech synthesis is used.'),
        if(_error!=null)Text(_error!),if(_loading)const LinearProgressIndicator(),
        for(final r in recordings.values) Card(child:ListTile(title:Text(index?.byId(r.entryId)?.card.form??'Recorded word'),subtitle:Text('${index?.byId(r.entryId)?.card.meaning??''}\n${r.speakerCredit} · ${r.license}'),trailing:IconButton(tooltip:'Play recording',onPressed:_loading?null:()=>_play(r),icon:const Icon(Icons.play_circle_outline)))),
        if(_active!=null)TextButton.icon(onPressed:_loading?null:() async {try{await _player.stop();if(mounted)setState(()=>_active=null);}catch(_){if(mounted)setState(()=>_error='Could not stop playback.');}},icon:const Icon(Icons.stop),label:const Text('Stop playback')),
      ]);
    }));
}
