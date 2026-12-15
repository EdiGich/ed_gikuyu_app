import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../grammar_path/grammar_path_data.dart';
import '../lessons/lesson_data.dart';
import '../lessons/learner_content.dart';
import 'games_screen.dart';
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
class ChapterScreen extends ConsumerStatefulWidget {
  const ChapterScreen({super.key, required this.chapter});
  final PathChapter chapter;

  @override
  ConsumerState<ChapterScreen> createState() => _ChapterScreenState();
}

class _ChapterScreenState extends ConsumerState<ChapterScreen> {
  bool _journey = true;
  PathChapter get chapter => widget.chapter;
  @override
  Widget build(BuildContext context) {
    final done = ref.watch(grammarProgressProvider);
    final notifier = ref.read(grammarProgressProvider.notifier);
    final lessonState = ref.watch(lessonBundleProvider);
    final count = chapter.doneCount(done);
    final total = chapter.leaves.length;
    final complete = chapter.isComplete(done);
    final t = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColors.adapt(context, AppColors.bg), elevation: 0, scrolledUnderElevation: 0,
        foregroundColor: AppColors.adapt(context, AppColors.ink),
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
        Text(chapter.blurb, style:  TextStyle(color: AppColors.adapt(context, AppColors.muted), fontSize: 14.5, height: 1.4)),
        const SizedBox(height: 18),
        const KenteStripe(),
        const SizedBox(height: 18),
        SurfaceCard(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
              const Eyebrow('Your progress'),
              Text('$count of $total learned', style:  TextStyle(color: AppColors.adapt(context, AppColors.muted), fontSize: 13)),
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
        SegmentedButton<bool>(segments: const [ButtonSegment(value: true, label: Text('Journey'), icon: Icon(Icons.route)), ButtonSegment(value: false, label: Text('Topics'), icon: Icon(Icons.list))], selected: {_journey}, onSelectionChanged: (v) => setState(() => _journey = v.first)),
        const SizedBox(height: 12),
        if (lessonState.isLoading) const LinearProgressIndicator(),
        if (lessonState.hasError) TextButton(onPressed: () => ref.invalidate(lessonBundleProvider), child: const Text('Could not load offline lessons. Retry')),
        const SizedBox(height: 12),
        if (_journey) ...[
          _TopicJourney(chapter: chapter, done: done),
          FilledButton.icon(onPressed: () => Navigator.push(context, MaterialPageRoute<void>(builder: (_) => GamesScreen(topicIds: chapter.topics.expand((n) => flattenNodes([n])).map((n) => n.id).toSet()))), icon: const Icon(Icons.emoji_events_outlined), label: const Text('Stage challenge')),
        ] else for (var i = 0; i < chapter.topics.length; i++)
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
        color: AppColors.adapt(context, AppColors.surface),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.adapt(context, AppColors.line)),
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
    final lesson = ref.watch(lessonBundleProvider).value?.lesson(node.id);
    final hasOverview = lesson != null && learnerSlideIndexes(lesson).isNotEmpty;
    final leaves = node.leaves;
    final count = leaves.where((l) => done.contains(l.id)).length;
    final all = count == leaves.length;
    return Theme(
      data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
      child: ExpansionTile(
        initiallyExpanded: startOpen,
        tilePadding: EdgeInsets.only(left: 16 + depth.clamp(0, 3).toDouble() * 10.0, right: 12),
        childrenPadding: EdgeInsets.zero,
        shape: const Border(),
        collapsedShape: const Border(),
        iconColor: AppColors.adapt(context, AppColors.muted),
        collapsedIconColor: AppColors.adapt(context, AppColors.muted),
        title: Row(children: [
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
              style: TextStyle(fontSize: 12.5, color: all ? AppColors.foreground(context, AppColors.green) : AppColors.adapt(context, AppColors.muted))),
        ),
        children: [
          if (hasOverview)
            InkWell(
              onTap: () => openLesson(context, ref, chapter, node),
              child: Padding(
                padding: EdgeInsets.fromLTRB(16 + (depth + 1).clamp(0, 3).toDouble() * 10.0, 10, 14, 10),
                child:  Row(children: [
                  Icon(Icons.play_circle_outline, color: AppColors.foreground(context, AppColors.terracotta), size: 22),
                  SizedBox(width: 10),
                  Expanded(child: Text('Read the overview', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: AppColors.foreground(context, AppColors.terracotta)))),
                  Icon(Icons.chevron_right, color: AppColors.adapt(context, AppColors.muted)),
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
        padding: EdgeInsets.fromLTRB(16 + depth.clamp(0, 3).toDouble() * 10.0, 4, 4, 4),
        child: Row(children: [
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Text(node.title,
                  style: TextStyle(
                      fontSize: 15, height: 1.35,
                      color: isDone ? AppColors.adapt(context, AppColors.muted) : AppColors.adapt(context, AppColors.ink),
                      fontWeight: FontWeight.w500)),
            ),
          ),
          IconButton(
            tooltip: isDone ? 'Mark as not learned' : 'Mark as learned',
            onPressed: hasLesson ? () => notifier.toggle(node.id) : null,
            icon: Icon(isDone ? Icons.check_circle : Icons.radio_button_unchecked,
                color: isDone ? AppColors.foreground(context, AppColors.green) : AppColors.adapt(context, AppColors.line), size: 24),
          ),
        ]),
      ),
    );
  }
}

class _TopicJourney extends ConsumerWidget {
  const _TopicJourney({required this.chapter, required this.done});
  final PathChapter chapter;
  final Set<String> done;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bundle = ref.watch(lessonBundleProvider).valueOrNull;
    final nodes = chapter.leaves;
    final current = nodes.indexWhere((n) => !done.contains(n.id));
    return Column(children: [
      for (var i = 0; i < nodes.length; i++) ...[
        if (i > 0) Container(width: 3, height: 16, color: AppColors.adapt(context, AppColors.line)),
        Row(children: [
          if (i.isOdd) const Spacer(),
          Expanded(flex: 5, child: InkWell(
            borderRadius: BorderRadius.circular(20),
            onTap: bundle == null ? null : () => openLesson(context, ref, chapter, nodes[i]),
            child: Padding(padding: const EdgeInsets.symmetric(vertical: 5), child: Column(children: [
              Container(width: 70, height: 70, decoration: BoxDecoration(shape: BoxShape.circle,
                color: done.contains(nodes[i].id) ? AppColors.green : i == current ? AppColors.terracotta : AppColors.adapt(context, AppColors.greenTint),
                border: Border.all(color: i == current ? AppColors.gold : AppColors.green, width: i == current ? 3 : 1),
                boxShadow: const [BoxShadow(color: Color(0x22000000), offset: Offset(0, 4), blurRadius: 3)]),
                child: Icon(done.contains(nodes[i].id) ? Icons.check : i == current ? Icons.play_arrow : Icons.menu_book_outlined,
                  color: done.contains(nodes[i].id) || i == current ? Colors.white : AppColors.foreground(context, AppColors.green), size: 30)),
              const SizedBox(height: 7), Text(nodes[i].title, textAlign: TextAlign.center),
              if (i == current)  Text('Up next', style: TextStyle(color: AppColors.foreground(context, AppColors.terracotta), fontWeight: FontWeight.bold)),
            ])),
          )),
          if (i.isEven) const Spacer(),
        ]),
      ],
      const SizedBox(height: 16),
    ]);
  }
}
