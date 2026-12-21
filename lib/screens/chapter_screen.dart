import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../grammar_path/grammar_path_data.dart';
import '../learning/learner_path.dart';
import '../lessons/reading_position.dart';
import '../theme/app_theme.dart';
import '../widgets/common.dart';
import 'games_screen.dart';
import 'lesson_screen.dart';

/// One unit of the learning path: its lessons in order, with progress.
class ChapterScreen extends ConsumerWidget {
  const ChapterScreen({super.key, required this.chapter});
  final PathChapter chapter;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final done = ref.watch(grammarProgressProvider);
    final path = ref.watch(learnerPathProvider);
    final reading = ref.watch(readingSnapshotProvider).valueOrNull;
    final unit = path.valueOrNull?.units.where((u) => u.id == chapter.id).firstOrNull;
    final count = chapter.doneCount(done);
    final total = chapter.leaves.length;
    final complete = chapter.isComplete(done);
    final t = Theme.of(context).textTheme;
    final firstOpen = unit?.lessons.indexWhere((l) => !done.contains(l.id)) ?? -1;
    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColors.adapt(context, AppColors.bg), elevation: 0, scrolledUnderElevation: 0,
        foregroundColor: AppColors.adapt(context, AppColors.ink),
      ),
      body: ListView(padding: const EdgeInsets.fromLTRB(24, 0, 24, 32), children: [
        Row(children: [
          Container(
            width: 52, height: 52,
            decoration: BoxDecoration(color: complete ? AppColors.green : AppColors.terracotta, shape: BoxShape.circle),
            child: Icon(complete ? Icons.check_rounded : chapterIcon(chapter.icon), color: Colors.white),
          ),
          const SizedBox(width: 14),
          Expanded(child: Eyebrow('Unit ${chapter.number} · ${chapter.level}')),
        ]),
        const SizedBox(height: 14),
        Text(chapter.friendlyTitle, style: t.headlineMedium),
        if (chapter.title.isNotEmpty) Text(chapter.title, style: t.titleMedium?.copyWith(color: AppColors.foreground(context, AppColors.green))),
        const SizedBox(height: 6),
        Text(chapter.blurb, style: TextStyle(color: AppColors.adapt(context, AppColors.muted), fontSize: 14.5, height: 1.4)),
        const SizedBox(height: 18),
        const KenteStripe(),
        const SizedBox(height: 18),
        SurfaceCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Wrap(alignment: WrapAlignment.spaceBetween, spacing: 12, runSpacing: 4, children: [
            const Eyebrow('Your progress'),
            Text('$count of $total lessons', style: TextStyle(color: AppColors.adapt(context, AppColors.muted), fontSize: 13)),
          ]),
          const SizedBox(height: 12),
          AppProgressBar(chapter.progress(done), color: complete ? AppColors.green : AppColors.terracotta),
        ])),
        const SizedBox(height: 20),
        if (path.isLoading) const LinearProgressIndicator(),
        if (path.hasError) TextButton(onPressed: () => ref.invalidate(learnerPathProvider), child: const Text('Could not load lessons. Retry')),
        if (unit != null) for (var i = 0; i < unit.lessons.length; i++)
          Padding(padding: const EdgeInsets.only(bottom: 10), child: _LessonTile(
            number: i + 1,
            lesson: unit.lessons[i],
            learned: done.contains(unit.lessons[i].id),
            current: i == firstOpen,
            onTap: () => openLesson(context, unit.lessons[i].id, page: reading?.positions[unit.lessons[i].id]),
          )),
        if (unit != null && unit.sources.isNotEmpty) ...[
          const SizedBox(height: 8),
          FilledButton.icon(
            onPressed: () => Navigator.push(context, MaterialPageRoute<void>(builder: (_) => GamesScreen(topicIds: unit.sources))),
            icon: const Icon(Icons.sports_esports_outlined), label: const Text('Play this unit’s games')),
        ],
      ]),
    );
  }
}

class _LessonTile extends StatelessWidget {
  const _LessonTile({required this.number, required this.lesson, required this.learned, required this.current, required this.onTap});
  final int number;
  final LearnerLesson lesson;
  final bool learned, current;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final accent = learned ? AppColors.green : current ? AppColors.terracotta : AppColors.muted;
    return SurfaceCard(
      onTap: onTap,
      border: current ? AppColors.terracotta : null,
      padding: const EdgeInsets.all(14),
      child: Row(children: [
        CircleAvatar(
          radius: 18,
          backgroundColor: AppColors.adapt(context, learned ? AppColors.greenTint : AppColors.bg),
          child: learned
              ? Icon(Icons.check_rounded, size: 20, color: AppColors.foreground(context, AppColors.green))
              : Text('$number', style: TextStyle(fontWeight: FontWeight.w800, color: AppColors.foreground(context, accent))),
        ),
        const SizedBox(width: 14),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(lesson.title, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
          const SizedBox(height: 2),
          Text(lesson.objective, style: TextStyle(color: AppColors.adapt(context, AppColors.muted), fontSize: 13.5)),
        ])),
        const Icon(Icons.chevron_right),
      ]),
    );
  }
}
