import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../screens/lesson_screen.dart';
import 'learner_path.dart';
import 'learning_summary.dart';

Future<void> openLearningTopic(BuildContext context, WidgetRef ref, LearningTopic topic, {int? readingPage}) =>
    openLesson(context, topic.node.id, page: readingPage);

/// Practice questions, bookmarks, readings and tutor citations still point at
/// grammar slides. Open the curriculum lesson that teaches that material.
Future<void> openLearningSource(BuildContext context, WidgetRef ref, LearningSource source) async {
  LearnerPath? path;
  try {
    path = await ref.read(learnerPathProvider.future);
  } catch (_) {
    path = null;
  }
  if (!context.mounted) return;
  final lessonId = path?.lessonForSource(source.lessonId, source.slideIndex);
  if (lessonId == null) {
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('This example is not part of a lesson yet.')));
    return;
  }
  await openLesson(context, lessonId);
}
