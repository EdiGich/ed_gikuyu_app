import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../games/game_content.dart';
import '../games/game_progress.dart';
import '../games/game_visuals.dart';
import '../games/puzzle_boards.dart';
import '../proverbs/proverbs_data.dart';
import '../learning/learning_providers.dart';
import '../lessons/learner_content.dart';
import '../lessons/study_content.dart';
import '../theme/app_theme.dart';
import '../widgets/common.dart';
import 'practice_screen.dart';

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
};

class GamesScreen extends ConsumerWidget {
  const GamesScreen({super.key, this.embedded = false, this.topicIds});
  final bool embedded;
  final Set<String>? topicIds;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final proverbState = topicIds == null ? ref.watch(proverbsProvider) : null;
    final proverbs = proverbState?.valueOrNull ?? const <Proverb>[];
    return Scaffold(
      appBar: embedded ? null : AppBar(title: Text(topicIds == null ? 'Learning games' : 'Stage challenge')),
      body: ref.watch(studyContentProvider).when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, __) => Center(child: TextButton(onPressed: () => ref.invalidate(studyContentProvider), child: const Text('Retry loading offline games'))),
        data: (study) {
          final available = {for (final mode in GameMode.values) if (buildGameRounds(study, mode, topicIds: topicIds, proverbs: proverbs, limit: 1, random: Random(42)).isNotEmpty) mode};
          const groups = <String, List<GameMode>>{
            'Vocabulary arcade': [GameMode.bubbles, GameMode.matching, GameMode.memory, GameMode.translation],
            'Word workshop': [GameMode.spelling, GameMode.wordSearch, GameMode.scramble],
            'Build your language': [GameMode.sentences, GameMode.grammar, GameMode.nounClasses, GameMode.prefixes],
            'Stories & culture': [GameMode.stories, GameMode.proverbs],
          };
          return ListView(
            padding: const EdgeInsets.all(20),
            children: [
              const ScreenHeader(eyebrow: 'Play offline', title: 'Choose your challenge.', subtitle: 'Build your skills one round at a time. No internet needed.'),
              const GameRewardsCard(),
              const SizedBox(height: 16),
              if (embedded) ...[
                FilledButton.icon(
                  onPressed: () => Navigator.push(context, MaterialPageRoute<void>(builder: (_) => const PracticeScreen(standalone: true))),
                  icon: const Icon(Icons.bolt),
                  label: const Text('Practice & revision'),
                ),
                const SizedBox(height: 16),
              ],
              if (available.isEmpty) const Text('No suitable games for this topic yet. Try practice or the full Play section.'),
              for (final group in groups.entries) if (group.value.any(available.contains)) ...[
                Text(group.key, style: Theme.of(context).textTheme.titleLarge),
                const SizedBox(height: 10),
                for (final mode in group.value.where(available.contains)) ...[
                  GameBanner(mode: mode, title: gameLabels[mode]!, onTap: () => _launch(context, ref, study, mode, proverbs)),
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

  Future<void> _launch(BuildContext context, WidgetRef ref, StudyContent study, GameMode mode, List<Proverb> proverbs) async {
    final recommended = ref.read(gameProgressProvider).valueOrNull?.recommendedRounds(mode) ?? 5;
    final count = await showModalBottomSheet<int>(
      context: context,
      builder: (sheet) => SafeArea(
        child: ListView(
          shrinkWrap: true,
          padding: const EdgeInsets.all(20),
          children: [
            Text(gameLabels[mode]!, style: Theme.of(sheet).textTheme.headlineSmall),
            Text(gameStyles[mode]!.description), const SizedBox(height: 10),
            const Text('Choose a session length.'),
            for (final entry in const [(3, 'Quick'), (5, 'Standard'), (10, 'Extended')])
              ListTile(
                title: Text(entry.$2),
                subtitle: Text('Up to ${entry.$1} rounds${entry.$1 == recommended ? ' \u00b7 suggested' : ''}'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => Navigator.pop(sheet, entry.$1),
              ),
          ],
        ),
      ),
    );
    if (count == null || !context.mounted) return;
    var difficulty = GameDifficulty.standard;
    if (const {GameMode.memory, GameMode.wordSearch, GameMode.scramble}.contains(mode)) {
      final selected = await showModalBottomSheet<GameDifficulty>(
        context: context,
        builder: (sheet) => SafeArea(
          child: ListView(
            shrinkWrap: true,
            padding: const EdgeInsets.all(20),
            children: [
              Text('Choose difficulty', style: Theme.of(sheet).textTheme.headlineSmall),
              for (final level in GameDifficulty.values) ListTile(
                title: Text(switch (level) { GameDifficulty.easy => 'Easy', GameDifficulty.standard => 'Standard', GameDifficulty.hard => 'Hard' }),
                subtitle: Text(mode == GameMode.memory ? '${2 + level.index} pairs per board' : level == GameDifficulty.easy ? 'Shorter words' : level == GameDifficulty.hard ? 'Longer words${mode == GameMode.wordSearch ? ' \u00b7 larger grid' : ''}' : 'Mixed word lengths'),
                enabled: buildGameRounds(study, mode, topicIds: topicIds, proverbs: proverbs, limit: 1, random: Random(42), difficulty: level).isNotEmpty,
                trailing: const Icon(Icons.chevron_right), onTap: () => Navigator.pop(sheet, level),
              ),
            ],
          ),
        ),
      );
      if (selected == null || !context.mounted) return;
      difficulty = selected;
    }
    final rounds = buildGameRounds(study, mode, topicIds: topicIds, limit: count, proverbs: proverbs, difficulty: difficulty);
    if (rounds.isEmpty) { ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Not enough examples for this game in this selection. Try another game.'))); return; }
    Navigator.push(context, MaterialPageRoute<void>(builder: (_) => _GamePlay(mode: mode, rounds: rounds)));
  }

  static Future<void> launchGame(BuildContext context, WidgetRef ref, StudyContent study, GameMode mode, List<Proverb> proverbs, {Set<String>? topicIds}) async {
    final recommended = ref.read(gameProgressProvider).valueOrNull?.recommendedRounds(mode) ?? 5;
    final count = await showModalBottomSheet<int>(
      context: context,
      builder: (sheet) => SafeArea(
        child: ListView(
          shrinkWrap: true,
          padding: const EdgeInsets.all(20),
          children: [
            Text(gameLabels[mode]!, style: Theme.of(sheet).textTheme.headlineSmall),
            const Text('Choose a session length.'),
            for (final entry in const [(3, 'Quick'), (5, 'Standard'), (10, 'Extended')])
              ListTile(
                title: Text(entry.$2),
                subtitle: Text('Up to ${entry.$1} rounds${entry.$1 == recommended ? ' \u00b7 suggested' : ''}'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => Navigator.pop(sheet, entry.$1),
              ),
          ],
        ),
      ),
    );
    if (count == null || !context.mounted) return;
    final rounds = buildGameRounds(study, mode, topicIds: topicIds, limit: count, proverbs: proverbs);
    if (rounds.isEmpty) { ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Not enough examples for this game in this selection. Try another game.'))); return; }
    Navigator.push(context, MaterialPageRoute<void>(builder: (_) => _GamePlay(mode: mode, rounds: rounds)));
  }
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
      return SurfaceCard(
        color: AppColors.greenTint,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Eyebrow('Learning rewards', color: AppColors.green),
            const SizedBox(height: 8),
            Wrap(spacing: 18, runSpacing: 8, children: [
              Text('Level ${p.level} \u00b7 $xp XP', style: Theme.of(context).textTheme.titleLarge),
              Text('$streak day streak'),
              Text('${p.events.length} games'),
            ]),
            const SizedBox(height: 12),
            Text('Daily game goal \u00b7 $todayXp/50 XP'),
            const SizedBox(height: 6),
            AppProgressBar((todayXp / 50).clamp(0.0, 1.0).toDouble(), color: AppColors.green),
            const SizedBox(height: 12),
            Wrap(spacing: 8, runSpacing: 6, children: [
              Chip(avatar: Icon(p.events.isNotEmpty ? Icons.emoji_events : Icons.lock_outline, size: 18), label: const Text('First game')),
              Chip(avatar: Icon(p.perfect > 0 ? Icons.star : Icons.lock_outline, size: 18), label: const Text('Perfect round')),
              Chip(avatar: Icon(streak >= 7 ? Icons.local_fire_department : Icons.lock_outline, size: 18), label: const Text('7-day streak')),
            ]),
            const Text('XP reflects correct game rounds, with a daily cap. Mistake revision earns no XP. Reading and practice are tracked separately.'),
            if (p.attempts.isNotEmpty) ...[
              const SizedBox(height: 12),
              const Text('Game performance \u00b7 recorded rounds'),
              for (final mode in GameMode.values) if (p.stats(mode).total > 0) Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('${gameLabels[mode]} \u00b7 ${p.stats(mode).correct}/${p.stats(mode).total} correct \u00b7 best combo ${p.stats(mode).bestCombo}'),
                    if (p.latestOutcomes(mode).isNotEmpty) Text('Latest distinct challenges: ${p.latestOutcomes(mode).values.where((v) => v).length} correct \u00b7 ${p.latestOutcomes(mode).values.where((v) => !v).length} to revisit'),
                    AppProgressBar(p.stats(mode).correct / p.stats(mode).total, color: AppColors.green),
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
  int _index = 0, _correct = 0;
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
      final awarded = await ref.read(gameProgressStoreProvider).record(_id, _correct, widget.rounds.length, mode: widget.mode, combo: 0, outcomes: _outcomes, review: widget.review);
      if (mounted) {
        ref.invalidate(gameProgressProvider);
        setState(() {
          _saved = true;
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
    appBar: AppBar(title: Text(gameLabels[widget.mode]!)),
    body: SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          if (_finished) ...[
            Icon(_correct == widget.rounds.length ? Icons.emoji_events : Icons.flag_circle, color: accent, size: 76),
            const SizedBox(height: 12),
            Text('Challenge complete!', style: Theme.of(context).textTheme.headlineMedium, textAlign: TextAlign.center),
            const SizedBox(height: 16),
            SurfaceCard(
              child: Column(
                children: [
                  Text('$_correct of ${widget.rounds.length} rounds correct', textAlign: TextAlign.center),
                  const SizedBox(height: 8),
                  AppProgressBar(_correct / widget.rounds.length, color: accent),
                  const SizedBox(height: 12),
                  Text('Best combo: 0'),
                  Text(widget.review ? 'Revision \u00b7 no XP awarded' : _saved ? 'Rewards saved on this device.' : 'Up to ${GameProgressStore.baseXp(_correct, widget.rounds.length)} XP', style: Theme.of(context).textTheme.headlineSmall),
                ],
              ),
            ),
            const SizedBox(height: 16),
            if (_saving)
              const LinearProgressIndicator()
            else if (!_saved)
              FilledButton(onPressed: _save, child: const Text('Retry saving XP'))
            else ...[
              const Text('Results saved on this device.', textAlign: TextAlign.center),
              if (_missed.isNotEmpty)
                OutlinedButton.icon(
                  onPressed: () => Navigator.pushReplacement(
                    context,
                    MaterialPageRoute<void>(builder: (_) => _GamePlay(mode: widget.mode, rounds: List.of(_missed), review: true)),
                  ),
                  icon: const Icon(Icons.refresh),
                  label: const Text('Retry missed rounds \u00b7 no XP'),
                ),
              FilledButton(onPressed: () => Navigator.pop(context), child: const Text('Back to games')),
            ],
          ] else ...[
            GameBanner(mode: widget.mode, title: 'Round ${_index + 1} of ${widget.rounds.length}'),
            const SizedBox(height: 16),
            Row(children: [Expanded(child: Text('$_correct correct')), if (_correct > 1) Chip(avatar: const Icon(Icons.local_fire_department_outlined), label: Text('$_correct combo'))]),
            const SizedBox(height: 20),
            _board(context),
            if (_answered) ...[
              const SizedBox(height: 18),
              SurfaceCard(
                color: _right ? AppColors.greenTint : AppColors.roseTint,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(_right ? 'Correct!' : 'Keep practising', style: Theme.of(context).textTheme.titleMedium),
                    if (!_right && r.answer.isNotEmpty) Text('Correct answer: ${r.answer}'),
                    if (!_right && r.pairs.isNotEmpty) for (final pair in r.pairs.entries) Text('${pair.key} \u2014 ${pair.value}'),
                    if (r.hint != r.answer && learnerFeedback(r.hint).isNotEmpty) Text(learnerFeedback(r.hint)),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              FilledButton(onPressed: _next, child: Text(_index == widget.rounds.length - 1 ? 'Finish' : 'Next round')),
            ],
          ],
        ],
      ),
    ),
  );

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
        return Column(children: [
          Icon(Icons.format_quote, size: 56, color: accent),
          const SizedBox(height: 12),
          for (final value in r.options) Padding(padding: const EdgeInsets.only(bottom: 10), child: _choice(value)),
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

  Widget _choice(String value) => OutlinedButton(
    style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(56)),
    onPressed: _answered ? null : () => _choose(value),
    child: Text(value, textAlign: TextAlign.center),
  );
}