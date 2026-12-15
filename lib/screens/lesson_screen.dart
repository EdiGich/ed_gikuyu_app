import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../grammar_path/grammar_path_data.dart';
import '../lessons/lesson_data.dart';
import '../lessons/learner_content.dart';
import '../lessons/study_content.dart';
import '../lessons/reading_position.dart';
import '../knowledge/personal_library.dart';
import 'practice_screen.dart';
import '../learning/learning_navigation.dart';
import '../theme/app_theme.dart';
import '../widgets/common.dart';

/// The single grammar lesson renderer, also used by the offline reference.
class LessonScreen extends ConsumerStatefulWidget {
  const LessonScreen({super.key, required this.chapter, required this.nodes,
    required this.index, this.initialSlide, this.referenceMode = false});
  final PathChapter chapter;
  final List<PathNode> nodes;
  final int index;
  final int? initialSlide;
  final bool referenceMode;
  @override
  ConsumerState<LessonScreen> createState() => _LessonScreenState();
}

class _LessonScreenState extends ConsumerState<LessonScreen> {
  PageController? _pageController;
  PageController get _controller => _pageController!;
  late int _page;
  late final Future<int?> _resume;
  bool _saveWarning = false, _bookmarkBusy = false;

  Future<void> _bookmark(String id) async {
    if(_bookmarkBusy)return;setState(()=>_bookmarkBusy=true);
    try{await ref.read(libraryStoreProvider).toggleBookmark(id);if(mounted)ref.invalidate(personalLibraryProvider);}
    catch(_){if(mounted)ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('Could not save bookmark.')));}
    finally{if(mounted)setState(()=>_bookmarkBusy=false);}
  }

  @override
  void initState() {
    super.initState();
    _page = 0;
    _resume = widget.referenceMode ? Future<int?>.value(null) : ref.read(readingPositionsProvider).get(widget.nodes[widget.index].id);
  }

  @override
  void dispose() {
    _pageController?.dispose();
    super.dispose();
  }

  void _go(int page) {
    if (_controller.hasClients) {
      if (MediaQuery.disableAnimationsOf(context)) { _controller.jumpToPage(page); } else { _controller.animateToPage(page, duration: const Duration(milliseconds: 220), curve: Curves.easeOut); }
    }
  }

  Future<void> _savePosition(String id, int page) async {
    try { await ref.read(readingPositionsProvider).save(id, page);
      if (mounted) ref.invalidate(readingSnapshotProvider); }
    catch (_) { if (mounted && !_saveWarning) setState(() => _saveWarning = true); }
  }

  void _jumpToSlide(Lesson lesson, List<int> visible) => showModalBottomSheet<void>(context: context, isScrollControlled: true,
    builder: (sheetContext) => DraggableScrollableSheet(expand: false, initialChildSize: .7, maxChildSize: .95,
      builder: (_, controller) => ListView.builder(controller: controller, itemCount: visible.length + 2,
        itemBuilder: (_, i) => ListTile(selected: i == _page, leading: Text('${i+1}'),
          title: Text(i == 0 ? 'Lesson overview' : i == visible.length + 1 ? 'Completion' :
            learnerText(lesson.slides[visible[i-1]].body, title: lesson.title).split('\n').first, maxLines: 2, overflow: TextOverflow.ellipsis),
          onTap: () { Navigator.pop(sheetContext); if (_controller.hasClients) _controller.jumpToPage(i); }))),
  );

  void _glossary(List<GlossEntry> glossary) => showModalBottomSheet<void>(
    context: context, isScrollControlled: true,
    builder: (_) => DraggableScrollableSheet(expand: false, initialChildSize: .7,
      maxChildSize: .95, builder: (_, controller) => ListView(
        controller: controller, padding: const EdgeInsets.all(24), children: [
          Text('Glossing abbreviations', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 12),
          for (final entry in glossary) Padding(padding: const EdgeInsets.symmetric(vertical: 5),
            child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              SizedBox(width: 90, child: Text(entry.abbr, style:  TextStyle(fontWeight: FontWeight.bold, color: AppColors.foreground(context, AppColors.terracotta)))),
              Expanded(child: Text(entry.meaning)),
            ])),
        ],
      )),
  );

  @override
  Widget build(BuildContext context) {
    final node = widget.nodes[widget.index];
    return ref.watch(lessonBundleProvider).when(
      loading: () => const Scaffold(body: Center(child: CircularProgressIndicator())),
      error: (error, _) => Scaffold(appBar: AppBar(title: const Text('Grammar lesson')),
        body: Center(child: Padding(padding: const EdgeInsets.all(24), child: Column(
          mainAxisSize: MainAxisSize.min, children: [
            const Text('Could not load the offline grammar.'),
            Text('$error'),
            TextButton(onPressed: () => ref.invalidate(lessonBundleProvider), child: const Text('Retry')),
          ]))),
      ),
      data: (bundle) {
        final lesson = bundle.lesson(node.id);
        if (lesson == null) return Scaffold(appBar: AppBar(), body: const Center(child: Text('Lesson unavailable.')));
        final study = ref.watch(studyContentProvider);
        final teaching = study.valueOrNull;
        final localQuestions = teaching?.questionsFor(node.id, descendants: false) ?? <StudyQuestion>[];
        final visible = learnerSlideIndexes(lesson);
        if (_pageController == null) {
          _page = learnerPageFor(visible, widget.initialSlide);
          _pageController = PageController(initialPage: _page);
        }
        final total = visible.length + 2;
        final last = total - 1;
        final referenceMode = widget.referenceMode || lesson.referenceOnly;
        final bookmarkId = _page>0 && _page<last ? '${node.id}:${visible[_page-1]}' : null;
        final bookmarks = ref.watch(personalLibraryProvider).valueOrNull;
        return Scaffold(
          appBar: AppBar(title: Text(node.title, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 16)), actions: [
            if(bookmarkId!=null) IconButton(tooltip:bookmarks?.bookmarks.contains(bookmarkId)==true?'Remove bookmark':'Bookmark card',onPressed:_bookmarkBusy||bookmarks==null?null:()=>_bookmark(bookmarkId),icon:Icon(bookmarks?.bookmarks.contains(bookmarkId)==true?Icons.bookmark:Icons.bookmark_outline)),
            IconButton(tooltip: 'Slide index', onPressed: () => _jumpToSlide(lesson, visible), icon: const Icon(Icons.list_alt)),
            if (visible.isNotEmpty && (!lesson.referenceOnly || lesson.id == 'reference-glossary')) IconButton(tooltip: 'Ask tutor about this slide', onPressed: () {
              final sourceIndex = visible[(_page - 1).clamp(0, visible.length - 1).toInt()];
              askTutor(context, ref, 'Explain ${lesson.title} using this grammar passage. ${grammarReference(node.id, sourceIndex)}');
            }, icon: const Icon(Icons.auto_awesome_outlined)),
            IconButton(tooltip: 'Gloss key', onPressed: () => _glossary(bundle.glossary), icon: const Icon(Icons.translate)),
          ]),
          body: Column(children: [
            Padding(padding: const EdgeInsets.fromLTRB(24, 0, 24, 10), child: AppProgressBar(_page / last)),
            Expanded(child: PageView.builder(controller: _controller, itemCount: total,
              onPageChanged: (page) {
                setState(() => _page = page);
                if (!referenceMode && page > 0 && page < last) _savePosition(node.id, visible[page - 1] + 1);
              },
              itemBuilder: (_, index) {
                if (index == 0) return ListView(padding: const EdgeInsets.all(24), children: [
                  Eyebrow(referenceMode ? 'Offline grammar reference' : 'Stage ${widget.chapter.number} · ${widget.chapter.friendlyTitle}'),
                  const SizedBox(height: 16),
                  Text(lesson.title, style: Theme.of(context).textTheme.headlineMedium),
                  const SizedBox(height: 16),
                  const KenteStripe(),
                  const SizedBox(height: 16),
                  Text(visible.isEmpty ? 'Stage introduction · Available offline' : '${visible.length} learning cards · Available offline'),
                  const SizedBox(height: 12),
                  const Text('Study the explanation, compare examples, and answer a knowledge check when available.'),
                  const SizedBox(height: 12),
                  if (visible.isEmpty) Text(widget.chapter.blurb.isEmpty ? 'Continue to the next topic for explanations and examples.' : widget.chapter.blurb),
                  if (!referenceMode) ...[
                    FutureBuilder<int?>(future: _resume, builder: (_, snapshot) {
                      final saved = snapshot.data;
                      final page = learnerPageFor(visible, saved == null ? null : saved - 1);
                      return page > 0 && page < last ? OutlinedButton.icon(
                        onPressed: () => _controller.jumpToPage(page), icon: const Icon(Icons.bookmark_outline), label: Text('Resume at card $page')) : const SizedBox.shrink();
                    }),
                    FilledButton.icon(onPressed: () => _go(1), icon: const Icon(Icons.arrow_forward), label: const Text('Start lesson')),
                    Text('${localQuestions.length} knowledge-check questions for this topic.'),
                  ],
                  if (study.hasError) TextButton(onPressed: () => ref.invalidate(studyContentProvider), child: const Text('Teaching cards unavailable; original grammar is still available. Retry')),
                  if (_saveWarning) const Text('Reading position could not be saved; your lesson completion is separate.'),
                ]);
                if (index == last) return _finish(node, referenceMode);
                final sourceIndex = visible[index - 1];
                final questions = localQuestions.where((q) => q.slideIndex == sourceIndex);
                return SourceSlideView(key: ValueKey('${node.id}:$sourceIndex'), slide: lesson.slides[sourceIndex], title: lesson.title,
                  cards: teaching?.cardsFor(node.id, sourceIndex) ?? const [],
                  question: !referenceMode && questions.isNotEmpty ? questions.first : null,
                  referenceMode: referenceMode, position: index, count: visible.length);
              },
            )),
            SafeArea(top: false, child: Padding(padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
              child: Row(children: [
                TextButton.icon(onPressed: _page == 0 ? null : () => _go(_page - 1), icon: const Icon(Icons.arrow_back, size: 18), label: const Text('Back')),
                Expanded(child: Center(child: Text('${_page + 1} / $total', style:  TextStyle(color: AppColors.adapt(context, AppColors.muted))))),
                FilledButton.icon(onPressed: _page == last ? null : () => _go(_page + 1), icon: const Icon(Icons.arrow_forward, size: 18), label: const Text('Next')),
              ]),
            )),
          ]),
        );
      },
    );
  }

  Widget _finish(PathNode node, bool referenceMode) {
    final learned = ref.watch(grammarProgressProvider).contains(node.id);
    final next = widget.index + 1 < widget.nodes.length ? widget.nodes[widget.index + 1] : null;
    return ListView(padding: const EdgeInsets.all(24), children: [
      const SizedBox(height: 24),
       Icon(Icons.check_circle_outline, size: 76, color: AppColors.foreground(context, AppColors.green)),
      const SizedBox(height: 18),
      Text('You reached the end of “${node.title}”', textAlign: TextAlign.center, style: Theme.of(context).textTheme.titleLarge),
      const SizedBox(height: 20),
      if (!referenceMode && node.isLeaf) FilledButton.icon(
        onPressed: () => ref.read(grammarProgressProvider.notifier).toggle(node.id),
        icon: Icon(learned ? Icons.undo : Icons.check),
        label: Text(learned ? 'Marked as learned (undo)' : 'Mark as learned')),
      if (!referenceMode) OutlinedButton.icon(onPressed: () => Navigator.push(context, MaterialPageRoute<void>(builder: (_) => PracticeScreen(topicId: node.id, standalone: true))),
        icon: const Icon(Icons.bolt_outlined), label: const Text('Practise this topic')),
      if (!referenceMode) OutlinedButton.icon(onPressed: () => askTutor(context, ref, 'Help me review ${node.title}. ${grammarReference(node.id, 0)}.'),
        icon: const Icon(Icons.auto_awesome_outlined), label: const Text('Ask Mũrutani about this topic')),
      if (next != null && !referenceMode) OutlinedButton(
        onPressed: () => Navigator.pushReplacement(context, MaterialPageRoute<void>(builder: (_) => LessonScreen(
          chapter: widget.chapter, nodes: widget.nodes, index: widget.index + 1))),
        child: Text('Next: ${next.title}')),
      TextButton(onPressed: () => Navigator.pop(context), child: const Text('Back to topics')),
    ]);
  }
}

