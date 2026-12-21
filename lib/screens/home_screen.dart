import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../games/game_content.dart';
import '../games/game_progress.dart';
import '../games/game_visuals.dart';
import '../knowledge/knowledge_index.dart';
import '../knowledge/personal_library.dart';
import '../grammar_path/grammar_path_data.dart';
import '../learning/learner_path.dart';
import '../learning/learning_links.dart';
import '../learning/learning_providers.dart';
import '../learning/learning_summary.dart';
import '../lessons/study_content.dart';
import '../models/practice.dart';
import '../proverbs/proverbs_data.dart';
import 'games_screen.dart';
import 'library_screen.dart';
import 'practice_screen.dart';
import 'proverbs_screen.dart';
import 'vocabulary_review_screen.dart';
import '../theme/app_theme.dart';
import '../widgets/common.dart';
import 'lesson_screen.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key, required this.onGoTo});
  final void Function(int) onGoTo;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final summary = ref.watch(learningSummaryProvider);
    final s = summary.valueOrNull;
    final rewards = ref.watch(gameProgressProvider);
    final library = ref.watch(personalLibraryProvider);
    final knowledge = ref.watch(knowledgeProvider);
    final proverbs = ref.watch(proverbsProvider);
    final now = DateTime.now();
    final day = DateTime.utc(now.year, now.month, now.day).difference(DateTime.utc(2020)).inDays;
    final wordsDue = library.valueOrNull?.dueCount(now) ?? 0;
    final path = ref.watch(learnerPathProvider).valueOrNull;
    final learned = ref.watch(grammarProgressProvider);
    final example = knowledge.valueOrNull?.daily(now, only: path == null ? null : taughtWords(path));
    final story = path == null ? null : storyOfTheDay(path, learned, day);
    final sayings = proverbs.valueOrNull ?? const <Proverb>[];
    final proverb = sayings.isEmpty ? null : sayings[day % sayings.length];
    final challenge = s?.todayChallenge;
    final session = s?.incompleteSession;
    final muted = AppColors.adapt(context, AppColors.muted);
    final activities = <Widget>[
      _ActivityTile(
        icon: challenge?.isCompleted == true ? Icons.check_circle_outline : Icons.flag_outlined,
        title: 'Daily challenge',
        subtitle: challenge == null ? '5 questions'
            : challenge.isCompleted ? '${challenge.correctCount}/${challenge.questions.length} correct'
            : '${challenge.answeredCount}/${challenge.questions.length} answered',
        color: AppColors.surface,
        accent: AppColors.terracotta,
        onTap: () => _open(context, PracticeScreen(standalone: true, initialSource: PracticeSource.challenge, sessionId: challenge?.id)),
      ),
      if (wordsDue > 0 || (s?.due ?? 0) > 0)
        _ActivityTile(
          icon: Icons.style_outlined,
          title: 'Quick review',
          subtitle: wordsDue > 0 ? '$wordsDue words due' : '${s!.due} questions due',
          color: AppColors.greenTint,
          accent: AppColors.green,
          onTap: () => _open(context, wordsDue > 0 ? const VocabularyReviewScreen()
              : const PracticeScreen(standalone: true, initialSource: PracticeSource.review)),
        )
      else if (session != null && session.id != challenge?.id)
        _ActivityTile(
          icon: Icons.play_circle_outline,
          title: 'Resume practice',
          subtitle: '${session.answeredCount}/${session.questions.length} answered',
          color: AppColors.greenTint,
          accent: AppColors.green,
          onTap: () => _open(context, PracticeScreen(standalone: true, sessionId: session.id)),
        ),
    ];
    return RefreshIndicator(
      onRefresh: () async {
        ref.invalidate(learningSummaryProvider);
        ref.invalidate(gameProgressProvider);
        ref.invalidate(personalLibraryProvider);
        ref.invalidate(knowledgeProvider);
        ref.invalidate(proverbsProvider);
        try {
          await ref.read(learningSummaryProvider.future);
        } catch (_) { /* Retry is available in the error card. */ }
      },
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(18, 20, 18, 24),
        children: [
          Text('Wĩ mwega!', style: Theme.of(context).textTheme.headlineMedium),
          const SizedBox(height: 4),
          Text('Let\u2019s learn something today.', style: TextStyle(color: muted)),
          const SizedBox(height: 20),
          rewards.when(
            loading: () => const LinearProgressIndicator(),
            error: (_, __) => TextButton(onPressed: () => ref.invalidate(gameProgressProvider), child: const Text('Retry loading progress')),
            data: (p) => _HomeStats(progress: p, activeDays: s?.activeDays ?? const {}, onTap: () => onGoTo(3)),
          ),
          const SizedBox(height: 20),
          summary.when(
            loading: () => const LinearProgressIndicator(),
            error: (_, __) => SurfaceCard(child: Column(children: [
              const Text('Could not load learning progress.'),
              TextButton(onPressed: () => ref.invalidate(learningSummaryProvider), child: const Text('Retry')),
              TextButton(onPressed: () => onGoTo(1), child: const Text('Open lessons')),
            ])),
            data: (value) => _next(context, ref, value),
          ),
          const SizedBox(height: 24),
          const _SectionHeading('Today\u2019s activities'),
          const SizedBox(height: 10),
          HomeTilePair(tiles: activities),
          if (library.hasError) TextButton(onPressed: () => ref.invalidate(personalLibraryProvider), child: const Text('Retry loading saved words')),
          const SizedBox(height: 24),
          const _SectionHeading('Discover Gĩkũyũ'),
          const SizedBox(height: 10),
          HomeTilePair(tiles: [
            _DailyWordTile(example: example, loading: knowledge.isLoading, failed: knowledge.hasError),
            _ProverbTile(onTap: () => _open(context, ProverbsScreen(initialProverbId: proverb?.id))),
          ]),
          const SizedBox(height: 24),
          _SectionHeading('Take a playful break', action: 'All games', onTap: () => onGoTo(2)),
          const SizedBox(height: 10),
          _featured(context, ref, day, sayings),
          if (story != null || proverb != null) ...[
            const SizedBox(height: 24),
            const _SectionHeading('Read today'),
            const SizedBox(height: 10),
            if (story != null) _StoryTile(lesson: story.$1, learned: story.$2,
              onTap: () => openLesson(context, story.$1.id)),
            if (story != null && proverb != null) const SizedBox(height: 12),
            if (proverb != null) _ProverbOfTheDay(proverb: proverb,
              onTap: () => _open(context, ProverbsScreen(initialProverbId: proverb.id))),
          ],
          if (s != null) for (final warning in s.warnings)
            Padding(padding: const EdgeInsets.only(top: 12), child: Text(warning, style: TextStyle(color: AppColors.foreground(context, AppColors.terracotta)))),
        ],
      ),
    );
  }

  Widget _featured(BuildContext context, WidgetRef ref, int day, List<Proverb> sayings) {
    return ref.watch(studyContentProvider).when(
      loading: () => const LinearProgressIndicator(),
      error: (_, __) => TextButton(onPressed: () => ref.invalidate(studyContentProvider), child: const Text('Retry loading games')),
      data: (study) {
        for (var i = 0; i < GameMode.values.length; i++) {
          final mode = GameMode.values[(day + i) % GameMode.values.length];
          if (buildGameRounds(study, mode, proverbs: sayings, limit: 1, random: Random(42)).isEmpty) continue;
          return GameBanner(mode: mode, title: gameLabels[mode]!, onTap: () => GamesScreen.launchGame(context, ref, study, mode, sayings));
        }
        return _ActivityTile(icon: Icons.sports_esports_outlined, title: 'Explore games', subtitle: 'Choose a challenge', color: AppColors.greenTint, accent: AppColors.green, onTap: () => onGoTo(2));
      },
    );
  }

  Widget _next(BuildContext context, WidgetRef ref, LearningSummary s) {
    final topic = s.resumeTopic;
    final finished = topic == null && s.totalTopics > 0 && s.learnedTopics >= s.totalTopics;
    final lessonNumber = topic == null ? 0 : topic.chapter.topics.indexWhere((t) => t.id == topic.node.id) + 1;
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(color: AppColors.green, borderRadius: BorderRadius.circular(24)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(s.learnedTopics == 0 ? 'START HERE' : finished ? 'PATH COMPLETE' : 'CONTINUE LEARNING', style: TextStyle(color: Colors.white70, fontWeight: FontWeight.w600, fontSize: 12)),
        const SizedBox(height: 12),
        LayoutBuilder(builder: (context, constraints) => Row(children: [
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(topic?.chapter.friendlyTitle ?? (finished ? 'Wega mũno! You finished every lesson' : 'Keep growing your Gĩkũyũ'), style: Theme.of(context).textTheme.headlineSmall?.copyWith(color: Colors.white)),
            const SizedBox(height: 6),
            Text(topic == null ? 'Revisit any lesson, read the stories again, or keep practising.'
                : 'Unit ${topic.chapter.number} \u00b7 Lesson ${lessonNumber > 0 ? lessonNumber : 1}: ${topic.node.title}', style: const TextStyle(color: Colors.white)),
          ])),
          if (constraints.maxWidth >= 280 && MediaQuery.textScalerOf(context).scale(14) <= 18) ...[
            const SizedBox(width: 12),
            const _LessonIllustration(),
          ],
        ])),
        const SizedBox(height: 16),
        AppProgressBar(s.completion, color: AppColors.gold, track: Colors.white24),
        const SizedBox(height: 8),
        Text('${s.learnedTopics} of ${s.totalTopics} lessons learned', style: const TextStyle(color: Colors.white70)),
        const SizedBox(height: 14),
        Material(
          color: const Color(0xFFFAF6F0),
          borderRadius: BorderRadius.circular(14),
          child: InkWell(
            borderRadius: BorderRadius.circular(14),
            onTap: topic == null ? () => onGoTo(1) : () => openLearningTopic(context, ref, topic, readingPage: s.resumePage),
            child: Padding(padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14), child: Row(children: [
              Expanded(child: Text(topic == null ? 'Browse lessons' : s.resumePage == null ? 'Start lesson' : 'Continue lesson', style: const TextStyle(color: AppColors.green, fontWeight: FontWeight.bold, fontSize: 16))),
              const Icon(Icons.arrow_forward, color: AppColors.green),
            ])),
          ),
        ),
      ]),
    );
  }
}

