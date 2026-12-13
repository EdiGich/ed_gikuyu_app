import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../grammar_path/grammar_path_data.dart';
import '../lessons/lesson_data.dart';
import 'lesson_screen.dart';
import '../theme/app_theme.dart';
import '../widgets/common.dart';

void openLesson(BuildContext context, WidgetRef ref, PathChapter chapter, PathNode node) {
  final bundle = ref.read(lessonBundleProvider).value;
  if (bundle == null) return;
  final order = flattenNodes(chapter.topics).where((n) => bundle.has(n.id)).toList();
  final i = order.indexWhere((n) => n.id == node.id);
  if (i < 0) return;
  Navigator.push(context, MaterialPageRoute(builder: (_) => LessonScreen(chapter: chapter, nodes: order, index: i)));
}

/// All topics and subtopics of one chapter, as an expandable list with tick-off items.
class ChapterScreen extends ConsumerWidget {
  const ChapterScreen({super.key, required this.chapter});
  final PathChapter chapter;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final done = ref.watch(grammarProgressProvider);
    final notifier = ref.read(grammarProgressProvider.notifier);
    final lessonState = ref.watch(lessonBundleProvider);
    final count = chapter.doneCount(done);
    final total = chapter.leaves.length;
    final complete = chapter.isComplete(done);
    final t = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColors.bg, elevation: 0, scrolledUnderElevation: 0,
        foregroundColor: AppColors.ink,
      ),
      body: ListView(padding: const EdgeInsets.fromLTRB(24, 0, 24, 32), children: [
        Row(children: [
          Container(
            width: 52, height: 52,
            decoration: BoxDecoration(
              color: complete ? AppColors.green : AppColors.terracotta, shape: BoxShape.circle),
            child: Icon(complete ? Icons.check_rounded : chapterIcon(chapter.icon), color: Colors.white),
          ),
          const SizedBox(width: 14),
          Expanded(child: Eyebrow('Stage ${chapter.number} · ${chapter.level}')),
        ]),
        const SizedBox(height: 14),
        Text(chapter.friendlyTitle, style: t.headlineMedium),
        const SizedBox(height: 6),
        Text(chapter.blurb, style: const TextStyle(color: AppColors.muted, fontSize: 14.5, height: 1.4)),
        const SizedBox(height: 4),
        Text('Grammar chapter ${chapter.number}: ${chapter.title}',
            style: const TextStyle(color: AppColors.muted, fontSize: 12.5)),
        const SizedBox(height: 18),
        const KenteStripe(),
        const SizedBox(height: 18),
        SurfaceCard(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
              const Eyebrow('Your progress'),
              Text('$count of $total learned', style: const TextStyle(color: AppColors.muted, fontSize: 13)),
            ]),
            const SizedBox(height: 12),
            AppProgressBar(chapter.progress(done), color: complete ? AppColors.green : AppColors.terracotta),
            const SizedBox(height: 6),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                onPressed: lessonState.value == null ? null : () => notifier.setMany(chapter.leaves.map((l) => l.id), !complete),
                child: Text(complete ? 'Clear all' : 'Mark all as learned'),
              ),
            ),
          ]),
        ),
        const SizedBox(height: 20),
        Text('Topics', style: t.titleLarge),
        if (lessonState.isLoading) const LinearProgressIndicator(),
        if (lessonState.hasError) TextButton(onPressed: () => ref.invalidate(lessonBundleProvider), child: const Text('Could not load offline lessons. Retry')),
        const SizedBox(height: 12),
        for (var i = 0; i < chapter.topics.length; i++)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: _TopicCard(chapter: chapter, node: chapter.topics[i], startOpen: i == 0),
          ),
      ]),
    );
  }
}

class _TopicCard extends ConsumerWidget {
  const _TopicCard({required this.chapter, required this.node, required this.startOpen});
  final PathChapter chapter;
  final PathNode node;
  final bool startOpen;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final done = ref.watch(grammarProgressProvider);
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.line),
      ),
      clipBehavior: Clip.antiAlias,
      child: node.isLeaf
          ? _LeafRow(chapter: chapter, node: node, depth: 0, done: done)
          : _BranchTile(chapter: chapter, node: node, depth: 0, startOpen: startOpen, done: done),
    );
  }
}