class SourceSlideView extends StatelessWidget {
  const SourceSlideView({super.key, required this.slide, required this.title, this.cards = const [],
    this.question, this.referenceMode = false, this.position = 1, this.count = 1});
  final SourceSlide slide;
  final String title;
  final List<TeachingCard> cards;
  final StudyQuestion? question;
  final bool referenceMode;
  final int position, count;

  @override
  Widget build(BuildContext context) {
    final layout = slide.kind != 'prose';
    final pairs = cards.where((c) => c.kind == 'pair' || c.kind == 'numeral' || c.kind == 'questionWord').toList();
    final nouns = cards.where((c) => c.kind == 'nounClass').toList();
    final examples = cards.where((c) => c.kind == 'example').toList();
    return ListView(key: PageStorageKey('${slide.startLine}:${slide.endLine}'), padding: const EdgeInsets.all(20), children: [
      Eyebrow('CARD $position / $count · ${referenceMode ? 'REVIEW' : pairs.isNotEmpty ? 'COMPARE WORDS' : nouns.isNotEmpty ? 'NOUN CLASSES' : examples.isNotEmpty ? 'WORKED EXAMPLES' : layout ? 'GRAMMAR DATA' : 'CONCEPT'}'),
      const SizedBox(height: 8), Text(title, style: Theme.of(context).textTheme.titleLarge),
      const SizedBox(height: 12),
      if (pairs.isNotEmpty) ...[
        const Text('Compare the Gĩkũyũ forms and their meanings. Numeral forms may be stems; see the explanation for details.'),
        const SizedBox(height: 10),
        LayoutBuilder(builder: (context, constraints) => Wrap(spacing: 8, runSpacing: 8, children: [
          for (final card in pairs) SizedBox(width: constraints.maxWidth > 330 ? (constraints.maxWidth-8)/2 : constraints.maxWidth,
            child: SurfaceCard(color: AppColors.greenTint, radius: 14, padding: const EdgeInsets.all(12), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              SelectableText(card.form, style: Theme.of(context).textTheme.titleLarge), const SizedBox(height: 4), SelectableText(card.meaning),
            ]))),
        ])),
        const SizedBox(height: 14),
      ],
      if (nouns.isNotEmpty) ...[
        SurfaceCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Eyebrow('Noun class · prefix · example'), const SizedBox(height: 8),
          for (final card in nouns) Padding(padding: const EdgeInsets.symmetric(vertical: 8), child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            SizedBox(width: 68, child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text('Class ${card.nounClass}', style: const TextStyle(fontWeight: FontWeight.bold)), Text(card.prefix ?? '')])),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [SelectableText(card.form, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 19)), SelectableText(card.meaning)])),
          ])),
        ])), const SizedBox(height: 14),
      ],
      for (final card in examples) Padding(padding: const EdgeInsets.only(bottom: 12), child: SurfaceCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Eyebrow('Gĩkũyũ'), const SizedBox(height: 6), SelectableText(card.form, style: Theme.of(context).textTheme.headlineSmall),
        const Divider(height: 22), const Eyebrow('English translation', color: AppColors.green), const SizedBox(height: 4), SelectableText(card.meaning, style: const TextStyle(fontSize: 17, height: 1.4)),
        if (card.morph != null) ExpansionTile(title: const Text('Word structure (advanced)'), children: [SelectableText('${card.morph}\n${card.gloss ?? ''}', style: const TextStyle(height: 1.6))]),
      ]))),
      if (cards.isEmpty) _source(context, layout) else SurfaceCard(padding: EdgeInsets.zero, child: ExpansionTile(
        title: const Text('More explanation and examples'),
        children: [Padding(padding: const EdgeInsets.all(12), child: _source(context, layout))])),
      if (question != null) ...[const SizedBox(height: 20), _KnowledgeCheck(key: ValueKey(question!.id), question: question!)],
      const SizedBox(height: 10),
    ]);
  }

  Widget _source(BuildContext context, bool layout) {
    final body = learnerText(slide.body, title: title);
    return SurfaceCard(padding: const EdgeInsets.all(14), child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        for (final paragraph in body.split(RegExp(r'\n\s*\n')))
          Padding(padding: const EdgeInsets.only(bottom: 10), child: SelectableText(
            layout ? paragraph.replaceAll(RegExp(r' {2,}'), '  ·  ') : paragraph.replaceAll('\n', ' '),
            style: TextStyle(fontSize: layout ? 15 : 17, height: 1.6, color: AppColors.adapt(context, AppColors.ink)))),
      ]));
  }

}