/// Decorative letter tiles, drawn locally with no new asset dependencies.
class _LessonIllustration extends StatelessWidget {
  const _LessonIllustration();
  @override
  Widget build(BuildContext context) => ExcludeSemantics(child: SizedBox(
    width: 76, height: 76,
    child: Stack(alignment: Alignment.center, children: [
      Container(width: 76, height: 76, decoration: const BoxDecoration(color: Color(0xFF416E57), shape: BoxShape.circle)),
      Positioned(left: 7, top: 12, child: _letter('ĩ', -.18, const Color(0xFFF4E5BD))),
      Positioned(right: 7, bottom: 12, child: _letter('ũ', .18, const Color(0xFFE8B96B))),
    ]),
  ));

  Widget _letter(String letter, double angle, Color color) => Transform.rotate(angle: angle,
    child: Container(width: 29, height: 38, alignment: Alignment.center,
      decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(7)),
      child: Text(letter, textScaler: TextScaler.noScaling, style: const TextStyle(color: AppColors.green, fontSize: 25, fontWeight: FontWeight.bold))));
}

void _open(BuildContext context, Widget screen) {
  Navigator.push(context, MaterialPageRoute<void>(builder: (_) => screen));
}

class _SectionHeading extends StatelessWidget {
  const _SectionHeading(this.label, {this.action, this.onTap});
  final String label;
  final String? action;
  final VoidCallback? onTap;
  @override
  Widget build(BuildContext context) => Row(children: [
    Expanded(child: Text(label, style: Theme.of(context).textTheme.titleLarge)),
    if (action != null) TextButton(onPressed: onTap, child: Text(action!)),
  ]);
}

