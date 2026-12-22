import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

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
import '../idioms/idioms_data.dart';
import 'games_screen.dart';
import 'idioms_screen.dart';
import 'library_screen.dart';
import 'practice_screen.dart';
import 'proverbs_screen.dart';
import 'settings_screen.dart';
import 'songs_screen.dart';
import 'vocabulary_review_screen.dart';
import '../theme/app_theme.dart';
import '../widgets/common.dart';
import '../widgets/ui_kit.dart';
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
        icon: challenge?.isCompleted == true ? LucideIcons.circleCheck : LucideIcons.flag,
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
          icon: LucideIcons.layers,
          title: 'Quick review',
          subtitle: wordsDue > 0 ? '$wordsDue words due' : '${s!.due} questions due',
          color: AppColors.greenTint,
          accent: AppColors.green,
          onTap: () => _open(context, wordsDue > 0 ? const VocabularyReviewScreen()
              : const PracticeScreen(standalone: true, initialSource: PracticeSource.review)),
        )
      else if (session != null && session.id != challenge?.id)
        _ActivityTile(
          icon: LucideIcons.circlePlay,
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
        padding: EdgeInsets.fromLTRB(18, 20, 18, 24 + MediaQuery.paddingOf(context).bottom),
        children: [
          Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('Wĩ mwega!', style: Theme.of(context).textTheme.headlineMedium),
              const SizedBox(height: 4),
              Text('Let\u2019s learn something today.', style: TextStyle(color: muted)),
            ])),
            const SizedBox(width: 12),
            RoundIconButton(icon: LucideIcons.settings, tooltip: 'Settings',
              onPressed: () => _open(context, const SettingsScreen())),
          ]),
          const SizedBox(height: 20),
          rewards.when(
            loading: () => const LinearProgressIndicator(),
            error: (_, __) => TextButton(onPressed: () => ref.invalidate(gameProgressProvider), child: const Text('Retry loading progress')),
            data: (p) => _HomeStats(progress: p, activeDays: s?.activeDays ?? const {}, onTap: () => onGoTo(3)),
          ),
          const SizedBox(height: 18),
          const KenteStripe(),
          const SizedBox(height: 18),
          summary.when(
            loading: () => const LinearProgressIndicator(),
            error: (e, st) { debugPrint('Learning summary failed: $e\n$st'); return SurfaceCard(child: Column(children: [
              const Text('Could not load learning progress.'),
              TextButton(onPressed: () => ref.invalidate(learningSummaryProvider), child: const Text('Retry')),
              TextButton(onPressed: () => onGoTo(1), child: const Text('Open lessons')),
            ])); },
            data: (value) => _next(context, ref, value),
          ),
          const SizedBox(height: 24),
          const KenteHeading('Today\u2019s activities'),
          const SizedBox(height: 10),
          HomeTilePair(tiles: activities),
          if (library.hasError) TextButton(onPressed: () => ref.invalidate(personalLibraryProvider), child: const Text('Retry loading saved words')),
          const SizedBox(height: 24),
          const KenteHeading('Discover Gĩkũyũ'),
          const SizedBox(height: 10),
          HomeTilePair(tiles: [
            _DailyWordTile(example: example, loading: knowledge.isLoading, failed: knowledge.hasError),
            _ProverbTile(paletteId: proverb?.id ?? 1, onTap: () => _open(context, ProverbsScreen(initialProverbId: proverb?.id))),
          ]),
          const SizedBox(height: 12),
          _SongsTile(onTap: () => _open(context, const SongsScreen())),
          const SizedBox(height: 24),
          KenteHeading('Take a playful break', action: 'All games', onAction: () => onGoTo(2)),
          const SizedBox(height: 10),
          _featured(context, ref, day, sayings),
          const SizedBox(height: 14),
          _IdiomsTile(onTap: () => _open(context, const IdiomsScreen())),
          if (story != null || proverb != null) ...[
            const SizedBox(height: 24),
            const KenteHeading('Read today'),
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

  /// Every playable game, starting from a different one each day, in a sideways row.
  Widget _featured(BuildContext context, WidgetRef ref, int day, List<Proverb> sayings) {
    return ref.watch(studyContentProvider).when(
      loading: () => const LinearProgressIndicator(),
      error: (_, __) => TextButton(onPressed: () => ref.invalidate(studyContentProvider), child: const Text('Retry loading games')),
      data: (study) {
        final modes = [
          for (var i = 0; i < GameMode.values.length; i++) GameMode.values[(day + i) % GameMode.values.length],
        ].where((m) => buildGameRounds(study, m, proverbs: sayings, limit: 1, random: Random(42)).isNotEmpty).toList();
        if (modes.isEmpty) {
          return _ActivityTile(icon: LucideIcons.gamepad2, title: 'Explore games', subtitle: 'Choose a challenge', color: AppColors.greenTint, accent: AppColors.green, onTap: () => onGoTo(2));
        }
        final scale = MediaQuery.textScalerOf(context).scale(14) / 14;
        return SizedBox(
          height: 150 * scale.clamp(1.0, 2.2) + 16,
          child: ListView.separated(
            key: const Key('home_games'),
            scrollDirection: Axis.horizontal,
            clipBehavior: Clip.none,
            padding: const EdgeInsets.only(bottom: 16),
            itemCount: modes.length,
            separatorBuilder: (_, __) => const SizedBox(width: 12),
            itemBuilder: (context, i) => _GameCard(mode: modes[i],
              onTap: () => GamesScreen.launchGame(context, ref, study, modes[i], sayings)),
          ),
        );
      },
    );
  }

  Widget _next(BuildContext context, WidgetRef ref, LearningSummary s) {
    final topic = s.resumeTopic;
    final finished = topic == null && s.totalTopics > 0 && s.learnedTopics >= s.totalTopics;
    final lessonNumber = topic == null ? 0 : topic.chapter.topics.indexWhere((t) => t.id == topic.node.id) + 1;
    return TexturedCard(
      key: const Key('home_next'),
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
        ArrowPillButton(
          onDark: true,
          label: topic == null ? 'Browse lessons' : s.resumePage == null ? 'Start lesson' : 'Continue lesson',
          onPressed: topic == null ? () => onGoTo(1) : () => openLearningTopic(context, ref, topic, readingPage: s.resumePage),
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
      Container(width: 76, height: 76, decoration: BoxDecoration(color: Colors.white.withValues(alpha: .14), shape: BoxShape.circle, border: Border.all(color: Colors.white.withValues(alpha: .3)))),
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

/// Streak, XP and level in one raised bar, each with its icon in a circle.
class _HomeStats extends StatelessWidget {
  const _HomeStats({required this.progress, required this.activeDays, required this.onTap});
  final GameProgress progress;
  final Set<String> activeDays;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) {
    final streak = progress.learningStreak(additionalDays: activeDays);
    final stats = [
      (LucideIcons.flame, '$streak', 'Day streak', AppColors.terracotta),
      (LucideIcons.zap, '${progress.xp}', 'Game XP', AppColors.terracotta),
      (LucideIcons.trophy, '${progress.level}', 'Level', AppColors.gold),
    ];
    return RaisedTile(key: const Key('home_stats'), onTap: onTap, padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 14),
      child: LayoutBuilder(builder: (context, constraints) {
        final scale = MediaQuery.textScalerOf(context).scale(14) / 14;
        final items = [for (final stat in stats) Column(children: [
          IconBubble(stat.$1, color: stat.$4, size: 40),
          const SizedBox(height: 6),
          Text(stat.$2, textAlign: TextAlign.center, style: Theme.of(context).textTheme.titleLarge),
          Text(stat.$3, textAlign: TextAlign.center, style: TextStyle(color: AppColors.adapt(context, AppColors.muted), fontSize: 12)),
        ])];
        if (constraints.maxWidth < 240 * scale) {
          return Wrap(alignment: WrapAlignment.spaceEvenly, spacing: 18, runSpacing: 12, children: items);
        }
        return Row(crossAxisAlignment: CrossAxisAlignment.start, children: [for (final item in items) Expanded(child: item)]);
      }));
  }
}

/// A raised row: icon in a circle, title and detail, and an arrow circle.
class _ActivityTile extends StatelessWidget {
  const _ActivityTile({required this.icon, required this.title, required this.subtitle, required this.color, required this.accent, required this.onTap});
  final IconData icon;
  final String title, subtitle;
  final Color color, accent;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => RaisedTile(color: color, accent: accent, onTap: onTap,
    child: Row(children: [
      IconBubble(icon, color: accent, size: 42),
      const SizedBox(width: 12),
      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(title, style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 2),
        Text(subtitle, style: TextStyle(color: AppColors.adapt(context, AppColors.muted), fontSize: 12)),
      ])),
      const SizedBox(width: 8),
      ArrowCircle(color: accent, size: 28),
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
    return RaisedTile(key: const Key('home_daily_word'), color: AppColors.surface, accent: AppColors.terracotta,
      onTap: example != null ? () => openLearningSource(context, ref, LearningSource(example.lessonId, example.slideIndex))
        : widget.failed ? () => ref.invalidate(knowledgeProvider) : () => _open(context, const LibraryScreen()),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        SizedBox(height: 48, child: Row(children: [
          const IconBubble(LucideIcons.bookA, color: AppColors.terracotta, size: 42),
          const Spacer(),
          if (example != null) IconButton(
            padding: EdgeInsets.zero,
            tooltip: saved ? 'Remove saved word' : 'Save word for review',
            onPressed: _saving || library == null ? null : () => _toggle(example.id),
            icon: Icon(saved ? LucideIcons.bookmarkCheck : LucideIcons.bookmark, color: accent, size: 20),
          ),
        ])),
        const SizedBox(height: 8),
        Text('Word of the day', style: TextStyle(color: accent, fontSize: 12, fontWeight: FontWeight.w600)),
        const SizedBox(height: 4),
        Text(example?.card.form ?? (widget.loading ? 'Loading\u2026' : widget.failed ? 'Retry' : 'Dictionary'),
          style: Theme.of(context).textTheme.titleLarge),
        if (example != null) Text(example.card.meaning, style: Theme.of(context).textTheme.bodySmall),
      ]));
  }
}

