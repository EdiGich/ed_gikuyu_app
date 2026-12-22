import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../games/game_content.dart';
import '../games/game_progress.dart';
import '../games/game_visuals.dart';
import '../games/puzzle_boards.dart';
import '../idioms/idioms_data.dart';
import '../proverbs/proverbs_data.dart';
import '../learning/learning_providers.dart';
import '../lessons/learner_content.dart';
import '../lessons/study_content.dart';
import '../theme/app_theme.dart';
import '../widgets/common.dart';
import '../widgets/ui_kit.dart';
import 'practice_screen.dart';

/// Modes whose question is shown on a coloured card instead of as a heading.
const _cardModes = {GameMode.proverbs, GameMode.idioms, GameMode.roots};

const gameLabels = {
  GameMode.bubbles: 'Bubble Pop',
  GameMode.matching: 'Match the pairs',
  GameMode.spelling: 'Complete the word',
  GameMode.sentences: 'Sentence builder',
  GameMode.grammar: 'Grammar challenge',
  GameMode.nounClasses: 'Noun class challenge',
  GameMode.prefixes: 'Prefix challenge',
  GameMode.translation: 'Translation challenge',
  GameMode.stories: 'Story challenge',
  GameMode.memory: 'Memory cards',
  GameMode.wordSearch: 'Word search',
  GameMode.scramble: 'Word scramble',
  GameMode.proverbs: 'Proverb challenge',
  GameMode.idioms: 'Idiom challenge',
  GameMode.roots: 'Roots quiz',
};

