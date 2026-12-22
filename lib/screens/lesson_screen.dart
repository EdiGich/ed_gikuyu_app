import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../grammar_path/grammar_path_data.dart';
import '../learning/learner_path.dart';
import '../learning/learning_navigation.dart';
import '../lessons/reading_position.dart';
import '../lessons/study_content.dart';
import '../theme/app_theme.dart';
import '../widgets/common.dart';
import '../widgets/credit_card.dart';
import '../widgets/cultural_icons.dart';
import '../widgets/ui_kit.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'games_screen.dart';
import 'practice_screen.dart';

/// Opens a curriculum lesson by id. Page numbers are 1-based reading positions.
Future<void> openLesson(BuildContext context, String lessonId, {int? page}) =>
    Navigator.push(context, MaterialPageRoute<void>(builder: (_) => LessonScreen(lessonId: lessonId, initialPage: page)));

/// One curriculum lesson: goal and tip, a card per word or sentence, a quick
/// check built from the lesson's own items, then next steps.
class LessonScreen extends ConsumerStatefulWidget {
  const LessonScreen({super.key, required this.lessonId, this.initialPage});
  final String lessonId;

  /// 1-based page to resume at, as saved in reading positions.
  final int? initialPage;
  @override
  ConsumerState<LessonScreen> createState() => _LessonScreenState();
}

class _LessonScreenState extends ConsumerState<LessonScreen> {
  PageController? _controller;
  int _page = 0;
  bool _saveWarning = false;
  late final Future<int?> _resume = ref.read(readingPositionsProvider).get(widget.lessonId);

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  void _go(int page) {
    final c = _controller;
    if (c == null || !c.hasClients) return;
    if (MediaQuery.disableAnimationsOf(context)) {
      c.jumpToPage(page);
    } else {
      c.animateToPage(page, duration: const Duration(milliseconds: 220), curve: Curves.easeOut);
    }
  }

  Future<void> _savePosition(int page) async {
    try {
      await ref.read(readingPositionsProvider).save(widget.lessonId, page);
      if (mounted) ref.invalidate(readingSnapshotProvider);
    } catch (_) {
      if (mounted && !_saveWarning) setState(() => _saveWarning = true);
    }
  }