/// Proverbs link in today's proverb card colour, so it looks like the proverbs deck.
class _ProverbTile extends StatelessWidget {
  const _ProverbTile({required this.paletteId, required this.onTap});
  final int paletteId;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => TexturedCard(key: const Key('home_thimo'), colors: proverbPalette(paletteId),
      radius: 22, padding: const EdgeInsets.all(14), onTap: onTap,
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const SizedBox(height: 48, child: Row(children: [IconBubble(LucideIcons.quote, onDark: true, size: 42),
          Spacer(), ArrowCircle(onDark: true, size: 28)])),
        const SizedBox(height: 8),
        Text.rich(const TextSpan(children: [TextSpan(text: 'Thimo', style: TextStyle(fontWeight: FontWeight.bold)),
          TextSpan(text: ' \u00b7 Proverbs', style: TextStyle(fontWeight: FontWeight.normal))]),
          style: Theme.of(context).textTheme.titleMedium?.copyWith(color: Colors.white)),
        const SizedBox(height: 5),
        Text('Wisdom from the elders', style: TextStyle(color: Colors.white.withValues(alpha: .8), fontSize: 12)),
      ]));
}

/// Full-width link to the gospel songs list.
class _SongsTile extends StatelessWidget {
  const _SongsTile({required this.onTap});
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) {
    final accent = AppColors.foreground(context, AppColors.terracotta);
    return RaisedTile(key: const Key('home_nyimbo'), color: AppColors.roseTint, accent: AppColors.terracotta, onTap: onTap,
      child: Row(children: [
        const IconBubble(LucideIcons.music, color: AppColors.terracotta, size: 42),
        const SizedBox(width: 12),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text.rich(const TextSpan(children: [TextSpan(text: 'Nyĩmbo', style: TextStyle(fontWeight: FontWeight.bold)),
            TextSpan(text: ' \u00b7 Gospel songs', style: TextStyle(fontWeight: FontWeight.normal))]),
            style: Theme.of(context).textTheme.titleMedium?.copyWith(color: accent)),
          const SizedBox(height: 3),
          Text('Gĩkũyũ gospel songs to listen to', style: TextStyle(color: AppColors.adapt(context, AppColors.muted), fontSize: 12)),
        ])),
        const SizedBox(width: 8),
        const ArrowCircle(color: AppColors.terracotta, size: 28),
      ]));
  }
}