/// Two equal-width, naturally sized cards. No fixed height or clipped text.
/// At narrow widths or high text scaling, stack instead of squeezing content.
class HomeTilePair extends StatelessWidget {
  const HomeTilePair({super.key, required this.tiles});
  final List<Widget> tiles;
  @override
  Widget build(BuildContext context) => LayoutBuilder(builder: (context, constraints) {
    final scale = MediaQuery.textScalerOf(context).scale(14) / 14;
    if (tiles.length != 2 || constraints.maxWidth < 280 * scale) {
      return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        for (var i = 0; i < tiles.length; i++) ...[
          if (i > 0) const SizedBox(height: 12),
          tiles[i],
        ],
      ]);
    }
    return IntrinsicHeight(child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Expanded(child: tiles.first), const SizedBox(width: 12), Expanded(child: tiles.last),
    ]));
  });
}

class _HomeStats extends StatelessWidget {
  const _HomeStats({required this.progress, required this.activeDays, required this.onTap});
  final GameProgress progress;
  final Set<String> activeDays;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) {
    final streak = progress.learningStreak(additionalDays: activeDays);
    final stats = [
      (Icons.local_fire_department_outlined, '$streak', 'Day streak', AppColors.terracotta),
      (Icons.bolt_outlined, '${progress.xp}', 'Game XP', AppColors.terracotta),
      (Icons.emoji_events_outlined, '${progress.level}', 'Level', AppColors.green),
    ];
    return Semantics(button: true, child: InkWell(onTap: onTap, borderRadius: BorderRadius.circular(14),
      child: Padding(padding: const EdgeInsets.symmetric(vertical: 6), child: LayoutBuilder(builder: (context, constraints) {
        final scale = MediaQuery.textScalerOf(context).scale(14) / 14;
        final items = [for (final stat in stats) Column(children: [
          Icon(stat.$1, color: AppColors.foreground(context, stat.$4), size: 23),
          const SizedBox(height: 4),
          Text(stat.$2, textAlign: TextAlign.center, style: Theme.of(context).textTheme.titleLarge),
          Text(stat.$3, textAlign: TextAlign.center, style: TextStyle(color: AppColors.adapt(context, AppColors.muted), fontSize: 12)),
        ])];
        if (constraints.maxWidth < 240 * scale) {
          return Wrap(alignment: WrapAlignment.spaceEvenly, spacing: 18, runSpacing: 12, children: items);
        }
        return Row(crossAxisAlignment: CrossAxisAlignment.start, children: [for (final item in items) Expanded(child: item)]);
      })),
    ));
  }
}