  @override
  Widget build(BuildContext context) => ref.watch(learnerPathProvider).when(
    loading: () => const Scaffold(body: Center(child: CircularProgressIndicator())),
    error: (_, __) => Scaffold(appBar: AppBar(), body: Center(child: TextButton(
      onPressed: () => ref.invalidate(learnerPathProvider), child: const Text('Could not load lessons. Retry')))),
    data: (path) {
      final lesson = path.lesson(widget.lessonId);
      final unit = path.unitOf(widget.lessonId);
      if (lesson == null || unit == null) return Scaffold(appBar: AppBar(), body: const Center(child: Text('Lesson unavailable.')));
      final last = lesson.pageCount - 1;
      _controller ??= PageController(initialPage: _page = (widget.initialPage ?? 1).clamp(1, last).toInt() - 1);
      final itemIndex = _page - 1;
      return Scaffold(
        appBar: flatAppBar(context,
          title: Text(lesson.title, maxLines: 1, overflow: TextOverflow.ellipsis),
          actions: [
            IconButton(tooltip: 'Ask Mũrutani about this', icon: const MugumoIcon(),
              onPressed: () => askTutor(context, ref, _tutorQuestion(lesson, itemIndex >= 0 && itemIndex < lesson.items.length ? lesson.items[itemIndex] : null))),
          ],
        ),
        body: Column(children: [
          Padding(padding: const EdgeInsets.fromLTRB(24, 0, 24, 10), child: AppProgressBar(_page / last, color: AppColors.green)),
          Expanded(child: PageView.builder(
            controller: _controller,
            itemCount: lesson.pageCount,
            onPageChanged: (page) {
              setState(() => _page = page);
              if (page > 0 && page < last) _savePosition(page + 1);
            },
            itemBuilder: (_, index) {
              if (index == 0) return _intro(unit, lesson, last);
              if (index <= lesson.items.length) {
                return _ItemCard(key: ValueKey('${lesson.id}:$index'), item: lesson.items[index - 1], position: index, count: lesson.items.length,
                  colors: AppPalettes.pick(unit.number - 1));
              }
              if (index == lesson.items.length + 1) {
                return _QuickCheck(key: ValueKey('${lesson.id}:check'), lesson: lesson, unit: unit,
                  onDone: () => ref.read(grammarProgressProvider.notifier).setMany([lesson.id], true));
              }
              return _finish(path, unit, lesson);
            },
          )),
          SafeArea(top: false, child: Padding(padding: const EdgeInsets.fromLTRB(16, 4, 16, 8), child: Row(children: [
            IconButton.outlined(tooltip: 'Back', onPressed: _page == 0 ? null : () => _go(_page - 1), icon: const SpearBackIcon(size: 22)),
            Expanded(child: Center(child: FittedBox(fit: BoxFit.scaleDown, child: Text('${_page + 1} / ${lesson.pageCount}',
              style: TextStyle(color: AppColors.adapt(context, AppColors.muted), fontWeight: FontWeight.w600))))),
            Flexible(child: FilledButton.icon(
              style: FilledButton.styleFrom(backgroundColor: AppColors.green, foregroundColor: Colors.white, shape: const StadiumBorder(),
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12)),
              onPressed: _page == last ? null : () => _go(_page + 1), icon: const Icon(LucideIcons.arrowRight, size: 18), label: const Text('Next'))),
          ]))),
        ]),
      );
    },
  );

  String _tutorQuestion(LearnerLesson lesson, LearnerItem? item) {
    final focus = item ?? (lesson.items.isEmpty ? null : lesson.items.first);
    final text = item == null
        ? 'Help me with the Gĩkũyũ lesson “${lesson.title}”: ${lesson.objective}'
        : 'In the lesson “${lesson.title}”, explain “${item.kikuyu}” (${item.english}) and give me a similar example.';
    final ref = focus?.slideRef;
    if (ref == null) return text;
    final parts = ref.split(':');
    final slide = int.tryParse(parts.last);
    return slide == null ? text : '$text ${grammarReference(parts.first, slide)}';
  }

  Widget _intro(LearnerUnit unit, LearnerLesson lesson, int last) {
    final t = Theme.of(context).textTheme;
    final lines = lesson.credit != null || unit.id == 'stories';
    return ListView(padding: const EdgeInsets.fromLTRB(20, 8, 20, 24), children: [
      PageHero(
        key: const ValueKey('lesson_hero'),
        colors: AppPalettes.pick(unit.number - 1),
        icon: lines ? LucideIcons.bookOpenText : LucideIcons.graduationCap,
        eyebrow: 'Unit ${unit.number} \u00b7 ${unit.title}',
        title: lesson.title,
        children: [
          const SizedBox(height: 14),
          Wrap(spacing: 8, runSpacing: 8, children: [
            GlassChip(label: '${lesson.items.length} ${lines ? 'lines' : 'words and phrases'}', icon: LucideIcons.layers),
            const GlassChip(label: 'Quick check', icon: LucideIcons.circleCheck),
            const GlassChip(label: 'Offline', icon: LucideIcons.wifiOff),
          ]),
        ],
      ),
      const SizedBox(height: 16),
      RaisedTile(color: AppColors.greenTint, accent: AppColors.green, child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const IconBubble(LucideIcons.target, color: AppColors.green, size: 40),
        const SizedBox(width: 12),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Eyebrow('Goal', color: AppColors.green),
          const SizedBox(height: 4),
          Text(lesson.objective, style: t.titleMedium),
        ])),
      ])),
      const SizedBox(height: 12),
      RaisedTile(child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const IconBubble(LucideIcons.lightbulb, color: AppColors.gold, size: 40),
        const SizedBox(width: 12),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Eyebrow('Tip'),
          const SizedBox(height: 4),
          Text(lesson.tip, style: const TextStyle(fontSize: 16, height: 1.5)),
        ])),
      ])),
      if (lesson.credit != null) ...[
        const SizedBox(height: 12),
        CreditCard(credit: lesson.credit!),
      ],
      const SizedBox(height: 20),
      FutureBuilder<int?>(future: _resume, builder: (_, snapshot) {
        final saved = snapshot.data;
        return saved != null && saved > 1 && saved <= last
            ? Padding(padding: const EdgeInsets.only(bottom: 10), child: OutlinedButton.icon(
                style: OutlinedButton.styleFrom(shape: const StadiumBorder(), minimumSize: const Size.fromHeight(50)),
                onPressed: () => _go(saved - 1), icon: const Icon(LucideIcons.bookmark), label: Text('Resume at card ${saved - 1}')))
            : const SizedBox.shrink();
      }),
      ArrowPillButton(label: 'Start lesson', onPressed: () => _go(1)),
      if (_saveWarning) const Padding(padding: EdgeInsets.only(top: 12),
        child: Text('Your place in this lesson could not be saved. Lesson completion is saved separately.')),
    ]);
  }

  Widget _finish(LearnerPath path, LearnerUnit unit, LearnerLesson lesson) {
    final learned = ref.watch(grammarProgressProvider).contains(lesson.id);
    final all = path.lessons;
    final at = all.indexWhere((l) => l.id == lesson.id);
    final next = at >= 0 && at + 1 < all.length ? all[at + 1] : null;
    final study = ref.watch(studyContentProvider).valueOrNull;
    final hasPractice = study != null && lesson.sources.any((s) => study.questionsFor(s).isNotEmpty);
    return ListView(padding: const EdgeInsets.fromLTRB(20, 8, 20, 24), children: [
      PageHero(
        key: const ValueKey('lesson_finish'),
        icon: LucideIcons.partyPopper,
        eyebrow: 'Lesson complete',
        title: 'You finished \u201c${lesson.title}\u201d',
        subtitle: learned ? 'Saved as learned.' : 'Not marked as learned yet.',
      ),
      const SizedBox(height: 18),
      if (next != null) ...[
        ArrowPillButton(
          label: 'Next: ${next.title}',
          onPressed: () => Navigator.pushReplacement(context, MaterialPageRoute<void>(builder: (_) => LessonScreen(lessonId: next.id)))),
        const SizedBox(height: 20),
      ],
      const KenteHeading('Keep going'),
      const SizedBox(height: 12),
      GroupedCard(children: [
        GroupedRow(
          icon: learned ? LucideIcons.undo2 : LucideIcons.check, accent: AppColors.green,
          title: learned ? 'Learned (undo)' : 'Mark as learned',
          onTap: () => ref.read(grammarProgressProvider.notifier).toggle(lesson.id)),
        if (hasPractice) GroupedRow(
          icon: LucideIcons.zap, title: 'Practise more', subtitle: 'Questions from this lesson',
          onTap: () => Navigator.push(context, MaterialPageRoute<void>(builder: (_) => PracticeScreen(topicId: lesson.id, standalone: true)))),
        if (lesson.sources.isNotEmpty) GroupedRow(
          icon: LucideIcons.gamepad2, accent: AppColors.gold, title: 'Play games', subtitle: 'Games with these words',
          onTap: () => Navigator.push(context, MaterialPageRoute<void>(builder: (_) => GamesScreen(topicIds: lesson.sources.toSet())))),
        GroupedRow(
          glyph: const MugumoIcon(), accent: AppColors.green, title: 'Ask M\u0169rutani', subtitle: 'Your AI tutor',
          onTap: () => askTutor(context, ref, _tutorQuestion(lesson, null))),
      ]),
      const SizedBox(height: 12),
      TextButton(onPressed: () => Navigator.pop(context), child: Text('Back to ${unit.title}')),
    ]);
  }
}

