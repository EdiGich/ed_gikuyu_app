import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../grammar_path/grammar_path_data.dart';
import '../lessons/lesson_data.dart';
import 'lesson_screen.dart';

/// Compatibility entry point for older callers; there is only one grammar renderer.
class SlideLessonScreen extends ConsumerWidget {
  const SlideLessonScreen({super.key, required this.lessonId});
  final String lessonId;

  @override
  Widget build(BuildContext context, WidgetRef ref) => ref.watch(grammarPathProvider).when(
    loading: () => const Scaffold(body: Center(child: CircularProgressIndicator())),
    error: (error, _) => Scaffold(appBar: AppBar(), body: Center(child: TextButton(
      onPressed: () => ref.invalidate(grammarPathProvider), child: const Text('Retry loading grammar')))),
    data: (chapters) {
      final canonicalId = lessonId.replaceFirst(RegExp(r'-part\d+$'), '');
      for (final chapter in chapters) {
        final nodes = flattenNodes(chapter.topics);
        final index = nodes.indexWhere((node) => node.id == canonicalId);
        if (index >= 0) return LessonScreen(chapter: chapter, nodes: nodes, index: index);
      }
      return Scaffold(appBar: AppBar(), body: const Center(child: Text('Grammar lesson not found.')));
    },
  );
}
