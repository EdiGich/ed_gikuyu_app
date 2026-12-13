import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../learning/learning_links.dart';
import '../learning/learning_summary.dart';
import '../lessons/lesson_data.dart';
import '../lessons/study_content.dart';
import '../lessons/learner_content.dart';
import '../theme/app_theme.dart';
import '../models/practice.dart';
import 'practice_screen.dart';

String readingTitle(Lesson lesson) => lesson.title.replaceFirst(RegExp(r'^Text [A-G]:\s*'),'');

/// Curated entry points to existing narratives, not generated folktales.
class StoriesScreen extends ConsumerWidget {
  const StoriesScreen({super.key});
  @override Widget build(BuildContext context,WidgetRef ref)=>Scaffold(appBar:AppBar(title:const Text('Stories & cultural readings')),
    body:ref.watch(lessonBundleProvider).when(loading:()=>const Center(child:CircularProgressIndicator()),error:(_,__)=>Center(child:TextButton(onPressed:()=>ref.invalidate(lessonBundleProvider),child:const Text('Could not load readings. Retry'))),data:(bundle)=>ListView(padding:const EdgeInsets.all(16),children:[
      const Text('Read recorded Gĩkũyũ passages with their English meanings. Hide the translations to practise comprehension. These are excerpts, not newly written stories.'),const SizedBox(height:12),
      for(final id in 'ABCDEFG'.split('')) if(bundle.lesson(id)!=null) Card(child:ListTile(leading: Icon(Icons.auto_stories,color:AppColors.foreground(context, AppColors.green)),title:Text(readingTitle(bundle.lesson(id)!)),subtitle:const Text('Bilingual reader · practice'),trailing:const Icon(Icons.chevron_right),onTap:()=>Navigator.push(context,MaterialPageRoute<void>(builder:(_)=>_ReadingScreen(lesson:bundle.lesson(id)!))))),
    ])));
}

class _ReadingScreen extends ConsumerStatefulWidget {
  const _ReadingScreen({required this.lesson});
  final Lesson lesson;
  @override ConsumerState<_ReadingScreen> createState()=>_ReadingScreenState();
}
class _ReadingScreenState extends ConsumerState<_ReadingScreen> {
  bool _translations = true;
  final _revealed = <int>{};
  @override Widget build(BuildContext context) => Scaffold(appBar:AppBar(title:Text(readingTitle(widget.lesson))),body:ref.watch(studyContentProvider).when(
    loading:()=>const Center(child:CircularProgressIndicator()),error:(_,__)=>Center(child:TextButton(onPressed:()=>ref.invalidate(studyContentProvider),child:const Text('Retry loading reading'))),data:(study){
      final lesson=widget.lesson;
      final rows=[for(var slide=0;slide<lesson.slides.length;slide++) for(final card in study.cardsFor(lesson.id,slide)) if(card.kind=='example') (slide:slide,card:card)];
      final visible=learnerSlideIndexes(lesson);
      return Column(children:[
        SwitchListTile(title:const Text('Show English translations'),value:_translations,onChanged:(value)=>setState((){_translations=value;_revealed.clear();})),
        Expanded(child:ListView.builder(padding:const EdgeInsets.all(16),itemCount:rows.length+1,itemBuilder:(context,i){
          if(i==0)return Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
            Text('${rows.length} recorded excerpts · in source order'),
            const Text('Extracted passages may omit parts of the original narrative.'),
            if(visible.isNotEmpty) TextButton.icon(onPressed:()=>openLearningSource(context,ref,LearningSource(lesson.id,visible.first)),icon:const Icon(Icons.menu_book_outlined),label:const Text('Open full lesson')),
            if(study.questionsFor(lesson.id).isNotEmpty) FilledButton.icon(onPressed:()=>Navigator.push(context,MaterialPageRoute<void>(builder:(_)=>PracticeScreen(standalone:true,topicId:lesson.id,initialSource:PracticeSource.daily))),icon:const Icon(Icons.quiz_outlined),label:const Text('Practise this reading')),
          ]);
          final row=rows[i-1];
          return Card(child:Padding(padding:const EdgeInsets.all(16),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
            Text('EXCERPT $i',style:Theme.of(context).textTheme.labelMedium),const SizedBox(height:8),
            SelectableText(row.card.form,style:Theme.of(context).textTheme.titleLarge),
            if(_translations||_revealed.contains(i)) ...[const Divider(),SelectableText(row.card.meaning)]
            else TextButton(onPressed:()=>setState(()=>_revealed.add(i)),child:const Text('Reveal English')),
            TextButton(onPressed:()=>openLearningSource(context,ref,LearningSource(lesson.id,row.slide)),child:const Text('Open related lesson card')),
          ])));
        })),
      ]);
    }));
}