class GamesScreen extends ConsumerWidget {
  const GamesScreen({super.key, this.embedded = false, this.topicIds});
  final bool embedded;
  final Set<String>? topicIds;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final proverbState = topicIds == null ? ref.watch(proverbsProvider) : null;
    final proverbs = proverbState?.valueOrNull ?? const <Proverb>[];
    final idioms = topicIds == null ? ref.watch(idiomsProvider).valueOrNull?.idioms ?? const <Idiom>[] : const <Idiom>[];
    return Scaffold(
      // The Play tab is a root page and its header names it; pushed copies get a back button.
      appBar: embedded || !(ModalRoute.of(context)?.canPop ?? false) ? null : AppBar(
        title: topicIds == null ? null : const Text('Stage challenge'),
        backgroundColor: AppColors.adapt(context, AppColors.bg), elevation: 0, scrolledUnderElevation: 0,
        foregroundColor: AppColors.adapt(context, AppColors.ink),
      ),
      body: ref.watch(studyContentProvider).when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, __) => Center(child: TextButton(onPressed: () => ref.invalidate(studyContentProvider), child: const Text('Retry loading offline games'))),
        data: (study) {
          final available = {for (final mode in GameMode.values) if (buildGameRounds(study, mode, topicIds: topicIds, proverbs: proverbs, idioms: idioms, limit: 1, random: Random(42)).isNotEmpty) mode};
          const groups = <String, List<GameMode>>{
            'Vocabulary arcade': [GameMode.bubbles, GameMode.matching, GameMode.memory, GameMode.translation],
            'Word workshop': [GameMode.spelling, GameMode.wordSearch, GameMode.scramble],
            'Build your language': [GameMode.sentences, GameMode.grammar, GameMode.nounClasses, GameMode.prefixes],
            'Stories & culture': [GameMode.stories, GameMode.proverbs, GameMode.idioms, GameMode.roots],
          };
          return ListView(
            padding: EdgeInsets.fromLTRB(20, 20, 20, 20 + MediaQuery.paddingOf(context).bottom),
            children: [
              const ScreenHeader(eyebrow: 'Play offline', title: 'Choose your challenge.', subtitle: 'Build your skills one round at a time. No internet needed.'),
              const GameRewardsCard(),
              const SizedBox(height: 20),
              if (embedded) ...[
                ArrowPillButton(
                  label: 'Practice & revision',
                  onPressed: () => Navigator.push(context, MaterialPageRoute<void>(builder: (_) => const PracticeScreen(standalone: true))),
                ),
                const SizedBox(height: 20),
              ],
              if (available.isEmpty) const Text('No suitable games for this topic yet. Try practice or the full Play section.'),
              for (final group in groups.entries) if (group.value.any(available.contains)) ...[
                KenteHeading(group.key),
                const SizedBox(height: 12),
                for (final mode in group.value.where(available.contains)) ...[
                  GameBanner(mode: mode, title: gameLabels[mode]!, onTap: () => launchGame(context, ref, study, mode, proverbs, idioms: idioms, topicIds: topicIds)),
                  const SizedBox(height: 10),
                ],
                const SizedBox(height: 8),
              ],
              if (proverbState?.isLoading ?? false) const LinearProgressIndicator(),
              if (proverbState?.hasError ?? false) TextButton(onPressed: () => ref.invalidate(proverbsProvider), child: const Text('Retry loading proverb challenges')),
            ],
          );
        },
      ),
    );
  }

  static Future<void> launchGame(BuildContext context, WidgetRef ref, StudyContent study, GameMode mode, List<Proverb> proverbs, {List<Idiom> idioms = const [], Set<String>? topicIds}) async {
    final recommended = ref.read(gameProgressProvider).valueOrNull?.recommendedRounds(mode) ?? 5;
    final style = gameStyles[mode]!;
    final count = await showChoiceSheet<int>(context,
      title: gameLabels[mode]!, description: style.description, prompt: 'Choose a session length',
      icon: style.icon, accent: style.color,
      options: [
        for (final (rounds, label, icon) in const [(3, 'Quick', LucideIcons.zap), (5, 'Standard', LucideIcons.target), (10, 'Extended', LucideIcons.flame)])
          ChoiceOption(value: rounds, title: label, subtitle: 'Up to $rounds rounds', icon: icon, suggested: rounds == recommended),
      ],
    );
    if (count == null || !context.mounted) return;
    var difficulty = GameDifficulty.standard;
    if (const {GameMode.memory, GameMode.wordSearch, GameMode.scramble}.contains(mode)) {
      final selected = await showChoiceSheet<GameDifficulty>(context,
        title: gameLabels[mode]!, description: style.description, prompt: 'Choose difficulty',
        icon: style.icon, accent: style.color,
        options: [
          for (final level in GameDifficulty.values) ChoiceOption(
            value: level,
            title: switch (level) { GameDifficulty.easy => 'Easy', GameDifficulty.standard => 'Standard', GameDifficulty.hard => 'Hard' },
            subtitle: mode == GameMode.memory ? '${2 + level.index} pairs per board' : level == GameDifficulty.easy ? 'Shorter words' : level == GameDifficulty.hard ? 'Longer words${mode == GameMode.wordSearch ? ' \u00b7 larger grid' : ''}' : 'Mixed word lengths',
            icon: switch (level) { GameDifficulty.easy => LucideIcons.feather, GameDifficulty.standard => LucideIcons.gauge, GameDifficulty.hard => LucideIcons.mountain },
            enabled: buildGameRounds(study, mode, topicIds: topicIds, proverbs: proverbs, idioms: idioms, limit: 1, random: Random(42), difficulty: level).isNotEmpty,
          ),
        ],
      );
      if (selected == null || !context.mounted) return;
      difficulty = selected;
    }
    final rounds = buildGameRounds(study, mode, topicIds: topicIds, limit: count, proverbs: proverbs, idioms: idioms, difficulty: difficulty);
    if (rounds.isEmpty) { ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Not enough examples for this game in this selection. Try another game.'))); return; }
    Navigator.push(context, MaterialPageRoute<void>(builder: (_) => _GamePlay(mode: mode, rounds: rounds)));
  }

  /// Plays ready-made rounds, e.g. the Roots quiz from the history page.
  static void playRounds(BuildContext context, GameMode mode, List<GameRound> rounds) =>
      Navigator.push(context, MaterialPageRoute<void>(builder: (_) => _GamePlay(mode: mode, rounds: rounds)));

}