class _BranchTile extends ConsumerWidget {
  const _BranchTile({required this.chapter, required this.node, required this.depth, required this.done, this.startOpen = false});
  final PathChapter chapter;
  final PathNode node;
  final int depth;
  final bool startOpen;
  final Set<String> done;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final hasOverview = ref.watch(lessonBundleProvider).value?.has(node.id) ?? false;
    final leaves = node.leaves;
    final count = leaves.where((l) => done.contains(l.id)).length;
    final all = count == leaves.length;
    return Theme(
      data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
      child: ExpansionTile(
        initiallyExpanded: startOpen,
        tilePadding: EdgeInsets.only(left: 16 + depth * 14.0, right: 12),
        childrenPadding: EdgeInsets.zero,
        shape: const Border(),
        collapsedShape: const Border(),
        iconColor: AppColors.muted,
        collapsedIconColor: AppColors.muted,
        title: Row(children: [
          _IdChip(node.id, highlight: all),
          const SizedBox(width: 10),
          Expanded(
            child: Text(node.title,
                style: TextStyle(
                    fontWeight: depth == 0 ? FontWeight.w700 : FontWeight.w600,
                    fontSize: depth == 0 ? 16 : 15, height: 1.35)),
          ),
        ]),
        subtitle: Padding(
          padding: const EdgeInsets.only(left: 2, top: 2),
          child: Text('$count of ${leaves.length} learned',
              style: TextStyle(fontSize: 12.5, color: all ? AppColors.green : AppColors.muted)),
        ),
        children: [
          if (hasOverview)
            InkWell(
              onTap: () => openLesson(context, ref, chapter, node),
              child: Padding(
                padding: EdgeInsets.fromLTRB(16 + (depth + 1) * 14.0, 10, 14, 10),
                child: const Row(children: [
                  Icon(Icons.play_circle_outline, color: AppColors.terracotta, size: 22),
                  SizedBox(width: 10),
                  Expanded(child: Text('Read the overview', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: AppColors.terracotta))),
                  Icon(Icons.chevron_right, color: AppColors.muted),
                ]),
              ),
            ),
          for (final c in node.children)
            c.isLeaf
                ? _LeafRow(chapter: chapter, node: c, depth: depth + 1, done: done)
                : _BranchTile(chapter: chapter, node: c, depth: depth + 1, done: done),
          const SizedBox(height: 6),
        ],
      ),
    );
  }
}

class _LeafRow extends ConsumerWidget {
  const _LeafRow({required this.chapter, required this.node, required this.depth, required this.done});
  final PathChapter chapter;
  final PathNode node;
  final int depth;
  final Set<String> done;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDone = done.contains(node.id);
    final hasLesson = ref.watch(lessonBundleProvider).value?.has(node.id) ?? false;
    final notifier = ref.read(grammarProgressProvider.notifier);
    return InkWell(
      // Never mark a missing or still-loading lesson as learned by opening it.
      onTap: hasLesson ? () => openLesson(context, ref, chapter, node) : null,
      child: Padding(
        padding: EdgeInsets.fromLTRB(16 + depth * 14.0, 4, 4, 4),
        child: Row(children: [
          _IdChip(node.id, highlight: isDone),
          const SizedBox(width: 10),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Text(node.title,
                  style: TextStyle(
                      fontSize: 15, height: 1.35,
                      color: isDone ? AppColors.muted : AppColors.ink,
                      decoration: isDone ? TextDecoration.lineThrough : null)),
            ),
          ),
          if (hasLesson) const Icon(Icons.slideshow_outlined, size: 18, color: AppColors.muted),
          IconButton(
            tooltip: isDone ? 'Mark as not learned' : 'Mark as learned',
            onPressed: hasLesson ? () => notifier.toggle(node.id) : null,
            icon: Icon(isDone ? Icons.check_circle : Icons.radio_button_unchecked,
                color: isDone ? AppColors.green : AppColors.line, size: 24),
          ),
        ]),
      ),
    );
  }
}

class _IdChip extends StatelessWidget {
  const _IdChip(this.id, {required this.highlight});
  final String id;
  final bool highlight;
  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
        decoration: BoxDecoration(
          color: highlight ? AppColors.greenTint : AppColors.bg,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Text(id,
            style: TextStyle(
                fontSize: 11.5, fontWeight: FontWeight.w700,
                color: highlight ? AppColors.green : AppColors.muted)),
      );
}