/// Full-width link to the idioms, the same size as the songs tile but in the
/// idioms' own indigo dusk, teasing today's idiom in gold.
class _IdiomsTile extends ConsumerWidget {
  const _IdiomsTile({required this.onTap});
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final today = ref.watch(idiomsProvider).valueOrNull?.ofTheDay(DateTime.now());
    return TexturedCard(key: const Key('home_ciugo'), colors: AppPalettes.dusk, radius: 22,
      padding: const EdgeInsets.all(14), onTap: onTap,
      child: Row(children: [
        const IconBubble(LucideIcons.messageSquareQuote, onDark: true, size: 42),
        const SizedBox(width: 12),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text.rich(const TextSpan(children: [TextSpan(text: 'Ciugo', style: TextStyle(fontWeight: FontWeight.bold)),
            TextSpan(text: ' \u00b7 Idioms', style: TextStyle(fontWeight: FontWeight.normal))]),
            style: Theme.of(context).textTheme.titleMedium?.copyWith(color: Colors.white)),
          const SizedBox(height: 3),
          Text(today == null ? 'Words that mean more than they say' : 'Today: ${today.kikuyu}',
            maxLines: 1, overflow: TextOverflow.ellipsis,
            style: const TextStyle(color: Color(0xFFF2CB74), fontSize: 12, fontWeight: FontWeight.w600)),
        ])),
        const SizedBox(width: 8),
        const ArrowCircle(onDark: true, size: 28),
      ]));
  }
}