class GameRewardsCard extends ConsumerWidget {
  const GameRewardsCard({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) => ref.watch(gameProgressProvider).when(
    loading: () => const LinearProgressIndicator(),
    error: (_, __) => TextButton(onPressed: () => ref.invalidate(gameProgressProvider), child: const Text('Game rewards unavailable. Retry.')),
    data: (p) {
      final learning = ref.watch(learningSummaryProvider).valueOrNull;
      final xp = p.xp + (learning?.correct ?? 0) * 10 + (learning?.learnedTopics ?? 0) * 20;
      final todayXp = p.todayXp + (learning?.todayCorrect ?? 0) * 10;
      final streak = p.learningStreak(additionalDays: learning?.activeDays ?? const {});
      final white70 = Colors.white.withValues(alpha: .8);
      return TexturedCard(
        key: const Key('game_rewards'),
        colors: AppPalettes.earth,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(children: [
              const IconBubble(LucideIcons.trophy, onDark: true, size: 44),
              const SizedBox(width: 12),
              Expanded(child: Text('LEARNING REWARDS', style: TextStyle(color: white70, fontSize: 12, fontWeight: FontWeight.w600, letterSpacing: .6))),
            ]),
            const SizedBox(height: 14),
            Text('Level ${p.level} \u00b7 $xp XP', style: Theme.of(context).textTheme.headlineSmall?.copyWith(color: Colors.white)),
            const SizedBox(height: 8),
            Wrap(spacing: 8, runSpacing: 6, children: [
              GlassChip(icon: LucideIcons.flame, label: '$streak day streak'),
              GlassChip(icon: LucideIcons.gamepad2, label: '${p.events.length} games'),
            ]),
            const SizedBox(height: 16),
            Text('Daily game goal \u00b7 $todayXp/50 XP', style: TextStyle(color: white70)),
            const SizedBox(height: 6),
            AppProgressBar((todayXp / 50).clamp(0.0, 1.0).toDouble(), color: AppColors.gold, track: Colors.white24),
            const SizedBox(height: 14),
            Wrap(spacing: 8, runSpacing: 6, children: [
              GlassChip(icon: p.events.isNotEmpty ? LucideIcons.trophy : LucideIcons.lock, label: 'First game', dim: p.events.isEmpty),
              GlassChip(icon: p.perfect > 0 ? LucideIcons.star : LucideIcons.lock, label: 'Perfect round', dim: p.perfect == 0),
              GlassChip(icon: streak >= 7 ? LucideIcons.flame : LucideIcons.lock, label: '7-day streak', dim: streak < 7),
            ]),
            const SizedBox(height: 12),
            Text('XP reflects correct game rounds, with a daily cap. Mistake revision earns no XP. Reading and practice are tracked separately.',
              style: TextStyle(color: white70, fontSize: 12.5, height: 1.4)),
            if (p.attempts.isNotEmpty) ...[
              const SizedBox(height: 14),
              Text('Game performance \u00b7 recorded rounds', style: const TextStyle(fontWeight: FontWeight.w600)),
              for (final mode in GameMode.values) if (p.stats(mode).total > 0) Padding(
                padding: const EdgeInsets.only(top: 10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('${gameLabels[mode]} \u00b7 ${p.stats(mode).correct}/${p.stats(mode).total} correct \u00b7 best combo ${p.stats(mode).bestCombo}'),
                    if (p.latestOutcomes(mode).isNotEmpty) Text('Latest distinct challenges: ${p.latestOutcomes(mode).values.where((v) => v).length} correct \u00b7 ${p.latestOutcomes(mode).values.where((v) => !v).length} to revisit',
                      style: TextStyle(color: white70, fontSize: 12.5)),
                    const SizedBox(height: 4),
                    AppProgressBar(p.stats(mode).correct / p.stats(mode).total, color: AppColors.gold, track: Colors.white24),
                  ],
                ),
              ),
            ],
          ],
        ),
      );
    },
  );
}

/// The play screen for prepared [rounds], for widget tests.
@visibleForTesting
Widget gamePlayForTest(GameMode mode, List<GameRound> rounds) => _GamePlay(mode: mode, rounds: rounds);

class _GamePlay extends ConsumerStatefulWidget {
  const _GamePlay({required this.mode, required this.rounds, this.review = false});
  final bool review;
  final GameMode mode;
  final List<GameRound> rounds;
  @override
  ConsumerState<_GamePlay> createState() => _GamePlayState();
}

class _GamePlayState extends ConsumerState<_GamePlay> {
  final _id = 'game_${DateTime.now().microsecondsSinceEpoch}';
  int _index = 0, _correct = 0, _combo = 0, _bestCombo = 0, _awardedXp = 0;
  String? _selected, _left, _message;
  bool _answered = false, _right = false, _finished = false, _saving = false, _saved = false, _matchMistake = false;
  final _matched = <String>{};
  final _words = <int>[];
  final _outcomes = <String, bool>{};
  final _missed = <GameRound>[];
  Color get accent => gameStyles[widget.mode]!.color;
  GameRound get r => widget.rounds[_index];

