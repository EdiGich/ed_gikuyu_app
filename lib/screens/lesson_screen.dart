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
        appBar: AppBar(
          title: Text(lesson.title, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 16)),
          actions: [
            IconButton(tooltip: 'Ask Mũrutani about this', icon: const Icon(Icons.auto_awesome_outlined),
              onPressed: () => askTutor(context, ref, _tutorQuestion(lesson, itemIndex >= 0 && itemIndex < lesson.items.length ? lesson.items[itemIndex] : null))),
          ],
        ),
        body: Column(children: [
          Padding(padding: const EdgeInsets.fromLTRB(24, 0, 24, 10), child: AppProgressBar(_page / last)),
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
                return _ItemCard(key: ValueKey('${lesson.id}:$index'), item: lesson.items[index - 1], position: index, count: lesson.items.length);
              }
              if (index == lesson.items.length + 1) {
                return _QuickCheck(key: ValueKey('${lesson.id}:check'), lesson: lesson, unit: unit,
                  onDone: () => ref.read(grammarProgressProvider.notifier).setMany([lesson.id], true));
              }
              return _finish(path, unit, lesson);
            },
          )),
          SafeArea(top: false, child: Padding(padding: const EdgeInsets.fromLTRB(16, 4, 16, 8), child: Row(children: [
            TextButton.icon(onPressed: _page == 0 ? null : () => _go(_page - 1), icon: const Icon(Icons.arrow_back, size: 18), label: const Text('Back')),
            Expanded(child: Center(child: Text('${_page + 1} / ${lesson.pageCount}', style: TextStyle(color: AppColors.adapt(context, AppColors.muted))))),
            FilledButton.icon(onPressed: _page == last ? null : () => _go(_page + 1), icon: const Icon(Icons.arrow_forward, size: 18), label: const Text('Next')),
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
    return ListView(padding: const EdgeInsets.all(24), children: [
      Eyebrow('Unit ${unit.number} · ${unit.title}'),
      const SizedBox(height: 12),
      Text(lesson.title, style: t.headlineMedium),
      const SizedBox(height: 16),
      const KenteStripe(),
      const SizedBox(height: 16),
      SurfaceCard(color: AppColors.greenTint, child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Eyebrow('Goal', color: AppColors.green),
        const SizedBox(height: 6),
        Text(lesson.objective, style: t.titleMedium),
      ])),
      const SizedBox(height: 12),
      SurfaceCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [Icon(Icons.lightbulb_outline, size: 20, color: AppColors.foreground(context, AppColors.terracotta)), const SizedBox(width: 8), const Eyebrow('Tip')]),
        const SizedBox(height: 8),
        Text(lesson.tip, style: const TextStyle(fontSize: 16, height: 1.5)),
      ])),
      if (lesson.credit != null) ...[
        const SizedBox(height: 12),
        CreditCard(credit: lesson.credit!),
      ],
      const SizedBox(height: 16),
      Text('${lesson.items.length} ${lesson.credit != null || unit.id == 'stories' ? 'lines' : 'words and phrases'} · quick check · offline',
        style: TextStyle(color: AppColors.adapt(context, AppColors.muted))),
      const SizedBox(height: 16),
      FutureBuilder<int?>(future: _resume, builder: (_, snapshot) {
        final saved = snapshot.data;
        return saved != null && saved > 1 && saved <= last
            ? Padding(padding: const EdgeInsets.only(bottom: 8), child: OutlinedButton.icon(
                onPressed: () => _go(saved - 1), icon: const Icon(Icons.bookmark_outline), label: Text('Resume at card ${saved - 1}')))
            : const SizedBox.shrink();
      }),
      FilledButton.icon(onPressed: () => _go(1), icon: const Icon(Icons.arrow_forward), label: const Text('Start lesson')),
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
    return ListView(padding: const EdgeInsets.all(24), children: [
      const SizedBox(height: 16),
      Icon(Icons.check_circle_outline, size: 76, color: AppColors.foreground(context, AppColors.green)),
      const SizedBox(height: 16),
      Text('You finished “${lesson.title}”', textAlign: TextAlign.center, style: Theme.of(context).textTheme.titleLarge),
      const SizedBox(height: 20),
      if (next != null) FilledButton.icon(
        onPressed: () => Navigator.pushReplacement(context, MaterialPageRoute<void>(builder: (_) => LessonScreen(lessonId: next.id))),
        icon: const Icon(Icons.arrow_forward), label: Text('Next: ${next.title}')),
      const SizedBox(height: 8),
      OutlinedButton.icon(
        onPressed: () => ref.read(grammarProgressProvider.notifier).toggle(lesson.id),
        icon: Icon(learned ? Icons.undo : Icons.check),
        label: Text(learned ? 'Learned (undo)' : 'Mark as learned')),
      if (hasPractice) OutlinedButton.icon(
        onPressed: () => Navigator.push(context, MaterialPageRoute<void>(builder: (_) => PracticeScreen(topicId: lesson.id, standalone: true))),
        icon: const Icon(Icons.bolt_outlined), label: const Text('Practise more')),
      if (lesson.sources.isNotEmpty) OutlinedButton.icon(
        onPressed: () => Navigator.push(context, MaterialPageRoute<void>(builder: (_) => GamesScreen(topicIds: lesson.sources.toSet()))),
        icon: const Icon(Icons.sports_esports_outlined), label: const Text('Play games')),
      OutlinedButton.icon(
        onPressed: () => askTutor(context, ref, _tutorQuestion(lesson, null)),
        icon: const Icon(Icons.auto_awesome_outlined), label: const Text('Ask Mũrutani')),
      TextButton(onPressed: () => Navigator.pop(context), child: Text('Back to ${unit.title}')),
    ]);
  }
}