class _ActivityTile extends StatelessWidget {
  const _ActivityTile({required this.icon, required this.title, required this.subtitle, required this.color, required this.accent, required this.onTap});
  final IconData icon;
  final String title, subtitle;
  final Color color, accent;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => SurfaceCard(color: color, padding: const EdgeInsets.all(14), onTap: onTap,
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Icon(icon, color: AppColors.foreground(context, accent), size: 26),
      const SizedBox(height: 10),
      Text(title, style: Theme.of(context).textTheme.titleMedium),
      const SizedBox(height: 3),
      Text(subtitle, style: TextStyle(color: AppColors.adapt(context, AppColors.muted), fontSize: 12)),
    ]));
}

class _DailyWordTile extends ConsumerStatefulWidget {
  const _DailyWordTile({required this.example, required this.loading, required this.failed});
  final KnowledgeEntry? example;
  final bool loading, failed;
  @override
  ConsumerState<_DailyWordTile> createState() => _DailyWordTileState();
}

class _DailyWordTileState extends ConsumerState<_DailyWordTile> {
  bool _saving = false;
  Future<void> _toggle(String id) async {
    if (_saving) return;
    setState(() => _saving = true);
    try {
      await ref.read(libraryStoreProvider).toggleWord(id);
      if (mounted) ref.invalidate(personalLibraryProvider);
    } catch (_) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Could not save word. Try again.')));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final example = widget.example;
    final library = ref.watch(personalLibraryProvider).valueOrNull;
    final saved = example != null && library?.words.containsKey(example.id) == true;
    final accent = AppColors.foreground(context, AppColors.terracotta);
    return SurfaceCard(key: const Key('home_daily_word'), color: AppColors.surface,
      padding: const EdgeInsets.all(14),
      onTap: example != null ? () => openLearningSource(context, ref, LearningSource(example.lessonId, example.slideIndex))
        : widget.failed ? () => ref.invalidate(knowledgeProvider) : () => _open(context, const LibraryScreen()),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Icon(Icons.menu_book_outlined, color: accent, size: 24),
          const Spacer(),
          if (example != null) IconButton(
            padding: EdgeInsets.zero,
            tooltip: saved ? 'Remove saved word' : 'Save word for review',
            onPressed: _saving || library == null ? null : () => _toggle(example.id),
            icon: Icon(saved ? Icons.bookmark : Icons.bookmark_outline, color: accent, size: 20),
          ),
        ]),
        const SizedBox(height: 4),
        Text('Word of the day', style: TextStyle(color: accent, fontSize: 12)),
        const SizedBox(height: 4),
        Text(example?.card.form ?? (widget.loading ? 'Loading\u2026' : widget.failed ? 'Retry' : 'Dictionary'),
          style: Theme.of(context).textTheme.titleLarge),
        if (example != null) Text(example.card.meaning, style: Theme.of(context).textTheme.bodySmall),
      ]));
  }
}