  void _judge(bool correct) {
    if (_answered) return;
    _outcomes[r.identity(widget.mode)] = correct;
    if (!correct) _missed.add(r);
    setState(() {
      _answered = true;
      _right = correct;
      if (correct) {
        _correct++;
        _combo++;
        if (_combo > _bestCombo) _bestCombo = _combo;
      } else {
        _combo = 0;
      }
    });
    if (!MediaQuery.disableAnimationsOf(context)) {
      if (correct) {
        HapticFeedback.lightImpact();
      } else {
        HapticFeedback.selectionClick();
      }
    }
  }

  void _choose(String value) {
    if (_answered) return;
    setState(() => _selected = value);
    _judge(value == r.answer);
  }

  void _match(String value) {
    if (_left == null || _answered || _matched.any((k) => r.pairs[k] == value)) return;
    final key = _left!;
    setState(() {
      if (r.pairs[key] == value) {
        _matched.add(key);
        _message = 'Matched!';
      } else {
        _matchMistake = true;
        _message = 'Try that pair again.';
      }
      _left = null;
    });
    if (_matched.length == r.pairs.length) _judge(!_matchMistake);
  }

  Future<void> _save() async {
    if (_saving || _saved) return;
    setState(() => _saving = true);
    try {
      final awarded = await ref.read(gameProgressStoreProvider).record(_id, _correct, widget.rounds.length, mode: widget.mode, combo: _bestCombo, outcomes: _outcomes, review: widget.review);
      if (mounted) {
        ref.invalidate(gameProgressProvider);
        setState(() {
          _saved = true;
          _awardedXp = awarded;
        });
      }
    } catch (_) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Could not save rewards. Retry before leaving.')));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  void _next() {
    if (!_answered) return;
    if (_index == widget.rounds.length - 1) {
      setState(() => _finished = true);
      _save();
      return;
    }
    setState(() {
      _index++;
      _answered = false;
      _right = false;
      _selected = null;
      _left = null;
      _message = null;
      _matchMistake = false;
      _matched.clear();
      _words.clear();
    });
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: flatAppBar(context, title: Text(gameLabels[widget.mode]!)),
    body: SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
        children: _finished ? _finishView(context) : _roundView(context),
      ),
    ),
  );

  List<Widget> _roundView(BuildContext context) => [
    GameBanner(mode: widget.mode, title: 'Round ${_index + 1} of ${widget.rounds.length}'),
    const SizedBox(height: 14),
    Row(children: [
      Icon(LucideIcons.circleCheck, size: 18, color: AppColors.foreground(context, AppColors.green)),
      const SizedBox(width: 6),
      Expanded(child: Text('$_correct correct', style: const TextStyle(fontWeight: FontWeight.w600))),
      if (_combo > 1) PillTag('$_combo combo', bg: AppColors.roseTint, fg: AppColors.terracotta, dot: true),
    ]),
    const SizedBox(height: 10),
    AppProgressBar((_index + (_answered ? 1 : 0)) / widget.rounds.length, color: AppColors.green),
    const SizedBox(height: 22),
    if (!_cardModes.contains(widget.mode) && r.prompt.trim().isNotEmpty) ...[
      Text(learnerQuestionPrompt(r.prompt), key: const ValueKey('game_prompt'),
        style: Theme.of(context).textTheme.headlineSmall, textAlign: TextAlign.center),
      const SizedBox(height: 20),
    ],
    _board(context),
    if (_answered) ...[
      const SizedBox(height: 18),
      ResultTile(
        right: _right,
        title: _right ? 'Correct!' : 'Keep practising',
        children: [
          if (!_right && r.answer.isNotEmpty) Text('Correct answer: ${r.answer}'),
          if (!_right && r.pairs.isNotEmpty) for (final pair in r.pairs.entries) Text('${pair.key} \u2014 ${pair.value}'),
          if (r.hint != r.answer && learnerFeedback(r.hint).isNotEmpty) Text(learnerFeedback(r.hint)),
        ],
      ),
      const SizedBox(height: 14),
      ArrowPillButton(label: _index == widget.rounds.length - 1 ? 'Finish' : 'Next round', onPressed: _next),
    ],
  ];

  List<Widget> _finishView(BuildContext context) {
    final perfect = _correct == widget.rounds.length;
    final xp = widget.review ? 'Revision \u00b7 no XP' : _saved ? '$_awardedXp XP earned' : 'Up to ${GameProgressStore.baseXp(_correct, widget.rounds.length)} XP';
    return [
      PageHero(
        key: const ValueKey('game_finish'),
        colors: AppPalettes.fromAccent(accent),
        icon: perfect ? LucideIcons.trophy : LucideIcons.flag,
        eyebrow: gameLabels[widget.mode],
        title: perfect ? 'Perfect round!' : 'Challenge complete!',
        subtitle: '$_correct of ${widget.rounds.length} rounds correct',
        children: [
          const SizedBox(height: 14),
          GoldBar(_correct / widget.rounds.length),
          const SizedBox(height: 14),
          Wrap(spacing: 8, runSpacing: 8, children: [
            GlassChip(label: xp, icon: LucideIcons.zap),
            GlassChip(label: 'Best combo $_bestCombo', icon: LucideIcons.flame),
          ]),
        ],
      ),
      const SizedBox(height: 18),
      if (_saving)
        const LinearProgressIndicator()
      else if (!_saved)
        ArrowPillButton(label: 'Retry saving XP', onPressed: _save)
      else ...[
        Text('Results saved on this device.', textAlign: TextAlign.center,
          style: TextStyle(color: AppColors.adapt(context, AppColors.muted))),
        const SizedBox(height: 12),
        if (_missed.isNotEmpty) ...[
          GroupedCard(children: [
            GroupedRow(
              icon: LucideIcons.rotateCcw, accent: accent,
              title: 'Retry missed rounds', subtitle: '${_missed.length} to retry \u00b7 no XP',
              onTap: () => Navigator.pushReplacement(
                context,
                MaterialPageRoute<void>(builder: (_) => _GamePlay(mode: widget.mode, rounds: List.of(_missed), review: true)),
              ),
            ),
          ]),
          const SizedBox(height: 12),
        ],
        ArrowPillButton(label: 'Back to games', onPressed: () => Navigator.pop(context)),
      ],
    ];
  }

  Widget _board(BuildContext context) {
    switch (widget.mode) {
      case GameMode.matching:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(_message ?? 'Select a word, then its matching meaning.'),
            const SizedBox(height: 8),
            Text('${_matched.length} / ${r.pairs.length} pairs connected'),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    children: [
                      for (final word in r.pairs.keys)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: OutlinedButton(
                            style: OutlinedButton.styleFrom(
                              minimumSize: const Size.fromHeight(48),
                              backgroundColor: _matched.contains(word)
                                  ? AppColors.adapt(context, AppColors.greenTint)
                                  : _left == word
                                      ? AppColors.adapt(context, AppColors.roseTint)
                                      : null,
                            ),
                            onPressed: _answered || _matched.contains(word) ? null : () => setState(() => _left = word),
                            child: Text(word),
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    children: [
                      for (final value in r.options)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: OutlinedButton(
                            style: OutlinedButton.styleFrom(
                              minimumSize: const Size.fromHeight(48),
                              backgroundColor: _matched.any((k) => r.pairs[k] == value) ? AppColors.adapt(context, AppColors.greenTint) : null,
                            ),
                            onPressed: _left == null || _matched.any((k) => r.pairs[k] == value) ? null : () => _match(value),
                            child: Text(value),
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ],
        );
      case GameMode.memory:
        return MemoryBoard(key: ValueKey('memory-$_index'), round: r, accent: accent, onResult: _judge);
      case GameMode.wordSearch:
        return WordSearchBoard(key: ValueKey('search-$_index'), round: r, accent: accent, onResult: _judge);
      case GameMode.scramble:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('Your word \u00b7 ${_words.length}/${r.options.length} letters', textAlign: TextAlign.center),
            const SizedBox(height: 12),
            SurfaceCard(border: accent, child: Wrap(alignment: WrapAlignment.center, spacing: 8, runSpacing: 8, children: [
              if (_words.isEmpty) const Text('Tap letters below to build the word.'),
              for (final i in _words) InputChip(label: Text(r.options[i]), onDeleted: _answered ? null : () => setState(() => _words.remove(i))),
            ])),
            const SizedBox(height: 20),
            Wrap(alignment: WrapAlignment.center, spacing: 8, runSpacing: 8, children: [
              for (var i = 0; i < r.options.length; i++) SizedBox(width: 58, child: GameTile(label: r.options[i], accent: accent, selected: _words.contains(i), onTap: _answered || _words.contains(i) ? null : () => setState(() => _words.add(i)))),
            ]),
            const SizedBox(height: 16),
            FilledButton(onPressed: _answered || _words.length != r.options.length ? null : () => _judge(_words.map((i) => r.options[i]).join() == r.answer), child: const Text('Check word')),
          ],
        );
      case GameMode.proverbs:
      case GameMode.idioms:
      case GameMode.roots:
        final lines = r.prompt.split('\n');
        final question = lines.length > 1 ? lines.first : 'What does this proverb mean?';
        final saying = lines.length > 1 ? lines.skip(1).join('\n') : r.prompt;
        return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          TexturedCard(
            key: const ValueKey('game_proverb'),
            colors: AppPalettes.fromAccent(accent), radius: 24,
            semanticLabel: '$question $saying',
            child: ExcludeSemantics(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                Icon(gameStyles[widget.mode]!.icon, size: 22, color: Colors.white.withValues(alpha: .9)),
                const SizedBox(width: 8),
                Expanded(child: Text(question.toUpperCase(), style: TextStyle(
                  color: Colors.white.withValues(alpha: .85), fontSize: 12, fontWeight: FontWeight.w700, letterSpacing: 1.1))),
              ]),
              const SizedBox(height: 12),
              Text(saying, style: (widget.mode == GameMode.roots ? Theme.of(context).textTheme.titleLarge : Theme.of(context).textTheme.headlineSmall)?.copyWith(
                color: Colors.white, fontWeight: FontWeight.w700, height: 1.25)),
            ])),
          ),
          const SizedBox(height: 16),
          for (var i = 0; i < r.options.length; i++) Padding(padding: const EdgeInsets.only(bottom: 10), child: _choice(r.options[i], i)),
        ]);
      case GameMode.sentences:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text('Your sentence'), const SizedBox(height: 8),
            SurfaceCard(child: Wrap(spacing: 6, children: [
              if (_words.isEmpty) const Text('Tap words to build the sentence.'),
              for (final w in _words) InputChip(label: Text(r.options[w]), onDeleted: _answered ? null : () => setState(() => _words.remove(w))),
            ])), const SizedBox(height: 12),
            Wrap(spacing: 8, runSpacing: 8, children: [
              for (var i = 0; i < r.options.length; i++) ActionChip(label: Text(r.options[i]), onPressed: _answered || _words.contains(i) ? null : () => setState(() => _words.add(i))),
            ]),
            const SizedBox(height: 12), FilledButton(onPressed: _answered || _words.length != r.options.length ? null : () => _judge(_words.map((i) => r.options[i]).join(' ') == r.answer), child: const Text('Check sentence')),
          ],
        );
      case GameMode.bubbles:
        return LayoutBuilder(
          builder: (context, c) {
            final size = (c.maxWidth / 2 - 12).clamp(80.0, 150.0).toDouble();
            return Wrap(
              alignment: WrapAlignment.center,
              spacing: 12,
              runSpacing: 12,
              children: [
                for (final w in r.options)
                  Semantics(
                    button: true,
                    label: w,
                    child: InkWell(
                      customBorder: const CircleBorder(),
                      onTap: _answered ? null : () => _choose(w),
                      child: AnimatedScale(
                        scale: _selected == w ? .91 : 1.0,
                        duration: MediaQuery.disableAnimationsOf(context) ? Duration.zero : const Duration(milliseconds: 180),
                        child: AnimatedContainer(
                          duration: MediaQuery.disableAnimationsOf(context) ? Duration.zero : const Duration(milliseconds: 220),
                          width: size,
                          height: size,
                          alignment: Alignment.center,
                          padding: const EdgeInsets.all(9),
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: _answered && w == r.answer
                                ? AppColors.green
                                : _selected == w
                                    ? AppColors.terracotta
                                    : AppColors.adapt(context, AppColors.greenTint),
                            border: Border.all(color: AppColors.green, width: 2),
                            boxShadow: const [BoxShadow(color: Color(0x33000000), offset: Offset(0, 5), blurRadius: 6)],
                          ),
                          child: Text(
                            w,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: _answered && (w == r.answer || w == _selected) ? Colors.white : AppColors.adapt(context, AppColors.ink),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            );
          },
        );
      default:
        return Column(
          children: [
            for (final w in r.options)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: SurfaceCard(
                  color: _answered && w == r.answer ? AppColors.greenTint : _selected == w ? AppColors.roseTint : AppColors.surface,
                  onTap: _answered ? null : () => _choose(w),
                  child: Text(w),
                ),
              ),
          ],
        );
    }
  }

  Widget _choice(String value, int index) => AnswerTile(
    label: value, index: index,
    look: !_answered ? AnswerLook.idle : value == r.answer ? AnswerLook.correct : value == _selected ? AnswerLook.wrong : AnswerLook.faded,
    onTap: _answered ? null : () => _choose(value),
  );
}