class _ItemCard extends StatelessWidget {
  const _ItemCard({super.key, required this.item, required this.position, required this.count});
  final LearnerItem item;
  final int position, count;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return ListView(padding: const EdgeInsets.all(24), children: [
      Eyebrow('Card $position of $count'),
      const SizedBox(height: 20),
      SurfaceCard(padding: const EdgeInsets.all(22), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Eyebrow('Gĩkũyũ'),
        const SizedBox(height: 8),
        SelectableText(item.kikuyu, style: t.headlineSmall?.copyWith(fontWeight: FontWeight.w700)),
        const Divider(height: 28),
        const Eyebrow('English', color: AppColors.green),
        const SizedBox(height: 6),
        SelectableText(item.english, style: const TextStyle(fontSize: 18, height: 1.4)),
        if (item.note != null) ...[
          const SizedBox(height: 12),
          Text(item.note!, style: TextStyle(color: AppColors.adapt(context, AppColors.muted))),
        ],
      ])),
      const SizedBox(height: 16),
      Text('Say it aloud, then swipe or tap Next.', textAlign: TextAlign.center,
        style: TextStyle(color: AppColors.adapt(context, AppColors.muted))),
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
    return ListView(padding: const EdgeInsets.all(24), children: [
      const Eyebrow('Quick check'),
      const SizedBox(height: 8),
      Text('What does it mean?', style: t.headlineSmall),
      const SizedBox(height: 16),
      if (_questions.isEmpty) const Text('No quick check for this lesson. Tap Next to finish.'),
      for (var i = 0; i < _questions.length; i++) Padding(
        padding: const EdgeInsets.only(bottom: 18),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Text('${i + 1}. ${_questions[i].prompt}', style: t.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
          const SizedBox(height: 8),
          for (final option in _questions[i].options) Padding(padding: const EdgeInsets.only(bottom: 6), child: _option(i, option)),
        ]),
      ),
      if (done) ...[
        SurfaceCard(color: correct == _questions.length ? AppColors.greenTint : AppColors.surface, child: Column(children: [
          Text('$correct of ${_questions.length} correct', style: t.titleLarge),
          const SizedBox(height: 4),
          Text(correct == _questions.length ? 'Lesson learned!' : 'Lesson saved as learned. Review the cards you missed.', textAlign: TextAlign.center),
        ])),
        TextButton(onPressed: () => setState(() { _answers.clear(); _questions = buildQuickCheck(widget.lesson, widget.unit); }),
          child: const Text('Try again')),
      ],
    ]);
  }

  Widget _option(int index, String option) {
    final chosen = _answers[index];
    final answer = _questions[index].answer;
    final isRight = chosen != null && option == answer;
    final isWrong = chosen == option && option != answer;
    return SurfaceCard(
      radius: 14,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      color: isRight ? AppColors.greenTint : isWrong ? AppColors.roseTint : AppColors.surface,
      border: isRight ? AppColors.green : isWrong ? AppColors.terracotta : null,
      onTap: chosen == null ? () => _answer(index, option) : null,
      child: Row(children: [
        Icon(isRight ? Icons.check_circle : isWrong ? Icons.cancel_outlined : Icons.radio_button_unchecked, size: 20,
          color: isRight ? AppColors.foreground(context, AppColors.green) : isWrong ? AppColors.foreground(context, AppColors.terracotta) : AppColors.adapt(context, AppColors.muted)),
        const SizedBox(width: 10),
        Expanded(child: Text(option)),
      ]),
    );
  }
}
