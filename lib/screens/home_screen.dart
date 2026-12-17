import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../learning/learning_links.dart';
import '../learning/learning_providers.dart';
import '../learning/learning_summary.dart';
import '../models/practice.dart';
import '../knowledge/knowledge_index.dart';
import '../knowledge/personal_library.dart';
import '../proverbs/proverbs_data.dart';
import 'library_screen.dart';
import 'vocabulary_review_screen.dart';
import 'stories_screen.dart';
import 'pronunciation_screen.dart';
import '../audio/pronunciation.dart';
import '../theme/app_theme.dart';
import '../widgets/common.dart';
import 'practice_screen.dart';
import 'proverbs_screen.dart';
import 'games_screen.dart';
import 'songs_screen.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key, required this.onGoTo});
  final void Function(int) onGoTo;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final summary = ref.watch(learningSummaryProvider);
    final s = summary.valueOrNull;
    final session = s?.incompleteSession;
    final challenge=s?.todayChallenge;
    return ListView(padding: const EdgeInsets.fromLTRB(24,16,24,24), children: [
      const ScreenHeader(eyebrow:'Gĩkũyũ',title:'Your roots, rediscovered.',subtitle:'Continue learning at your own pace.',trailing:PillTag('On device',bg:AppColors.surface,fg:AppColors.muted)),
      summary.when(loading:()=>const LinearProgressIndicator(), error:(_,__)=>SurfaceCard(child:Column(children:[
        const Text('Could not read your learning progress.'),TextButton(onPressed:()=>ref.invalidate(learningSummaryProvider),child:const Text('Retry')),
        TextButton(onPressed:()=>onGoTo(1),child:const Text('Open lessons')),
      ])),data:(s)=>_next(context,ref,s)),
      const SizedBox(height:16),
      ref.watch(proverbsProvider).maybeWhen(
        data: (proverbs) {
          if (proverbs.isEmpty) return const SizedBox.shrink();
          final now = DateTime.now();
          final day = DateTime.utc(now.year, now.month, now.day).difference(DateTime.utc(2020)).inDays;
          final todayProverb = proverbs[day % proverbs.length];
          return Row(
            children: [
              Expanded(
                child: SurfaceCard(
                  border: AppColors.green,
                  onTap: () => Navigator.push(
                    context, 
                    MaterialPageRoute<void>(builder: (_) => ProverbsScreen(initialProverbId: todayProverb.id))
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(Icons.format_quote_rounded, color: AppColors.foreground(context, AppColors.green), size: 20),
                            const SizedBox(width: 8),
                            const Eyebrow('Thimo · Proverbs', color: AppColors.green),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Sayings from the elders',
                          style: TextStyle(color: AppColors.adapt(context, AppColors.muted), fontSize: 13),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: SurfaceCard(
                  color: AppColors.greenTint,
                  onTap: () => Navigator.push(
                    context, 
                    MaterialPageRoute<void>(builder: (_) => const GamesScreen())
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      children: [
                        Icon(Icons.sports_esports_outlined, color: AppColors.foreground(context, AppColors.green)),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            'Mĩthako · Games',
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          );
        },
        orElse: () => const SizedBox.shrink(),
      ),
      const SizedBox(height: 12),
      SurfaceCard(onTap:()=>Navigator.push(context,MaterialPageRoute<void>(builder:(_)=>const SongsScreen())),child:const ListTile(contentPadding:EdgeInsets.zero,leading:Icon(Icons.music_note),title:Text('Nyĩmbo · Gospel Songs'),subtitle:Text('Open Gĩkũyũ gospel songs on Spotify'),trailing:Icon(Icons.chevron_right))),
      const SizedBox(height:12),
      SurfaceCard(onTap:()=>Navigator.push(context,MaterialPageRoute<void>(builder:(_)=>PracticeScreen(standalone:true,initialSource:PracticeSource.challenge,sessionId:challenge?.id))),child:ListTile(contentPadding:EdgeInsets.zero,leading:Icon(challenge?.isCompleted==true?Icons.check_circle_outline:Icons.flag_outlined),title:const Text('Daily challenge'),subtitle:Text(challenge==null?'Five offline questions, adapted to your practice.':challenge.isCompleted?'Completed · ${challenge.correctCount}/${challenge.questions.length} correct':'Resume · ${challenge.answeredCount}/${challenge.questions.length} answered'),trailing:const Icon(Icons.chevron_right))),
      const SizedBox(height:12),
      SurfaceCard(onTap:()=>Navigator.push(context,MaterialPageRoute<void>(builder:(_)=>const PracticeScreen(standalone:true,initialSource:PracticeSource.mistakes))),child:const ListTile(contentPadding:EdgeInsets.zero,leading:Icon(Icons.restart_alt),title:Text('Practise your mistakes'),subtitle:Text('Retry questions you last missed.'),trailing:Icon(Icons.chevron_right))),
      const SizedBox(height:12),
      if (s != null) ...[
        if (session != null) ...[
          SurfaceCard(onTap:()=>Navigator.push(context,MaterialPageRoute<void>(builder:(_)=>PracticeScreen(standalone:true,sessionId:session.id))),child:Row(children:[
             Icon(Icons.play_circle_outline,color:AppColors.foreground(context, AppColors.terracotta)),const SizedBox(width:12),Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
              const Text('Resume practice',style:TextStyle(fontWeight:FontWeight.bold)),Text('${session.answeredCount}/${session.questions.length} answered · ${practiceSourceLabel(session.source)}'),
            ])),const Icon(Icons.chevron_right),])),const SizedBox(height:12),
        ],
        SurfaceCard(onTap:s.due>0?()=>Navigator.push(context,MaterialPageRoute<void>(builder:(_)=>const PracticeScreen(standalone:true,initialSource:PracticeSource.review))):()=>onGoTo(2),child:Row(children:[
           Icon(Icons.history,color:AppColors.foreground(context, AppColors.terracotta)),const SizedBox(width:12),Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
            Text(s.due==0?'No revisions due':'${s.due} questions due for revision',style:const TextStyle(fontWeight:FontWeight.bold)),
            Text(s.due==0?'Start a fresh offline practice session.':'Revisit scheduled questions offline.'),
          ])),const Icon(Icons.chevron_right),])),const SizedBox(height:12),
        if(s.reviews.isNotEmpty) ...[
          SurfaceCard(onTap:()=>onGoTo(3),child:Row(children:[ Icon(Icons.psychology_outlined,color:AppColors.foreground(context, AppColors.terracotta)),const SizedBox(width:12),Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
            const Text('Focus your next review',style:TextStyle(fontWeight:FontWeight.bold)),Text(s.reviews.first.topic.node.title),Text('${s.reviews.first.missed} latest answers missed · See progress'),
          ])),const Icon(Icons.chevron_right)])),const SizedBox(height:12),
        ],
        for(final warning in s.warnings) Text(warning,style: TextStyle(color:AppColors.foreground(context, AppColors.terracotta))),
      ],
      SurfaceCard(onTap:()=>Navigator.push(context,MaterialPageRoute<void>(builder:(_)=>const LibraryScreen())),child:Row(children:[ Icon(Icons.library_books_outlined,color:AppColors.foreground(context, AppColors.green)),const SizedBox(width:12),Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[const Text('Offline dictionary & saved words',style:TextStyle(fontWeight:FontWeight.bold)),Text(ref.watch(personalLibraryProvider).maybeWhen(data:(library)=>'${library.dueCount(DateTime.now())} vocabulary reviews due · Search and bookmark lessons',orElse:()=> 'Search, save vocabulary and bookmark lessons'))])),const Icon(Icons.chevron_right)])),
      const SizedBox(height:12),
      ref.watch(personalLibraryProvider).maybeWhen(data:(library)=>SurfaceCard(color:AppColors.greenTint,onTap:()=>Navigator.push(context,MaterialPageRoute<void>(builder:(_)=>const VocabularyReviewScreen())),child:Row(children:[ Icon(Icons.style_outlined,color:AppColors.foreground(context, AppColors.green)),const SizedBox(width:12),Expanded(child:Text('Vocabulary review · ${library.dueCount(DateTime.now())} due\nRecall saved words one at a time.')),const Icon(Icons.chevron_right)])),orElse:()=>const SizedBox.shrink()),
      const SizedBox(height:12),
      ref.watch(knowledgeProvider).maybeWhen(data:(index)=>_dailyExample(context,ref,index),orElse:()=>const SizedBox.shrink()),
      const SizedBox(height:12),
      if (showPronunciationEntry(ref.watch(pronunciationProvider))) ...[
        SurfaceCard(onTap:()=>Navigator.push(context,MaterialPageRoute<void>(builder:(_)=>const PronunciationScreen())),child:const ListTile(contentPadding:EdgeInsets.zero,leading:Icon(Icons.record_voice_over_outlined),title:Text('Pronunciation recordings'),subtitle:Text('Offline audio library'),trailing:Icon(Icons.chevron_right))),
        const SizedBox(height:12),
      ],
      SurfaceCard(onTap:()=>Navigator.push(context,MaterialPageRoute<void>(builder:(_)=>const StoriesScreen())),child: Row(children:[Icon(Icons.auto_stories_outlined,color:AppColors.foreground(context, AppColors.green)),SizedBox(width:12),Expanded(child:Text('Stories & cultural readings')),Icon(Icons.chevron_right)])),
      const SizedBox(height:12),
      SurfaceCard(onTap:()=>onGoTo(4),child: Row(children:[Icon(Icons.auto_awesome_outlined,color:AppColors.foreground(context, AppColors.terracotta)),SizedBox(width:12),Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text('Mũrutani · AI Tutor',style:TextStyle(fontWeight:FontWeight.bold)),Text('Ask a question or search the offline grammar.') ])),Icon(Icons.chevron_right)])),
    ]);
  }

  Widget _dailyExample(BuildContext context, WidgetRef ref, KnowledgeIndex index) {
    final example=index.daily(DateTime.now());
    if(example==null)return const SizedBox.shrink();
    return SurfaceCard(onTap:()=>openLearningSource(context,ref,LearningSource(example.lessonId,example.slideIndex)),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
      const Eyebrow('Word or phrase of the day',color:AppColors.green),const SizedBox(height:8),
      Text(example.card.form,style:Theme.of(context).textTheme.headlineSmall),Text(example.card.meaning),const SizedBox(height:8),
       Text('Tap to learn more',style:TextStyle(color:AppColors.adapt(context, AppColors.muted),fontSize:12)),
    ]));
  }

  Widget _next(BuildContext context, WidgetRef ref, LearningSummary s) {
    final topic=s.resumeTopic;
    return Container(padding:const EdgeInsets.all(20),decoration:BoxDecoration(color:AppColors.terracotta,borderRadius:BorderRadius.circular(26)),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
      const Text('YOUR NEXT STEP',style:TextStyle(color:Colors.white70,fontSize:12,fontWeight:FontWeight.bold)),const SizedBox(height:10),
      Text(topic?.node.title??'All learning topics marked complete.',style:Theme.of(context).textTheme.headlineSmall?.copyWith(color:Colors.white)),
      const SizedBox(height:8),Text(topic==null?'Revisit the grammar or practise what you learned.':s.resumePage==null?'Stage ${topic.chapter.number}':'Continue where you left off',style:const TextStyle(color:Colors.white70)),
      const SizedBox(height:14),AppProgressBar(s.completion,color:Colors.white,track:const Color(0x55000000)),const SizedBox(height:8),
      Text('${s.learnedTopics}/${s.totalTopics} topics marked learned',style:const TextStyle(color:Colors.white70)),const SizedBox(height:14),
      PrimaryButton(topic==null?'Browse lessons':s.resumePage==null?'Start topic':'Continue lesson',inverted:true,onTap:topic==null?()=>onGoTo(1):()=>openLearningTopic(context,ref,topic,readingPage:s.resumePage)),
    ]));
  }
}