class _ItemCard extends StatelessWidget {
  const _ItemCard({super.key, required this.item, required this.position, required this.count, required this.colors});
  final LearnerItem item;
  final int position, count;
  final List<Color> colors;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final label = TextStyle(color: Colors.white.withValues(alpha: .8), fontSize: 12, fontWeight: FontWeight.w700, letterSpacing: 1.1);
    return ListView(padding: const EdgeInsets.fromLTRB(20, 8, 20, 24), children: [
      Align(alignment: Alignment.centerLeft, child: PillTag('Card $position of $count')),
      const SizedBox(height: 14),
      TexturedCard(
        key: const ValueKey('lesson_item'),
        colors: colors,
        padding: const EdgeInsets.fromLTRB(22, 22, 22, 26),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('G\u0128K\u0168Y\u0168', style: label),
          const SizedBox(height: 10),
          SelectableText(item.kikuyu, style: t.headlineSmall?.copyWith(color: Colors.white, fontWeight: FontWeight.w700, height: 1.3)),
        ]),
      ),
      const SizedBox(height: 12),
      RaisedTile(accent: AppColors.green, padding: const EdgeInsets.all(18), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Eyebrow('English', color: AppColors.green),
        const SizedBox(height: 6),
        SelectableText(item.english, style: const TextStyle(fontSize: 18, height: 1.4)),
        if (item.note != null) ...[
          const SizedBox(height: 12),
          Text(item.note!, style: TextStyle(color: AppColors.adapt(context, AppColors.muted))),
        ],
      ])),
      const SizedBox(height: 16),
      Row(mainAxisAlignment: MainAxisAlignment.center, children: [
        Icon(LucideIcons.mic, size: 16, color: AppColors.adapt(context, AppColors.muted)),
        const SizedBox(width: 6),
        Flexible(child: Text('Say it aloud, then swipe or tap Next.', textAlign: TextAlign.center,
          style: TextStyle(color: AppColors.adapt(context, AppColors.muted)))),
      ]),
    ]);
  }
}

