import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../knowledge/knowledge_index.dart';
import '../knowledge/personal_library.dart';
import '../learning/learning_links.dart';
import '../learning/learning_summary.dart';
import '../lessons/lesson_data.dart';
import '../theme/app_theme.dart';
import '../widgets/common.dart';
import 'vocabulary_review_screen.dart';

class LibraryScreen extends ConsumerStatefulWidget {
  const LibraryScreen({super.key});
  @override ConsumerState<LibraryScreen> createState()=>_LibraryScreenState();
}
class _LibraryScreenState extends ConsumerState<LibraryScreen> {
  String _query=''; int _tab=0; bool _busy=false;
  final _revealed=<String>{};
  Future<void> _write(Future<void> Function(LibraryStore) action) async {
    if(_busy)return;
    setState(()=>_busy=true);
    try {await action(ref.read(libraryStoreProvider)); if(mounted)ref.invalidate(personalLibraryProvider);}
    catch(_){if(mounted)ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('Could not save your library. Try again.')));}
    finally{if(mounted)setState(()=>_busy=false);}
  }
  @override Widget build(BuildContext context) {
    final knowledge=ref.watch(knowledgeProvider);final personal=ref.watch(personalLibraryProvider);
    return Scaffold(appBar:AppBar(title:const Text('Offline language library')),body:Column(children:[
      Padding(padding:const EdgeInsets.fromLTRB(16,8,16,8),child:TextField(onChanged:(v)=>setState(()=>_query=v),decoration:const InputDecoration(prefixIcon:Icon(Icons.search),hintText:'Search Gĩkũyũ or English'))),
      SingleChildScrollView(scrollDirection:Axis.horizontal,padding:const EdgeInsets.symmetric(horizontal:16),child:Row(children:[for(var i=0;i<5;i++)Padding(padding:const EdgeInsets.only(right:6),child:ChoiceChip(label:Text(['Words','Examples','Saved','Review','Bookmarks'][i]),selected:_tab==i,onSelected:(_)=>setState((){_tab=i;_revealed.clear();}))) ])),
      const SizedBox(height:6),
      Expanded(child:knowledge.when(loading:()=>const Center(child:CircularProgressIndicator()),error:(_,__)=>Center(child:TextButton(onPressed:()=>ref.invalidate(knowledgeProvider),child:const Text('Could not load language data. Retry'))),data:(index)=>personal.when(loading:()=>const Center(child:CircularProgressIndicator()),error:(_,__)=>Center(child:TextButton(onPressed:()=>ref.invalidate(personalLibraryProvider),child:const Text('Could not open saved library. Retry'))),data:(library)=>_body(index,library)))),
    ]));
  }
  Widget _body(KnowledgeIndex index,PersonalLibrary library) {
    if(_tab==4)return _bookmarks(library);
    final now=DateTime.now();
    final query=searchKey(_query);
    final found=_tab<2?index.search(_query,examples:_tab==1):index.entries.where((e)=>library.words.containsKey(e.id)&&(_tab!=3||library.words[e.id]!.isDue(now))&&(query.isEmpty||searchKey(e.card.form).contains(query)||searchKey(e.card.meaning).contains(query))).toList();
    if(_tab==3)found.sort((a,b)=>library.words[a.id]!.due.compareTo(library.words[b.id]!.due));
    return Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
      Padding(padding:const EdgeInsets.fromLTRB(16,6,16,8),child:Text(_tab==3?'${found.length} due · Recall the meaning, then reveal it.':'${found.length} results · Source-recorded forms; not a complete dictionary.',style: TextStyle(color:AppColors.adapt(context, AppColors.muted)))),
      if(_tab==3 && found.isNotEmpty) Padding(padding:const EdgeInsets.fromLTRB(16,0,16,8),child:FilledButton.icon(onPressed:()=>Navigator.push(context,MaterialPageRoute<void>(builder:(_)=>const VocabularyReviewScreen())),icon:const Icon(Icons.style_outlined),label:const Text('Start guided review'))),
      Expanded(child:found.isEmpty?Center(child:Padding(padding:const EdgeInsets.all(24),child:Text(_tab==3?'No saved vocabulary due. Save words to start reviewing.':_tab==2?'Save a word or phrase using the bookmark icon.':'No matching entries. Try another spelling.'))):ListView.separated(padding:const EdgeInsets.fromLTRB(16,0,16,24),itemCount:found.length,separatorBuilder:(_,__)=>const SizedBox(height:8),itemBuilder:(_,i)=>_entry(found[i],library))),
    ]);
  }
  Widget _entry(KnowledgeEntry e,PersonalLibrary library) {
    final saved=library.words.containsKey(e.id);final reveal=_tab!=3||_revealed.contains(e.id);
    return SurfaceCard(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
      Row(crossAxisAlignment:CrossAxisAlignment.start,children:[Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Eyebrow(e.label,color:AppColors.green),const SizedBox(height:6),Text(e.card.form,style:Theme.of(context).textTheme.titleLarge)])),IconButton(tooltip:saved?'Remove from saved words':'Save for review',onPressed:_busy?null:()=>_write((s)=>s.toggleWord(e.id)),icon:Icon(saved?Icons.bookmark:Icons.bookmark_outline,color:AppColors.foreground(context, AppColors.green)))]),
      if(reveal)...[Text(e.card.meaning),if(e.card.prefix!=null)Text('Prefix: ${e.card.prefix}'),const SizedBox(height:8)],
      if(_tab==3) ...[if(!reveal)OutlinedButton(onPressed:()=>setState(()=>_revealed.add(e.id)),child:const Text('Reveal meaning')) else Wrap(spacing:8,children:[OutlinedButton(onPressed:_busy?null:()=>_write((s)=>s.grade(e.id,false)),child:const Text('Again tomorrow')),FilledButton(onPressed:_busy?null:()=>_write((s)=>s.grade(e.id,true)),child:const Text('Remembered'))])]
      else TextButton.icon(onPressed:()=>openLearningSource(context,ref,LearningSource(e.lessonId,e.slideIndex)),icon:const Icon(Icons.menu_book_outlined),label:const Text('Open lesson')),
    ]));
  }
  Widget _bookmarks(PersonalLibrary library) {
    final bundle=ref.watch(lessonBundleProvider).valueOrNull;
    final items=<({String id,Lesson lesson,int slide})>[];
    for(final id in library.bookmarks){final colon=id.lastIndexOf(':');if(colon<0)continue;final l=bundle?.lesson(id.substring(0,colon));final slide=int.tryParse(id.substring(colon+1));if(l!=null&&slide!=null&&slide>=0&&slide<l.slides.length&&searchKey(l.title).contains(searchKey(_query)))items.add((id:id,lesson:l,slide:slide));}
    if(items.isEmpty)return const Center(child:Padding(padding:EdgeInsets.all(24),child:Text('No matching bookmarks. Bookmark a learning card to return to it.')));
    return ListView.builder(padding:const EdgeInsets.all(16),itemCount:items.length,itemBuilder:(_,i){final item=items[i];return ListTile(leading: Icon(Icons.bookmark,color:AppColors.foreground(context, AppColors.green)),title:Text(item.lesson.title),subtitle:const Text('Saved learning card'),onTap:()=>openLearningSource(context,ref,LearningSource(item.lesson.id,item.slide)),trailing:IconButton(tooltip:'Remove bookmark',onPressed:_busy?null:()=>_write((s)=>s.toggleBookmark(item.id)),icon:const Icon(Icons.delete_outline)));});
  }
}
