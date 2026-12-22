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
import '../services/backup_file.dart';
import '../services/learning_backup.dart';
import '../theme/app_theme.dart';
import '../widgets/ui_kit.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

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
      final shared=await Share.shareXFiles([XFile(file.path,mimeType:'application/json')],subject:'Private Gĩkũyũ learning backup',sharePositionOrigin:box==null?null:(box.localToGlobal(Offset.zero)&box.size));
      if(!recovery&&shared.status!=ShareResultStatus.dismissed)await _stamp();
    } finally { try{await file.delete();}catch(_){} }
  });
  Future<void> _stamp() async {
    await BackupStamp.save(DateTime.now());
    ref.invalidate(lastBackupProvider);
  }
  Future<void> _chooseFile() async {
    if(_busy || _staged)return;
    String? text;
    try{text=await BackupFilePicker.pick();}
    on BackupPickError catch(e){if(mounted)setState(()=>_notice=e.message);return;}
    if(text==null||!mounted)return;
    _text.text=text;
    await _restore();
  }
  Future<void> _restore() async {
    if(_busy || _staged)return;
    if(_text.text.trim().isEmpty){setState(()=>_notice='Choose a backup file or paste one first.');return;}
    final confirmed=await showDialog<bool>(context:context,builder:(c)=>AlertDialog(title:const Text('Replace local learning records?'),content:const Text('This replaces the six local stores and all learning database records, not merges them. Your current records will be backed up on this device before the restore is applied. Your API key is not affected. Fully close and reopen the app after staging.'),actions:[TextButton(onPressed:()=>Navigator.pop(c,false),child:const Text('Cancel')),FilledButton(onPressed:()=>Navigator.pop(c,true),child:const Text('Validate and stage'))]));
    if(confirmed!=true||!mounted)return;
    await _run(() async {
      await (await LearningBackup.open()).stage(_text.text.trim());
      if(mounted)setState((){_staged=true;_text.clear();});
    });
  }
  @override Widget build(BuildContext context) {
    final idle=!_busy&&!_staged;
    Widget action(IconData icon,String title,String subtitle,VoidCallback run,{Color accent=AppColors.terracotta})=>Opacity(
      opacity:idle?1:.5,child:GroupedRow(icon:icon,title:title,subtitle:subtitle,accent:accent,onTap:idle?run:null));
    return PopScope(canPop:!_staged&&!_busy,child:Scaffold(
      appBar:flatAppBar(context,title:const Text('Learning backup & restore'),automaticallyImplyLeading:!_staged),
      body:ListView(padding:EdgeInsets.fromLTRB(20,4,20,32+MediaQuery.paddingOf(context).bottom),children:[
        const PageHero(
          key:ValueKey('backup_hero'),
          colors:AppPalettes.lake,
          icon:LucideIcons.shieldCheck,
          eyebrow:'Your learning records',
          title:'Keep a private copy of your learning records',
          subtitle:'Includes lessons, practice, saved notes, vocabulary review, bookmarks, game rewards, reading positions, favourites and retained tutor chat. Does not include API keys or downloaded AI models.',
        ),
        const SizedBox(height:12),
        RaisedTile(color:AppColors.roseTint,textured:false,child:Row(children:[
          const IconBubble(LucideIcons.triangleAlert,size:36),
          const SizedBox(width:12),
          Expanded(child:Text('The JSON is not encrypted; share only with a trusted destination.',style:TextStyle(color:AppColors.adapt(context,AppColors.ink)))),
        ])),
        const SizedBox(height:24),
        const KenteHeading('Back up'),
        const SizedBox(height:12),
        GroupedCard(key:const ValueKey('backup_actions'),children:[
          action(LucideIcons.share2,'Share backup file','Save it to Files, Drive or a chat',()=>_share(),accent:AppColors.green),
          action(LucideIcons.copy,'Copy backup JSON','Paste it somewhere safe',()=>_run(()async{await Clipboard.setData(ClipboardData(text:await _capture()));await _stamp();if(mounted)setState(()=>_notice='Backup copied. Clipboard contents are private learning data; clear them when finished.');})),
          action(LucideIcons.history,'Share last pre-restore copy','The records from before your last restore',()=>_share(recovery:true),accent:AppColors.gold),
        ]),
        const SizedBox(height:28),
        const KenteHeading('Restore a full backup'),
        const SizedBox(height:10),
        Text('Choose the backup file you saved, from Files, Downloads or Drive. Only full learning backups from v1.4 or later are supported.',
          style:TextStyle(color:AppColors.adapt(context,AppColors.muted),height:1.4)),
        const SizedBox(height:12),
        GroupedCard(key:const ValueKey('restore_actions'),children:[
          action(LucideIcons.fileUp,'Choose backup file','Opens your phone’s file chooser',_chooseFile,accent:AppColors.green),
        ]),
        const SizedBox(height:18),
        Text('Or paste the backup text instead:',style:TextStyle(color:AppColors.adapt(context,AppColors.muted),height:1.4)),
        const SizedBox(height:10),
        TextField(controller:_text,enabled:idle,minLines:3,maxLines:6,autocorrect:false,enableSuggestions:false,
          decoration:InputDecoration(hintText:'Paste backup JSON',filled:true,fillColor:AppColors.adapt(context,AppColors.surface),
            border:OutlineInputBorder(borderRadius:BorderRadius.circular(20),borderSide:BorderSide.none))),
        const SizedBox(height:10),
        Align(alignment:Alignment.centerLeft,child:TextButton.icon(onPressed:idle?()=>_run(()async{final value=await Clipboard.getData(Clipboard.kTextPlain);if(mounted)_text.text=value?.text??'';}):null,
          icon:const Icon(LucideIcons.clipboardPaste),label:const Text('Paste from clipboard'))),
        const SizedBox(height:6),
        ArrowPillButton(label:'Validate and restore on restart',onPressed:idle?_restore:null),
        if(_busy)const Padding(padding:EdgeInsets.only(top:14),child:LinearProgressIndicator()),
        if(_notice!=null)Padding(padding:const EdgeInsets.only(top:14),child:RaisedTile(textured:false,child:Row(children:[
          const IconBubble(LucideIcons.info,size:36,color:AppColors.green),
          const SizedBox(width:12),
          Expanded(child:Text(_notice!)),
        ]))),
        if(_staged)const Padding(padding:EdgeInsets.only(top:16),child:ResultTile(right:true,title:'Restore staged',children:[
          Text('Fully close the application, then reopen it. Do not continue learning until it has restarted.',style:TextStyle(fontWeight:FontWeight.bold)),
        ])),
      ]),
    ));
  }
}