/// Up to five meaning questions built from the lesson's own items. Wrong
/// options come from other items in the same lesson, then the same unit.
class QuickCheckQuestion {
  const QuickCheckQuestion(this.prompt, this.answer, this.options);
  final String prompt, answer;
  final List<String> options;
}

List<QuickCheckQuestion> buildQuickCheck(LearnerLesson lesson, LearnerUnit unit, {Random? random, int limit = 5}) {
  final rng = random ?? Random();
  final pool = <String, String>{};
  for (final item in [...lesson.items, for (final l in unit.lessons) ...l.items]) {
    pool.putIfAbsent(item.english, () => item.kikuyu);
  }
  final items = [...lesson.items]..shuffle(rng);
  final seen = <String>{};
  final questions = <QuickCheckQuestion>[];
  for (final item in items) {
    if (!seen.add(item.english)) continue;
    final wrong = pool.keys.where((e) => e != item.english).toList()..shuffle(rng);
    // Prefer distractors from this lesson, so the choice tests this lesson's words.
    final own = {for (final i in lesson.items) i.english};
    wrong.sort((a, b) => (own.contains(b) ? 1 : 0) - (own.contains(a) ? 1 : 0));
    if (wrong.length < 2) continue;
    final options = [item.english, ...wrong.take(3)]..shuffle(rng);
    questions.add(QuickCheckQuestion(item.kikuyu, item.english, options));
    if (questions.length == limit) break;
  }
  return questions;
}

class _QuickCheck extends StatefulWidget {
  const _QuickCheck({super.key, required this.lesson, required this.unit, required this.onDone});
  final LearnerLesson lesson;
  final LearnerUnit unit;
  final VoidCallback onDone;
  @override
  State<_QuickCheck> createState() => _QuickCheckState();
}

class _QuickCheckState extends State<_QuickCheck> with AutomaticKeepAliveClientMixin {
  late List<QuickCheckQuestion> _questions = buildQuickCheck(widget.lesson, widget.unit);
  final _answers = <int, String>{};

  @override
  bool get wantKeepAlive => true;

  void _answer(int index, String option) {
    if (_answers.containsKey(index)) return;
    setState(() => _answers[index] = option);
    if (_answers.length == _questions.length) widget.onDone();
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final t = Theme.of(context).textTheme;
    final correct = _answers.entries.where((e) => _questions[e.key].answer == e.value).length;
    final done = _questions.isNotEmpty && _answers.length == _questions.length;
    return ListView(padding: const EdgeInsets.fromLTRB(20, 8, 20, 24), children: [
      const Eyebrow('Quick check'),
      const SizedBox(height: 6),
      Text('What does it mean?', style: t.headlineSmall),
      const SizedBox(height: 6),
      const Align(alignment: Alignment.centerLeft, child: SizedBox(width: 55, child: KenteStripe())),
      const SizedBox(height: 18),
      if (_questions.isEmpty) const Text('No quick check for this lesson. Tap Next to finish.'),
      for (var i = 0; i < _questions.length; i++) Padding(
        padding: const EdgeInsets.only(bottom: 22),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Container(
              width: 28, height: 28, alignment: Alignment.center,
              decoration: const BoxDecoration(shape: BoxShape.circle, color: AppColors.terracotta),
              child: Text('${i + 1}', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 13)),
            ),
            const SizedBox(width: 10),
            Expanded(child: Padding(padding: const EdgeInsets.only(top: 2),
              child: Text(_questions[i].prompt, style: t.titleMedium?.copyWith(fontWeight: FontWeight.w700)))),
          ]),
          const SizedBox(height: 10),
          for (var k = 0; k < _questions[i].options.length; k++)
            Padding(padding: const EdgeInsets.only(bottom: 8), child: _option(i, k, _questions[i].options[k])),
        ]),
      ),
      if (done) ...[
        ResultTile(
          right: correct == _questions.length,
          title: '$correct of ${_questions.length} correct',
          children: [Text(correct == _questions.length ? 'Lesson learned!' : 'Lesson saved as learned. Review the cards you missed.')],
        ),
        TextButton(onPressed: () => setState(() { _answers.clear(); _questions = buildQuickCheck(widget.lesson, widget.unit); }),
          child: const Text('Try again')),
      ],
    ]);
  }

  Widget _option(int index, int position, String option) {
    final chosen = _answers[index];
    final answer = _questions[index].answer;
    final look = chosen == null ? AnswerLook.idle
        : option == answer ? AnswerLook.correct
        : option == chosen ? AnswerLook.wrong : AnswerLook.faded;
    return AnswerTile(label: option, index: position, look: look,
      onTap: chosen == null ? () => _answer(index, option) : null);
  }
}