class _ProverbTile extends StatelessWidget {
  const _ProverbTile({required this.onTap});
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) {
    final accent = AppColors.foreground(context, AppColors.green);
    return SurfaceCard(key: const Key('home_thimo'), color: AppColors.greenTint,
      padding: const EdgeInsets.all(14), onTap: onTap,
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        SizedBox(height: 48, child: Row(children: [Icon(Icons.format_quote_rounded, color: accent, size: 26),
          const Spacer(), Icon(Icons.chevron_right, color: accent, size: 20)])),
        const SizedBox(height: 4),
        Text.rich(TextSpan(children: const [TextSpan(text: 'Thimo', style: TextStyle(fontWeight: FontWeight.bold)),
          TextSpan(text: ' \u00b7 Proverbs', style: TextStyle(fontWeight: FontWeight.normal))]),
          style: Theme.of(context).textTheme.titleMedium?.copyWith(color: accent)),
        const SizedBox(height: 5),
        Text('Wisdom from the elders', style: TextStyle(color: AppColors.adapt(context, AppColors.muted), fontSize: 12)),
      ]));
  }
}
/// Single words the learning path teaches, for the word of the day.
/// Skips the sound drills and commands ("get old!"), which make odd daily words.
Set<String> taughtWords(LearnerPath path) => {
  for (final unit in path.units) if (unit.id != 'sounds')
  for (final lesson in unit.lessons)
    for (final item in lesson.items) if (!item.english.contains('!'))
      for (final form in item.kikuyu.split(','))
        if (!form.trim().contains(RegExp(r'[\s!?.]')) && form.trim().isNotEmpty) exactKey(form),
};

/// The first story not yet learned, or a rotating one once all are read.
/// Returns the lesson and whether it is already learned.
(LearnerLesson, bool)? storyOfTheDay(LearnerPath path, Set<String> learned, int day) {
  final stories = path.units.where((u) => u.id == 'stories').expand((u) => u.lessons).toList();
  if (stories.isEmpty) return null;
  for (final story in stories) {
    if (!learned.contains(story.id)) return (story, false);
  }
  return (stories[day % stories.length], true);
}

class _StoryTile extends StatelessWidget {
  const _StoryTile({required this.lesson, required this.learned, required this.onTap});
  final LearnerLesson lesson;
  final bool learned;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) {
    final accent = AppColors.foreground(context, AppColors.terracotta);
    final muted = AppColors.adapt(context, AppColors.muted);
    return SurfaceCard(key: const Key('home_story'), color: AppColors.surface, padding: const EdgeInsets.all(16), onTap: onTap,
      child: Row(children: [
        Icon(Icons.auto_stories_outlined, color: accent, size: 30),
        const SizedBox(width: 14),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(learned ? 'Read again' : 'Today\u2019s story', style: TextStyle(color: accent, fontSize: 12)),
          const SizedBox(height: 3),
          Text(lesson.title, style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 3),
          Text('${lesson.items.length} lines \u00b7 ${lesson.credit != null ? 'from ${lesson.credit!.publisher}' : 'Wamb\u0169i & Wairim\u0169'}',
            style: TextStyle(color: muted, fontSize: 12)),
        ])),
        Icon(Icons.chevron_right, color: accent),
      ]));
  }
}

class _ProverbOfTheDay extends StatelessWidget {
  const _ProverbOfTheDay({required this.proverb, required this.onTap});
  final Proverb proverb;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) {
    final accent = AppColors.foreground(context, AppColors.green);
    return SurfaceCard(key: const Key('home_proverb_of_day'), color: AppColors.greenTint, padding: const EdgeInsets.all(16), onTap: onTap,
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Icon(Icons.format_quote_rounded, color: accent, size: 24),
          const SizedBox(width: 8),
          Expanded(child: Text('Thimo wa \u0169m\u0169th\u0129 \u00b7 Proverb of the day', style: TextStyle(color: accent, fontSize: 12, fontWeight: FontWeight.w600))),
          Icon(Icons.chevron_right, color: accent, size: 20),
        ]),
        const SizedBox(height: 10),
        Text(proverb.kikuyu, style: Theme.of(context).textTheme.titleMedium?.copyWith(fontStyle: FontStyle.italic, height: 1.4)),
        const SizedBox(height: 6),
        Text(proverb.meaning, style: TextStyle(color: AppColors.adapt(context, AppColors.muted), height: 1.4)),
      ]));
  }
}
