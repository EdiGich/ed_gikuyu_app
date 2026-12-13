import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../games/game_content.dart';
import '../games/game_progress.dart';
import '../learning/learning_providers.dart';
import '../lessons/reading_position.dart';
import '../lessons/learner_content.dart';
import '../lessons/study_content.dart';
import '../theme/app_theme.dart';
import '../widgets/common.dart';

const gameLabels = {GameMode.bubbles:'Bubble Pop', GameMode.matching:'Match the pairs', GameMode.spelling:'Complete the word', GameMode.sentences:'Sentence builder', GameMode.grammar:'Grammar challenge', GameMode.nounClasses:'Noun class challenge', GameMode.prefixes:'Prefix challenge'};
const gameIcons = {GameMode.bubbles:Icons.bubble_chart, GameMode.matching:Icons.compare_arrows, GameMode.spelling:Icons.spellcheck, GameMode.sentences:Icons.extension, GameMode.grammar:Icons.emoji_events_outlined, GameMode.nounClasses:Icons.category_outlined, GameMode.prefixes:Icons.text_fields};

class GamesScreen extends ConsumerWidget {
  const GamesScreen({super.key, this.topicIds});
  final Set<String>? topicIds;
  @override
  Widget build(BuildContext context, WidgetRef ref) => Scaffold(appBar: AppBar(title: Text(topicIds == null ? 'Learning games' : 'Stage challenge')),
    body: ref.watch(studyContentProvider).when(loading:()=>const Center(child:CircularProgressIndicator()),
      error:(_,__)=>Center(child:TextButton(onPressed:()=>ref.invalidate(studyContentProvider),child:const Text('Retry loading offline games'))),
      data:(study)=>ListView(padding:const EdgeInsets.all(20),children:[
        const ScreenHeader(eyebrow:'Play offline',title:'Learn by playing.',subtitle:'No timer or lives. Practise at your own pace.'),
        const GameRewardsCard(), const SizedBox(height:16),
        for(final mode in GameMode.values) ...[
          SurfaceCard(onTap: () {
            final rounds = buildGameRounds(study,mode,topicIds:topicIds);
            if (rounds.isEmpty) { ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('Not enough verified examples for this game in this selection. Try another game.'))); return; }
            Navigator.push(context,MaterialPageRoute<void>(builder:(_)=>_GamePlay(mode:mode,rounds:rounds)));
          },child:Row(children:[Icon(gameIcons[mode],color:AppColors.foreground(context, AppColors.green),size:32),const SizedBox(width:12),Expanded(child:Text(gameLabels[mode]!,style:Theme.of(context).textTheme.titleMedium)),const Icon(Icons.chevron_right)])),const SizedBox(height:10),
        ],
      ])));
}

class GameRewardsCard extends ConsumerWidget {
  const GameRewardsCard({super.key});
  @override Widget build(BuildContext context, WidgetRef ref) => ref.watch(gameProgressProvider).when(
    loading:()=>const LinearProgressIndicator(),error:(_,__)=>TextButton(onPressed:()=>ref.invalidate(gameProgressProvider),child:const Text('Game rewards unavailable. Retry.')),
    data:(p){
      final learning = ref.watch(learningSummaryProvider).valueOrNull;
      final xp = p.xp + (learning?.correct ?? 0) * 10 + (learning?.learnedTopics ?? 0) * 20;
      final todayXp = p.todayXp + (learning?.todayCorrect ?? 0) * 10;
      final days = {...p.days, ...?learning?.activeDays};
      final now = DateTime.now(); var day = DateTime(now.year,now.month,now.day);
      if (!days.contains(learningDay(day))) day = DateTime(day.year,day.month,day.day-1);
      var streak = 0; while(days.contains(learningDay(day))) { streak++; day = DateTime(day.year,day.month,day.day-1); }
      return SurfaceCard(color:AppColors.greenTint,child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
      const Eyebrow('Learning rewards',color:AppColors.green), const SizedBox(height:8),
      Wrap(spacing:18,runSpacing:8,children:[Text('$xp XP',style:Theme.of(context).textTheme.titleLarge),Text('$streak day streak'),Text('${p.events.length} games')]),
      const SizedBox(height:12),Text('Daily practice + games goal · $todayXp/50 XP'),const SizedBox(height:6),AppProgressBar((todayXp/50).clamp(0.0,1.0).toDouble(),color:AppColors.green),
      const SizedBox(height:12),Wrap(spacing:8,runSpacing:6,children:[Chip(avatar:Icon(p.events.isNotEmpty?Icons.emoji_events:Icons.lock_outline,size:18),label:const Text('First game')),Chip(avatar:Icon(p.perfect>0?Icons.star:Icons.lock_outline,size:18),label:const Text('Perfect round')),Chip(avatar:Icon(streak>=7?Icons.local_fire_department:Icons.lock_outline,size:18),label:const Text('7-day streak'))]),
      if(learning==null) const Text('Game XP shown while other learning records load.'),
    ])); });
}