class _KnowledgeCheck extends StatefulWidget {
  const _KnowledgeCheck({super.key, required this.question});
  final StudyQuestion question;
  @override
  State<_KnowledgeCheck> createState() => _KnowledgeCheckState();
}
class _KnowledgeCheckState extends State<_KnowledgeCheck> with AutomaticKeepAliveClientMixin {
  int? _selected;
  @override
  bool get wantKeepAlive => true;
  @override
  Widget build(BuildContext context) {
    super.build(context);
    final q = widget.question;
    return SurfaceCard(color: AppColors.bg, border: AppColors.line, child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      const Eyebrow('Knowledge check'), const SizedBox(height: 8), Text(learnerQuestionPrompt(q.prompt), style: Theme.of(context).textTheme.titleMedium),
      const SizedBox(height: 10),
      for (var i = 0; i < q.options.length; i++) Padding(padding: const EdgeInsets.only(bottom: 8), child: SurfaceCard(
        color: _selected != null && i == q.correctIndex ? AppColors.greenTint : _selected == i ? AppColors.roseTint : AppColors.surface,
        border: _selected != null && i == q.correctIndex ? AppColors.green : _selected == i ? AppColors.terracotta : AppColors.line,
        onTap: _selected != null ? null : () => setState(() => _selected = i),
        child: Row(children: [Icon(_selected != null && i == q.correctIndex ? Icons.check_circle : _selected == i ? Icons.cancel_outlined : Icons.radio_button_unchecked, color: _selected != null && i == q.correctIndex ? AppColors.foreground(context, AppColors.green) : AppColors.adapt(context, AppColors.muted)), const SizedBox(width: 10), Expanded(child: Text(q.options[i]))]))),
      if (_selected != null) ...[Text(_selected == q.correctIndex ? 'Correct!' : 'Not quite. The correct answer is highlighted.', style: const TextStyle(fontWeight: FontWeight.bold)),
        if (learnerFeedback(q.explanation).isNotEmpty) SelectableText(learnerFeedback(q.explanation)),
        TextButton(onPressed: () => setState(() => _selected = null), child: const Text('Try again'))],
    ]));
  }
}