/// One game in the sideways row: a small textured card in the game's colour.
class _GameCard extends StatelessWidget {
  const _GameCard({required this.mode, required this.onTap});
  final GameMode mode;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) {
    final style = gameStyles[mode]!;
    return SizedBox(width: 156, child: TexturedCard(
      colors: AppPalettes.fromAccent(style.color), radius: 22, padding: const EdgeInsets.all(14),
      onTap: onTap, semanticLabel: 'Play ${gameLabels[mode]}',
      child: ExcludeSemantics(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        IconBubble(style.icon, onDark: true, size: 40),
        const Spacer(),
        Text(gameLabels[mode]!, maxLines: 2, overflow: TextOverflow.ellipsis,
          style: Theme.of(context).textTheme.titleMedium?.copyWith(color: Colors.white, fontWeight: FontWeight.bold, height: 1.2)),
        const SizedBox(height: 4),
        Row(children: [
          Text('Play', style: TextStyle(color: Colors.white.withValues(alpha: .85), fontSize: 12.5, fontWeight: FontWeight.w600)),
          const SizedBox(width: 4),
          Icon(LucideIcons.arrowRight, size: 14, color: Colors.white.withValues(alpha: .85)),
        ]),
      ])),
    ));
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
    return RaisedTile(key: const Key('home_story'), color: AppColors.surface, accent: AppColors.terracotta,
      padding: const EdgeInsets.all(16), onTap: onTap,
      child: Row(children: [
        const IconBubble(LucideIcons.bookOpenText, color: AppColors.terracotta, size: 46),
        const SizedBox(width: 14),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(learned ? 'Read again' : 'Today\u2019s story', style: TextStyle(color: accent, fontSize: 12, fontWeight: FontWeight.w600)),
          const SizedBox(height: 3),
          Text(lesson.title, style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 3),
          Text('${lesson.items.length} lines \u00b7 ${lesson.credit != null ? 'from ${lesson.credit!.publisher}' : 'Wamb\u0169i & Wairim\u0169'}',
            style: TextStyle(color: muted, fontSize: 12)),
        ])),
        const SizedBox(width: 8),
        const ArrowCircle(color: AppColors.terracotta, size: 28),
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
    return RaisedTile(key: const Key('home_proverb_of_day'), color: AppColors.greenTint, accent: AppColors.green,
      padding: const EdgeInsets.all(16), onTap: onTap,
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          const IconBubble(LucideIcons.quote, color: AppColors.green, size: 36),
          const SizedBox(width: 10),
          Expanded(child: Text('Thimo ya \u0169m\u0169th\u0129 \u00b7 Proverb of the day', style: TextStyle(color: accent, fontSize: 12, fontWeight: FontWeight.w600))),
          const ArrowCircle(color: AppColors.green, size: 28),
        ]),
        const SizedBox(height: 12),
        Text(proverb.kikuyu, style: Theme.of(context).textTheme.titleMedium?.copyWith(fontStyle: FontStyle.italic, height: 1.4)),
        const SizedBox(height: 6),
        Text(proverb.meaning, style: TextStyle(color: AppColors.adapt(context, AppColors.muted), height: 1.4)),
      ]));
  }
}