class _GamePlay extends ConsumerStatefulWidget {
  const _GamePlay({required this.mode,required this.rounds});
  final GameMode mode; final List<GameRound> rounds;
  @override ConsumerState<_GamePlay> createState()=>_GamePlayState();
}
class _GamePlayState extends ConsumerState<_GamePlay> {
  final _id = 'game_${DateTime.now().microsecondsSinceEpoch}';
  int _index=0, _correct=0;
  String? _selected, _left, _message;
  bool _answered=false, _right=false, _finished=false, _saving=false, _saved=false, _matchMistake=false;
  final _matched=<String>{}; final _words=<String>[];
  GameRound get r=>widget.rounds[_index];
  void _judge(bool correct) {
    if (_answered) return;
    setState((){_answered=true;_right=correct;if(correct)_correct++;});
    if (!MediaQuery.disableAnimationsOf(context)) { if(correct) { HapticFeedback.lightImpact(); SystemSound.play(SystemSoundType.click); } else { HapticFeedback.selectionClick(); } }
  }
  void _choose(String value) { if(_answered)return; setState(()=>_selected=value); _judge(value==r.answer); }
  void _match(String value) {
    if(_left==null || _answered || _matched.any((k)=>r.pairs[k]==value))return;
    final key=_left!;
    setState((){if(r.pairs[key]==value){_matched.add(key);_message='Matched!';}else{_matchMistake=true;_message='Try that pair again.';} _left=null;});
    if(_matched.length==r.pairs.length)_judge(!_matchMistake);
  }
  Future<void> _save() async {
    if(_saving||_saved)return;setState(()=>_saving=true);
    try {await ref.read(gameProgressStoreProvider).record(_id,_correct,widget.rounds.length); if(mounted){ref.invalidate(gameProgressProvider);setState(()=>_saved=true);}}
    catch(_){if(mounted)ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('Could not save rewards. Retry before leaving.')));}
    finally{if(mounted)setState(()=>_saving=false);}
  }
  void _next(){if(!_answered)return;if(_index==widget.rounds.length-1){setState(()=>_finished=true);_save();return;}setState((){_index++;_answered=false;_right=false;_selected=null;_left=null;_message=null;_matchMistake=false;_matched.clear();_words.clear();});}
  @override Widget build(BuildContext context)=>Scaffold(appBar:AppBar(title:Text(gameLabels[widget.mode]!)),body:SafeArea(child:ListView(padding:const EdgeInsets.all(20),children:[
    if(_finished)...[
      const Icon(Icons.emoji_events,color:AppColors.gold,size:76),const SizedBox(height:12),Text('Challenge complete!',style:Theme.of(context).textTheme.headlineMedium,textAlign:TextAlign.center),
      Text('$_correct of ${widget.rounds.length} rounds correct',textAlign:TextAlign.center),Text('${_correct*10+30+(_correct==widget.rounds.length?50:0)} XP',style:Theme.of(context).textTheme.headlineSmall,textAlign:TextAlign.center),
      const SizedBox(height:16),if(_saving)const LinearProgressIndicator() else if(!_saved)FilledButton(onPressed:_save,child:const Text('Retry saving XP')) else ...[const Text('Rewards saved on this device.',textAlign:TextAlign.center),FilledButton(onPressed:()=>Navigator.pop(context),child:const Text('Back to games'))],
    ]else ...[
      Text('Round ${_index+1} of ${widget.rounds.length} · $_correct correct'),const SizedBox(height:8),AppProgressBar((_index+(_answered?1:0))/widget.rounds.length,color:AppColors.green),const SizedBox(height:24),Text(learnerQuestionPrompt(r.prompt),style:Theme.of(context).textTheme.headlineSmall,textAlign:TextAlign.center),const SizedBox(height:20),
      if(widget.mode==GameMode.matching) ...[
        Row(crossAxisAlignment:CrossAxisAlignment.start,children:[Expanded(child:Column(children:[for(final word in r.pairs.keys) Padding(padding:const EdgeInsets.only(bottom:8),child:OutlinedButton(style:OutlinedButton.styleFrom(minimumSize:const Size.fromHeight(48),backgroundColor:_matched.contains(word)?AppColors.adapt(context, AppColors.greenTint):_left==word?AppColors.adapt(context, AppColors.roseTint):null),onPressed:_answered||_matched.contains(word)?null:()=>setState(()=>_left=word),child:Text(word)))])),const SizedBox(width:8),Expanded(child:Column(children:[for(final value in r.options) Padding(padding:const EdgeInsets.only(bottom:8),child:OutlinedButton(style:OutlinedButton.styleFrom(minimumSize:const Size.fromHeight(48),backgroundColor:_matched.any((k)=>r.pairs[k]==value)?AppColors.adapt(context, AppColors.greenTint):null),onPressed:_left==null||_matched.any((k)=>r.pairs[k]==value)?null:()=>_match(value),child:Text(value)))]))]),
        Text(_message??'Choose a Gĩkũyũ word, then its meaning.'),
      ]else if(widget.mode==GameMode.sentences)...[
        SurfaceCard(child:Wrap(spacing:6,children:[if(_words.isEmpty)const Text('Tap words to build the sentence.'),for(final w in _words) InputChip(label:Text(w),onDeleted:_answered?null:()=>setState(()=>_words.remove(w)))])),const SizedBox(height:12),
        Wrap(spacing:8,runSpacing:8,children:[for(final w in r.options)ActionChip(label:Text(w),onPressed:_answered||_words.contains(w)?null:()=>setState(()=>_words.add(w)))]),
        const SizedBox(height:12),FilledButton(onPressed:_answered||_words.length!=r.options.length?null:()=>_judge(_words.join(' ')==r.answer),child:const Text('Check sentence')),
      ]else if(widget.mode==GameMode.bubbles) ...[
        LayoutBuilder(builder:(context,c){final size=(c.maxWidth/2-12).clamp(80.0,150.0).toDouble();return Wrap(alignment:WrapAlignment.center,spacing:12,runSpacing:12,children:[for(final w in r.options) Semantics(button:true,label:w,child:InkWell(customBorder:const CircleBorder(),onTap:_answered?null:()=>_choose(w),child:AnimatedScale(scale: _selected == w ? .91 : 1.0,duration:MediaQuery.disableAnimationsOf(context)?Duration.zero:const Duration(milliseconds:180),child:AnimatedContainer(duration:MediaQuery.disableAnimationsOf(context)?Duration.zero:const Duration(milliseconds:220),width:size,height:size,alignment:Alignment.center,padding:const EdgeInsets.all(9),decoration:BoxDecoration(shape:BoxShape.circle,color:_answered&&w==r.answer?AppColors.green:_selected==w?AppColors.terracotta:AppColors.adapt(context, AppColors.greenTint),border:Border.all(color:AppColors.green,width:2),boxShadow:const[BoxShadow(color:Color(0x33000000),offset:Offset(0,5),blurRadius:6)]),child:Text(w,textAlign:TextAlign.center,style:TextStyle(fontWeight:FontWeight.bold,color:_answered&&(w==r.answer||w==_selected)?Colors.white:AppColors.adapt(context, AppColors.ink)))))))]);}),
      ]else for(final w in r.options)Padding(padding:const EdgeInsets.only(bottom:8),child:SurfaceCard(color:_answered&&w==r.answer?AppColors.greenTint:_selected==w?AppColors.roseTint:AppColors.surface,onTap:_answered?null:()=>_choose(w),child:Text(w))),
      if(_answered)...[const SizedBox(height:18),SurfaceCard(color:_right?AppColors.greenTint:AppColors.roseTint,child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text(_right?'Correct! +10 XP':'Good practice. Keep going.',style:Theme.of(context).textTheme.titleMedium),if(!_right&&r.answer.isNotEmpty)Text('Recorded answer: ${r.answer}'),if(r.hint.isNotEmpty&&r.hint!=r.answer)Text(r.hint)])),const SizedBox(height:12),FilledButton(onPressed:_next,child:Text(_index==widget.rounds.length-1?'Finish':'Next round'))],
    ],
  ])));
}
