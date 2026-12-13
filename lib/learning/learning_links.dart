import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../grammar_path/grammar_path_data.dart';
import '../lessons/lesson_data.dart';
import '../screens/lesson_screen.dart';
import 'learning_summary.dart';

Future<void> openLearningTopic(BuildContext context, WidgetRef ref, LearningTopic topic, {int? readingPage}) async {
  final bundle = ref.read(lessonBundleProvider).valueOrNull;
  if (bundle == null) return;
  final nodes = flattenNodes(topic.chapter.topics).where((n) => bundle.has(n.id)).toList();
  final index = nodes.indexWhere((n) => n.id == topic.node.id);
  if (index < 0) return;
  final length = bundle.lesson(topic.node.id)!.slides.length;
  final slide = readingPage != null && readingPage >= 1 && readingPage <= length ? readingPage - 1 : null;
  await Navigator.push(context, MaterialPageRoute<void>(builder: (_) => LessonScreen(
    chapter:topic.chapter,nodes:nodes,index:index,initialSlide:slide)));
}

Future<void> openLearningSource(BuildContext context, WidgetRef ref, LearningSource source) async {
  final bundle = ref.read(lessonBundleProvider).valueOrNull;
  final lesson = bundle?.lesson(source.lessonId);
  if (lesson == null || source.slideIndex < 0 || source.slideIndex >= lesson.slides.length) return;
  final node = PathNode(id:lesson.id,title:lesson.title,children:const []);
  final chapter = PathChapter(id:'reference',number:0,title:'Grammar reference',friendlyTitle:'Grammar reference',blurb:'',level:'',icon:'menu_book',topics:[node]);
  await Navigator.push(context, MaterialPageRoute<void>(builder: (_) => LessonScreen(
    chapter:chapter,nodes:[node],index:0,initialSlide:source.slideIndex,referenceMode:true)));
}
