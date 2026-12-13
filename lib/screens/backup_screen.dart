import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import '../games/game_progress.dart';
import '../grammar_path/grammar_path_data.dart';
import '../knowledge/personal_library.dart';
import '../lessons/reading_position.dart';
import '../proverbs/proverbs_data.dart';
import '../providers.dart';
import '../services/learning_backup.dart';

class BackupScreen extends ConsumerStatefulWidget {
  const BackupScreen({super.key});
  @override ConsumerState<BackupScreen> createState()=>_BackupScreenState();
}
class _BackupScreenState extends ConsumerState<BackupScreen> {
  final _text=TextEditingController();
  bool _busy=false, _staged=false;
  String? _notice;
  @override void dispose(){_text.dispose();super.dispose();}
  Future<void> _run(Future<void> Function() action) async {
    if(_busy || _staged)return;
    setState((){_busy=true;_notice=null;});
    try{await action();}catch(_){if(mounted)setState(()=>_notice='Could not complete the backup operation. Check the file format, size and available storage.');}
    finally{if(mounted)setState(()=>_busy=false);}
  }
  Future<String> _capture() async {
    final progress=ref.read(grammarProgressProvider.notifier);
    final favourites=ref.read(proverbFavoritesProvider.notifier);
    await progress.ready;await progress.flush();await favourites.flush();
    if(progress.persistenceWarning!=null || favourites.persistenceWarning!=null) throw StateError('Unsaved progress');
    await ref.read(readingPositionsProvider).snapshot();
    await ref.read(gameProgressStoreProvider).snapshot();
    await ref.read(libraryStoreProvider).snapshot();
    await ref.read(tutorHistoryProvider).load();
    return (await LearningBackup.open()).capture(ref.read(dbProvider));
  }
  Future<void> _share({bool recovery=false}) => _run(() async {
    final saved=(await LearningBackup.open()).recovery;
    if(recovery && !await saved.exists()) { if(mounted)setState(()=>_notice='No pre-restore recovery copy exists yet.');return; }
    final text=recovery?await saved.readAsString():await _capture();
    final directory=await getTemporaryDirectory();
    final file=File(p.join(directory.path,'gikuyu-learning-${DateTime.now().millisecondsSinceEpoch}.json'));
    await file.writeAsString(text,flush:true);
    try {
      if(!mounted)return;
      final box=context.findRenderObject() as RenderBox?;
      await Share.shareXFiles([XFile(file.path,mimeType:'application/json')],subject:'Private Gĩkũyũ learning backup',sharePositionOrigin:box==null?null:(box.localToGlobal(Offset.zero)&box.size));
    } finally { try{await file.delete();}catch(_){} }
  });
  Future<void> _restore() async {
    if(_busy || _staged)return;
    final confirmed=await showDialog<bool>(context:context,builder:(c)=>AlertDialog(title:const Text('Replace local learning records?'),content:const Text('This replaces the six local stores and all learning database records, not merges them. Your current records will be backed up on this device before the restore is applied. Your API key is not affected. Fully close and reopen the app after staging.'),actions:[TextButton(onPressed:()=>Navigator.pop(c,false),child:const Text('Cancel')),FilledButton(onPressed:()=>Navigator.pop(c,true),child:const Text('Validate and stage'))]));
    if(confirmed!=true||!mounted)return;
    await _run(() async {
      await (await LearningBackup.open()).stage(_text.text.trim());
      if(mounted)setState((){_staged=true;_text.clear();});
    });
  }
  @override Widget build(BuildContext context)=>PopScope(canPop:!_staged&&!_busy,child:Scaffold(appBar:AppBar(title:const Text('Learning backup & restore'),automaticallyImplyLeading:!_staged),body:ListView(padding:const EdgeInsets.all(20),children:[
    const Text('Keep a private copy of your learning records',style:TextStyle(fontSize:20,fontWeight:FontWeight.bold)),
    const SizedBox(height:10),const Text('Includes lessons, practice, saved notes, vocabulary review, bookmarks, game rewards, reading positions, favourites and retained tutor chat. Does not include API keys or downloaded AI models. The JSON is not encrypted; share only with a trusted destination.'),
    const SizedBox(height:16),FilledButton.icon(onPressed:_busy||_staged?null:()=>_share(),icon:const Icon(Icons.ios_share),label:const Text('Share backup file')),
    OutlinedButton.icon(onPressed:_busy||_staged?null:()=>_run(()async{await Clipboard.setData(ClipboardData(text:await _capture()));if(mounted)setState(()=>_notice='Backup copied. Clipboard contents are private learning data; clear them when finished.');}),icon:const Icon(Icons.copy),label:const Text('Copy backup JSON')),
    OutlinedButton.icon(onPressed:_busy||_staged?null:()=>_share(recovery:true),icon:const Icon(Icons.restore),label:const Text('Share last pre-restore copy')),
    const Divider(height:32),const Text('Restore a full backup',style:TextStyle(fontSize:18,fontWeight:FontWeight.bold)),
    const Text('Open the saved JSON in a text editor and paste its contents below. Only full learning backups from v1.4 or later are supported here.'),
    const SizedBox(height:8),TextField(controller:_text,enabled:!_busy&&!_staged,minLines:3,maxLines:6,autocorrect:false,enableSuggestions:false,decoration:const InputDecoration(border:OutlineInputBorder(),hintText:'Paste backup JSON')),
    OutlinedButton.icon(onPressed:_busy||_staged?null:()=>_run(()async{final value=await Clipboard.getData(Clipboard.kTextPlain);if(mounted)_text.text=value?.text??'';}),icon:const Icon(Icons.paste),label:const Text('Paste from clipboard')),
    FilledButton(onPressed:_busy||_staged?null:_restore,child:const Text('Validate and restore on restart')),
    if(_busy)const LinearProgressIndicator(),if(_notice!=null)Text(_notice!),
    if(_staged)const Padding(padding:EdgeInsets.only(top:16),child:Text('Restore staged. Fully close the application, then reopen it. Do not continue learning until it has restarted.',style:TextStyle(fontWeight:FontWeight.bold))),
  ])));
}
