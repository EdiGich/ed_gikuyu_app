import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../knowledge/knowledge_index.dart';
import '../knowledge/personal_library.dart';
import '../knowledge/review_queue.dart';
import '../theme/app_theme.dart';
import '../widgets/common.dart';

class VocabularyReviewScreen extends ConsumerStatefulWidget {
  const VocabularyReviewScreen({super.key});
  @override ConsumerState<VocabularyReviewScreen> createState()=>_VocabularyReviewScreenState();
}
class _VocabularyReviewScreenState extends ConsumerState<VocabularyReviewScreen> {
  List<KnowledgeEntry>? _queue;
  bool _reverse=false,_revealed=false,_busy=false;
  int _position=0,_remembered=0;
  String? _error;
  Future<void> _grade(bool remembered) async {
    if(_busy||!_revealed||_queue==null||_position>=_queue!.length)return;
    final item=_queue![_position];
    setState((){_busy=true;_error=null;});
    try {
      await ref.read(libraryStoreProvider).grade(item.id,remembered);
      if(!mounted)return;
      ref.invalidate(personalLibraryProvider);
      setState((){_position++;if(remembered)_remembered++;_revealed=false;});
    }catch(_){if(mounted)setState(()=>_error='Could not save this review. Try again.');}
    finally{if(mounted)setState(()=>_busy=false);}
  }
  Widget _start(KnowledgeIndex index,PersonalLibrary library) {
    final due=dueVocabulary(index,library,DateTime.now());
    return Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
      const ScreenHeader(eyebrow:'Spaced repetition',title:'Recall what you know.',subtitle:'Review saved vocabulary, one card at a time. No timer. Your answers are self-rated.'),
      const SizedBox(height:16),Text('${due.length} vocabulary cards due',style:Theme.of(context).textTheme.titleLarge),
      const SizedBox(height:8),SwitchListTile(contentPadding:EdgeInsets.zero,title:const Text('English first'),subtitle:const Text('Recall the recorded Gĩkũyũ form instead of its meaning.'),value:_reverse,onChanged:(v)=>setState(()=>_reverse=v)),
      const SizedBox(height:12),FilledButton(onPressed:due.isEmpty?null:()=>setState(()=>_queue=due.take(10).toList(growable:false)),child:Text(due.isEmpty?'No cards due':'Start ${due.length>10?10:due.length} cards')),
      if(due.isEmpty)const Text('Save vocabulary in the dictionary to begin a review.'),
    ]);
  }
  @override Widget build(BuildContext context) {
    final queue=_queue;
    return Scaffold(appBar:AppBar(title:const Text('Vocabulary review')),body:SafeArea(child:ListView(padding:const EdgeInsets.all(20),children:[
      if(queue==null) ref.watch(knowledgeProvider).when(loading:()=>const LinearProgressIndicator(),error:(_,__)=>TextButton(onPressed:()=>ref.invalidate(knowledgeProvider),child:const Text('Could not load vocabulary. Retry')),data:(index)=>ref.watch(personalLibraryProvider).when(loading:()=>const LinearProgressIndicator(),error:(_,__)=>TextButton(onPressed:()=>ref.invalidate(personalLibraryProvider),child:const Text('Could not load saved words. Retry')),data:(library)=>_start(index,library)))
      else if(_position>=queue.length)...[
         Icon(Icons.check_circle_outline,color:AppColors.foreground(context, AppColors.green),size:60),const SizedBox(height:16),Text('Review complete',style:Theme.of(context).textTheme.headlineMedium,textAlign:TextAlign.center),
        Text('$_remembered remembered · ${queue.length-_remembered} to revisit',textAlign:TextAlign.center),const SizedBox(height:12),const Text('Your review intervals have been updated on this device.',textAlign:TextAlign.center),
        const SizedBox(height:16),FilledButton(onPressed:()=>setState((){_queue=null;_position=0;_remembered=0;}),child:const Text('Check remaining reviews')),
      ]else ...[
        Text('Card ${_position+1} of ${queue.length}'),const SizedBox(height:8),AppProgressBar(_position/queue.length,color:AppColors.green),const SizedBox(height:24),
        SurfaceCard(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Eyebrow(_reverse?'Recall the recorded Gĩkũyũ form':'Recall the meaning',color:AppColors.green),const SizedBox(height:12),SelectableText(_reverse?queue[_position].card.meaning:queue[_position].card.form,style:Theme.of(context).textTheme.headlineMedium),
          if(_revealed)...[const Divider(height:30),const Eyebrow('Recorded answer'),const SizedBox(height:8),SelectableText(_reverse?queue[_position].card.form:queue[_position].card.meaning,style:Theme.of(context).textTheme.titleLarge),const SizedBox(height:10),const Text('Other valid forms may exist. Rate whether you recalled this recorded pair.')],
        ])),const SizedBox(height:16),
        if(!_revealed)FilledButton(onPressed:()=>setState(()=>_revealed=true),child:const Text('Reveal answer'))
        else ...[FilledButton(onPressed:_busy?null:()=>_grade(true),child:const Text('Remembered')),OutlinedButton(onPressed:_busy?null:()=>_grade(false),child:const Text('Review again tomorrow'))],
        if(_busy)const LinearProgressIndicator(),if(_error!=null)Text(_error!,style: TextStyle(color:AppColors.foreground(context, AppColors.terracotta))),
      ],
    ])));
  }
}
