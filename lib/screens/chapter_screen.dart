import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../grammar_path/grammar_path_data.dart';
import '../learning/learner_path.dart';
import '../lessons/reading_position.dart';
import '../theme/app_theme.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../widgets/ui_kit.dart';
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
    final firstOpen = unit?.lessons.indexWhere((l) => !done.contains(l.id)) ?? -1;
    final palette = AppPalettes.pick(chapter.number - 1);
    return Scaffold(
      appBar: flatAppBar(context),
      body: ListView(padding: EdgeInsets.fromLTRB(20, 4, 20, 32 + MediaQuery.paddingOf(context).bottom), children: [
        PageHero(
          key: const ValueKey('chapter_hero'),
          colors: complete ? AppPalettes.forest : palette,
          icon: complete ? LucideIcons.check : chapterIcon(chapter.icon),
          eyebrow: 'Unit ${chapter.number} \u00b7 ${chapter.level}',
          title: chapter.friendlyTitle,
          subtitle: chapter.blurb,
          children: [
            if (chapter.title.isNotEmpty) ...[
              const SizedBox(height: 10),
              GlassChip(label: chapter.title, icon: LucideIcons.languages),
            ],
            const SizedBox(height: 16),
            Wrap(alignment: WrapAlignment.spaceBetween, spacing: 12, runSpacing: 2, children: [
              Text('Your progress', style: TextStyle(color: Colors.white.withValues(alpha: .85), fontWeight: FontWeight.w600)),
              Text('$count of $total lessons', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
            ]),
            const SizedBox(height: 8),
            GoldBar(chapter.progress(done)),
          ],
        ),
        const SizedBox(height: 24),
        const KenteHeading('Lessons'),
        const SizedBox(height: 12),
        if (path.isLoading) const LinearProgressIndicator(),
        if (path.hasError) TextButton(onPressed: () => ref.invalidate(learnerPathProvider), child: const Text('Could not load lessons. Retry')),
        if (unit != null) GroupedCard(key: const ValueKey('chapter_lessons'), children: [
          for (var i = 0; i < unit.lessons.length; i++) _LessonRow(
            number: i + 1,
            lesson: unit.lessons[i],
            learned: done.contains(unit.lessons[i].id),
            current: i == firstOpen,
            onTap: () => openLesson(context, unit.lessons[i].id, page: reading?.positions[unit.lessons[i].id]),
          ),
        ]),
        if (unit != null && unit.sources.isNotEmpty) ...[
          const SizedBox(height: 20),
          ArrowPillButton(
            label: 'Play this unit\u2019s games',
            onPressed: () => Navigator.push(context, MaterialPageRoute<void>(builder: (_) => GamesScreen(topicIds: unit.sources)))),
        ],
      ]),
    );
  }
}

/// A lesson in the unit's list: a number circle (a tick once learned), the
/// title and goal, and an "Up next" tag on the first unfinished lesson.
class _LessonRow extends StatelessWidget {
  const _LessonRow({required this.number, required this.lesson, required this.learned, required this.current, required this.onTap});
  final int number;
  final LearnerLesson lesson;
  final bool learned, current;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final green = AppColors.foreground(context, AppColors.green);
    final terracotta = AppColors.foreground(context, AppColors.terracotta);
    return Semantics(
      button: true,
      label: '${lesson.title}. ${lesson.objective}${learned ? '. Learned' : current ? '. Up next' : ''}',
      excludeSemantics: true,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          child: Row(children: [
            Container(
              width: 40, height: 40, alignment: Alignment.center,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: learned ? AppColors.green : current ? AppColors.terracotta : AppColors.adapt(context, AppColors.bg),
                border: learned || current ? null : Border.all(color: AppColors.adapt(context, AppColors.line), width: 1.5),
              ),
              child: learned
                  ? const Icon(LucideIcons.check, size: 20, color: Colors.white)
                  : Text('$number', style: TextStyle(fontWeight: FontWeight.w800,
                      color: current ? Colors.white : AppColors.adapt(context, AppColors.muted))),
            ),
            const SizedBox(width: 14),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(lesson.title, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
              const SizedBox(height: 2),
              Text(lesson.objective, style: TextStyle(color: AppColors.adapt(context, AppColors.muted), fontSize: 13.5)),
              if (current) ...[
                const SizedBox(height: 6),
                Text('UP NEXT', style: TextStyle(color: terracotta, fontSize: 11, fontWeight: FontWeight.w800, letterSpacing: 1)),
              ],
            ])),
            const SizedBox(width: 8),
            ArrowCircle(color: learned ? green : AppColors.terracotta, size: 30),
          ]),
        ),
      ),
    );
  }
}
