import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../learning/learning_links.dart';
import '../learning/learning_navigation.dart';
import '../learning/learning_providers.dart';
import '../learning/learning_summary.dart';
import '../models/practice.dart';
import '../providers.dart';
import '../theme/app_theme.dart';
import '../widgets/common.dart';
import 'practice_screen.dart';
import 'settings_screen.dart';
import 'games_screen.dart';
import 'backup_screen.dart';
import 'appearance_screen.dart';
import 'about_sources_screen.dart';

class ProgressScreen extends ConsumerWidget {
  const ProgressScreen({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state=ref.watch(learningSummaryProvider);
    return RefreshIndicator(onRefresh:() async { ref.invalidate(learningSummaryProvider); try { await ref.read(learningSummaryProvider.future); } catch (_) { /* the error state is displayed below */ } },child:ListView(
      physics:const AlwaysScrollableScrollPhysics(),padding:const EdgeInsets.fromLTRB(24,16,24,24),children:[
        const ScreenHeader(eyebrow:'Your growing roots',title:'Look how far you’ve come.',subtitle:'Your actual learning activity, saved on this device.'),
        state.when(loading:()=>const Center(child:CircularProgressIndicator()),error:(_,__)=>SurfaceCard(child:Column(children:[const Text('Could not load learning records.'),TextButton(onPressed:()=>ref.invalidate(learningSummaryProvider),child:const Text('Retry'))])),data:(s)=>_summary(context,ref,s)),
        const SizedBox(height:16),const GameRewardsCard(),
        const SizedBox(height:16),Text('Saved learning notes',style:Theme.of(context).textTheme.titleLarge),
        ref.watch(savedNotesProvider).when(loading:()=>const LinearProgressIndicator(),error:(_,__)=>const Text('Could not read saved notes.'),data:(notes)=>notes.isEmpty?const Padding(padding:EdgeInsets.symmetric(vertical:12),child:Text('Save explanations from Mũrutani to revisit here offline.')):Column(children:[
          for(final note in notes) ExpansionTile(title:Text(note.userPrompt,maxLines:2,overflow:TextOverflow.ellipsis),subtitle:Text('${note.createdAt.toLocal().day}/${note.createdAt.toLocal().month}/${note.createdAt.toLocal().year}'),children:[Padding(padding:const EdgeInsets.all(16),child:SelectableText(note.aiCorrection))]),
        ])),
        const SizedBox(height:18),
        SurfaceCard(onTap:()=>Navigator.push(context,MaterialPageRoute<void>(builder:(_)=>const AppearanceScreen())),child:const ListTile(contentPadding:EdgeInsets.zero,leading:Icon(Icons.brightness_6_outlined),title:Text('Appearance'),subtitle:Text('Light, dark or device theme'),trailing:Icon(Icons.chevron_right))),
        const SizedBox(height:12),
        SurfaceCard(onTap:()=>Navigator.push(context,MaterialPageRoute<void>(builder:(_)=>const BackupScreen())),child: Row(children:[Icon(Icons.save_alt,color:AppColors.adapt(context, AppColors.muted)),SizedBox(width:12),Expanded(child:Text('Learning backup & restore\nSave your local progress, vocabulary, games and notes.')),Icon(Icons.chevron_right)])),
        const SizedBox(height:12),SurfaceCard(onTap:()=>Navigator.push(context,MaterialPageRoute<void>(builder:(_)=>const SettingsScreen())),child: Row(children:[Icon(Icons.settings_outlined,color:AppColors.adapt(context, AppColors.muted)),SizedBox(width:12),Expanded(child:Text('AI Tutor settings\nPersonal Gemini API key')),Icon(Icons.chevron_right)])),
        const SizedBox(height:12), SurfaceCard(onTap:()=>Navigator.push(context,MaterialPageRoute<void>(builder:(_)=>const AboutSourcesScreen())),child:const ListTile(contentPadding:EdgeInsets.zero,leading:Icon(Icons.info_outline),title:Text('About & sources'),subtitle:Text('Project repository and material credits'),trailing:Icon(Icons.chevron_right))),
      ]));
  }
  Widget _summary(BuildContext context,WidgetRef ref,LearningSummary s)=>Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
    SurfaceCard(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[const Eyebrow('Curriculum completion'),const SizedBox(height:8),Text('${s.learnedTopics} / ${s.totalTopics}',style:Theme.of(context).textTheme.headlineMedium),const Text('Topics marked learned (not a mastery score).'),const SizedBox(height:12),AppProgressBar(s.completion,color:AppColors.green)])),
    const SizedBox(height:12),
    Row(children:[Expanded(child:_Stat('${s.completedSessions}','Completed practice')),const SizedBox(width:8),Expanded(child:_Stat('${s.answered}','Answers recorded')),const SizedBox(width:8),Expanded(child:_Stat(s.accuracy==null?'—':'${(s.accuracy!*100).round()}%','Practice accuracy'))]),
    const SizedBox(height:8),Row(children:[Expanded(child:_Stat('${s.todayAnswers}','Answers today')),const SizedBox(width:8),Expanded(child:_Stat('${s.tutorTurns}','Retained tutor turns')),const SizedBox(width:8),Expanded(child:_Stat('${s.savedNotes}','Saved notes'))]),
    const SizedBox(height:20),Text('Activity · last 7 days',style:Theme.of(context).textTheme.titleLarge),const SizedBox(height:10),
    SurfaceCard(child:Column(children:[Row(mainAxisAlignment:MainAxisAlignment.spaceBetween,children:[for(final day in s.week) Expanded(child:Column(children:[
      Icon(s.activeDays.contains(day)?Icons.check_circle:Icons.radio_button_unchecked,color:s.activeDays.contains(day)?AppColors.foreground(context, AppColors.green):AppColors.adapt(context, AppColors.muted)),const SizedBox(height:4),Text(day.substring(8),style:const TextStyle(fontSize:12)),
    ]))]),const SizedBox(height:10),Text('${s.week.where(s.activeDays.contains).length}/7 active days · recorded reading, practice or retained tutor activity',style: TextStyle(color:AppColors.adapt(context, AppColors.muted),fontSize:12))])),
    const SizedBox(height:16),SurfaceCard(color:AppColors.greenTint,child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text('${s.due} questions due for revision',style:Theme.of(context).textTheme.titleLarge),const Text('Review previously answered questions according to their saved schedule.'),const SizedBox(height:8),FilledButton.icon(onPressed:s.due==0?null:()=>Navigator.push(context,MaterialPageRoute<void>(builder:(_)=>const PracticeScreen(standalone:true,initialSource:PracticeSource.review))),icon:const Icon(Icons.history),label:const Text('Start due revision'))])),
    const SizedBox(height:20),Text('Topics to revisit',style:Theme.of(context).textTheme.titleLarge),const SizedBox(height:6),const Text('Based on the latest answer to each source-linked question, not on estimated mastery.'),
    if(s.reviews.isEmpty) const Padding(padding:EdgeInsets.symmetric(vertical:12),child:Text('No outstanding source-linked mistakes recorded yet.')),
    for(final review in s.reviews) Padding(padding:const EdgeInsets.only(top:10),child:SurfaceCard(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
      Text('${review.topic.node.id} · ${review.topic.node.title}',style:const TextStyle(fontWeight:FontWeight.bold,fontSize:16)),Text('${review.missed} of ${review.attempted} distinct questions missed on latest attempt'),const SizedBox(height:8),
      Text('Recent mistake: ${review.example.prompt}',maxLines:3,overflow:TextOverflow.ellipsis,style: TextStyle(color:AppColors.adapt(context, AppColors.muted))),
      Wrap(spacing:4,children:[TextButton.icon(onPressed:()=>openLearningTopic(context,ref,review.topic),icon:const Icon(Icons.menu_book_outlined),label:const Text('Read lesson')),
        if(review.localCount>0) TextButton.icon(onPressed:()=>Navigator.push(context,MaterialPageRoute<void>(builder:(_)=>PracticeScreen(standalone:true,topicId:review.topic.node.id,initialSource:PracticeSource.mistakes))),icon:const Icon(Icons.bolt),label:const Text('Retry mistakes')),
        TextButton.icon(onPressed:()=>askTutor(context,ref,mistakeTutorQuestion(review.example, review.exampleSource)),icon:const Icon(Icons.auto_awesome_outlined),label:const Text('Ask tutor')),
      ]),
    ]))),
    if(s.unattributed>0) Padding(padding:const EdgeInsets.only(top:8),child:Text('${s.unattributed} answers have no unambiguous current grammar source; included in total accuracy, excluded from topic recommendations.',style: TextStyle(color:AppColors.adapt(context, AppColors.muted),fontSize:12))),
    for(final warning in s.warnings) Padding(padding:const EdgeInsets.only(top:8),child:Text(warning,style: TextStyle(color:AppColors.foreground(context, AppColors.terracotta)))),
  ]);
}
class _Stat extends StatelessWidget {
  const _Stat(this.value,this.label);final String value,label;
  @override Widget build(BuildContext context)=>SurfaceCard(padding:const EdgeInsets.all(12),radius:16,child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text(value,style: TextStyle(fontSize:23,fontWeight:FontWeight.bold,color:AppColors.foreground(context, AppColors.terracotta))),Text(label,style: TextStyle(fontSize:12,color:AppColors.adapt(context, AppColors.muted)))]));
}
