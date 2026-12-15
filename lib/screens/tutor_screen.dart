import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../domain/tutor_engine.dart';
import '../learning/learning_navigation.dart';
import '../lessons/study_content.dart';
import 'practice_screen.dart';
import '../grammar_path/grammar_path_data.dart';
import '../providers.dart';
import '../theme/app_theme.dart';
import '../widgets/common.dart';
import 'lesson_screen.dart';
import 'settings_screen.dart';

class TutorScreen extends ConsumerStatefulWidget {
  const TutorScreen({super.key});
  @override
  ConsumerState<TutorScreen> createState() => _TutorScreenState();
}

class _TutorScreenState extends ConsumerState<TutorScreen> {
  final _ctrl = TextEditingController();
  final _scroll = ScrollController();
  List<TutorTurn> _turns = [];
  bool _loading = true, _busy = false, _historyFailed = false;
  String? _error, _pendingQuestion, _historyWarning;
  TutorMode _mode = TutorMode.teaching;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final turns = await ref.read(tutorHistoryProvider).load();
      if (!mounted) return;
      setState(() {
        _turns = turns;
        if (turns.isNotEmpty) _mode = turns.last.mode;
        _historyFailed = false;
        _historyWarning = null;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _historyFailed = true;
        _historyWarning = 'Could not read saved history. Existing data will not be overwritten. Clear history to start fresh.';
      });
    } finally {
      if (mounted) { setState(() => _loading = false); _toEnd(); }
    }
  }

  Future<void> _send({bool referenceOnly = false}) async {
    final text = _ctrl.text.trim();
    if (_busy || _loading || text.isEmpty) return;
    if (text.runes.length > GeminiTutorEngine.maxQuestionChars) {
      setState(() => _error = 'Use at most 1,200 characters per question.');
      return;
    }
    final mode = _mode;
    final history = List<TutorTurn>.of(_turns);
    final historyStore = ref.read(tutorHistoryProvider);
    final engineMode = ref.read(engineModeProvider);
    setState(() { _busy = true; _pendingQuestion = text; _error = null; });
    _ctrl.clear();
    _toEnd();
    try {
      final KikuyuTutorEngine engine;
      if (referenceOnly) {
        engine = OfflineGrammarTutorEngine(await ref.read(grammarRetrieverProvider.future));
      } else {
        engine = await ref.read(tutorEngineProvider.future);
      }
      TutorResponse result;
      try {
        result = await engine.sendMessage(userMessage: text, mode: mode, history: history);
      } on TutorFailure catch (failure) {
        if (referenceOnly || engineMode != EngineMode.auto || !mounted) rethrow;
        final retriever = await ref.read(grammarRetrieverProvider.future);
        result = await OfflineGrammarTutorEngine(retriever, notice: failure.message)
            .sendMessage(userMessage: text, mode: mode, history: history);
      }
      final next = [...history, TutorTurn(question: text, mode: mode, response: result, createdAt: DateTime.now())];
      final capped = next.reversed.take(100).toList().reversed.toList();
      if (!_historyFailed) {
        try { await historyStore.save(capped); if (mounted) ref.invalidate(tutorTurnsProvider); }
        catch (_) { if (mounted) setState(() => _historyWarning = 'Could not save this conversation. Your answers are still visible for this session.'); }
      }
      if (!mounted) return;
      setState(() => _turns = capped);
    } catch (error) {
      if (!mounted) return;
      _ctrl.text = text;
      setState(() => _error = error is TutorFailure ? error.message : 'Could not load the tutor or grammar. Try again or open Lessons.');
    } finally {
      if (mounted) {
        setState(() { _busy = false; _pendingQuestion = null; });
        _toEnd();
      }
    }
  }

  Future<void> _clear() async {
    if (_busy || _loading) return;
    final confirmed = await showDialog<bool>(context: context, builder: (context) => AlertDialog(
      title: const Text('Clear tutor history?'),
      content: const Text('This removes the local conversation. Saved learning notes and lesson progress are kept.'),
      actions: [TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
        TextButton(onPressed: () => Navigator.pop(context, true), child: const Text('Clear'))],
    ));
    if (confirmed != true || !mounted || _busy) return;
    setState(() => _busy = true);
    try {
      await ref.read(tutorHistoryProvider).clear();
      if (mounted) ref.invalidate(tutorTurnsProvider);
      if (mounted) setState(() { _turns = []; _error = null; _historyWarning = null; _historyFailed = false; });
    } catch (_) {
      if (mounted) setState(() => _historyWarning = 'History could not be cleared. Try again.');
    } finally { if (mounted) setState(() => _busy = false); }
  }

  void _toEnd() => WidgetsBinding.instance.addPostFrameCallback((_) {
    if (mounted && _scroll.hasClients) _scroll.animateTo(_scroll.position.maxScrollExtent,
      duration: const Duration(milliseconds: 250), curve: Curves.easeOut);
  });

  Future<void> _openSource(TutorCitation citation) async {
    try {
      final retriever = await ref.read(grammarRetrieverProvider.future);
      if (!mounted) return;
      if (!citation.matches(retriever.bundle)) {
        _snack('The grammar has changed since this answer. Search the current grammar in Lessons.');
        return;
      }
      final lesson = retriever.bundle.lesson(citation.lessonId)!;
      final node = PathNode(id: lesson.id, title: lesson.title, children: const []);
      final chapter = PathChapter(id: 'reference', number: 0, title: 'Grammar reference', friendlyTitle: 'Grammar reference', blurb: '', level: '', icon: 'menu_book', topics: [node]);
      await Navigator.push(context, MaterialPageRoute<void>(builder: (_) => LessonScreen(
        chapter: chapter, nodes: [node], index: 0, initialSlide: citation.slideIndex, referenceMode: true)));
    } catch (_) { if (mounted) _snack('Could not open the grammar source.'); }
  }
  void _snack(String message) => ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
  Future<void> _saveNote(TutorTurn turn) async {
    try {
      await ref.read(dbProvider).saveNote(turn.question, turn.response.plainText, turn.response.swahiliTranslation);
      if (mounted) _snack('Learning note saved.');
    } catch (_) { if (mounted) _snack('Could not save the note.'); }
  }
  void _settings() => Navigator.push(context, MaterialPageRoute<void>(builder: (_) => const SettingsScreen()));
  void _fill(String value) {
    _ctrl.value = TextEditingValue(text: value, selection: TextSelection.collapsed(offset: value.length));
  }

  @override
  Widget build(BuildContext context) {
    final draft = ref.watch(tutorDraftProvider);
    final engineMode = ref.watch(engineModeProvider);
    final offline = ref.watch(usingLocalProvider);
    return Column(children: [
      Padding(padding: const EdgeInsets.fromLTRB(16, 12, 12, 0), child: Row(children: [
        Expanded(child: Text('Mũrutani', style: Theme.of(context).textTheme.headlineMedium)),
        IconButton(tooltip: 'AI provider settings', onPressed: _busy ? null : _settings, icon: const Icon(Icons.settings_outlined)),
        IconButton(tooltip: 'Clear conversation', onPressed: _busy || _loading ? null : _clear, icon: const Icon(Icons.delete_outline)),
      ])),
      Padding(padding: const EdgeInsets.symmetric(horizontal: 16), child: Wrap(spacing: 12, crossAxisAlignment: WrapCrossAlignment.center, children: [
        DropdownButton<TutorMode>(value: _mode, onChanged: _busy || _loading ? null : (v) { if (v != null) setState(() => _mode = v); },
          items: [for (final mode in TutorMode.values) DropdownMenuItem(value: mode, child: Text(mode.label))]),
        DropdownButton<EngineMode>(value: engineMode, onChanged: _busy ? null : (v) { if (v != null) ref.read(engineModeProvider.notifier).state = v; }, items: const [
          DropdownMenuItem(value: EngineMode.auto, child: Text('Auto')),
          DropdownMenuItem(value: EngineMode.cloud, child: Text('Gemini')),
          DropdownMenuItem(value: EngineMode.openai, child: Text('OpenAI')),
          DropdownMenuItem(value: EngineMode.offline, child: Text('Offline reference')),
        ]),
      ])),
      Padding(padding: const EdgeInsets.fromLTRB(16, 0, 16, 8), child: Align(alignment: Alignment.centerLeft, child: Text(
        offline ? 'Local grammar search · no AI inference' : '${engineMode == EngineMode.openai ? 'OpenAI' : 'Gemini'} · personal key · local grammar context',
        style:  TextStyle(color: AppColors.adapt(context, AppColors.muted), fontSize: 12)))),
      if (draft != null) Padding(padding: const EdgeInsets.fromLTRB(16,0,16,8),child: SurfaceCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start,children: [
        const Text('From your learning session',style: TextStyle(fontWeight: FontWeight.bold)),
        Text(draft.question,maxLines:3,overflow:TextOverflow.ellipsis),
        Wrap(spacing:4,children:[
          TextButton(onPressed: _busy || _loading ? null : () async {
            if (_ctrl.text.trim().isNotEmpty) {
              final replace = await showDialog<bool>(context:context,builder:(ctx)=>AlertDialog(title:const Text('Replace your unsent question?'),actions:[
                TextButton(onPressed:()=>Navigator.pop(ctx,false),child:const Text('Keep it')),TextButton(onPressed:()=>Navigator.pop(ctx,true),child:const Text('Replace'))]));
              if (!mounted || replace != true || _busy) return;
            }
            _fill(draft.question);
            setState(() { _mode = draft.mode; _error = null; });
            ref.read(tutorDraftProvider.notifier).state = null;
          },child: const Text('Use question')),
          TextButton(onPressed:()=>ref.read(tutorDraftProvider.notifier).state=null,child:const Text('Dismiss')),
        ]),
         Text('Edit before sending. No API request has been made.',style:TextStyle(fontSize:12,color:AppColors.adapt(context, AppColors.muted))),
      ]))),
      if (_historyWarning != null) Padding(padding: const EdgeInsets.symmetric(horizontal: 16), child: Text(_historyWarning!, style:  TextStyle(color: AppColors.foreground(context, AppColors.terracotta)))),
      Expanded(child: _loading ? const Center(child: CircularProgressIndicator()) : ListView(
        controller: _scroll, padding: const EdgeInsets.fromLTRB(16, 8, 16, 12), children: [
          if (_turns.isEmpty && _pendingQuestion == null) _welcome(),
          for (final turn in _turns) ...[
            _question(turn.question, turn.mode),
            _answer(turn),
          ],
          if (_pendingQuestion != null) ...[
            _question(_pendingQuestion!, _mode),
            const Padding(padding: EdgeInsets.all(16), child: Row(children: [SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2)), SizedBox(width: 12), Expanded(child: Text('Preparing learning content…'))])),
          ],
          if (_error != null) Container(padding: const EdgeInsets.all(12), decoration: BoxDecoration(color: AppColors.adapt(context, AppColors.roseTint), borderRadius: BorderRadius.circular(12)), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(_error!), Wrap(spacing: 8, children: [TextButton(onPressed: _busy ? null : _settings, child: const Text('Settings')), TextButton(onPressed: _busy ? null : () => _send(referenceOnly: true), child: const Text('Search offline'))]),
          ])),
        ],
      )),
      Container(padding: const EdgeInsets.fromLTRB(16, 6, 16, 8), decoration:  BoxDecoration(color: AppColors.adapt(context, AppColors.bg), border: Border(top: BorderSide(color: AppColors.adapt(context, AppColors.line)))), child: Column(children: [
        Align(alignment: Alignment.centerLeft, child: SingleChildScrollView(scrollDirection: Axis.horizontal, child: DiacriticBar(controller: _ctrl))),
        const SizedBox(height: 6),
        Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
          Expanded(child: TextField(controller: _ctrl, enabled: !_busy && !_loading, minLines: 1, maxLines: 4, maxLength: GeminiTutorEngine.maxQuestionChars,
            decoration: InputDecoration(counterText: '', hintText: 'Ask in Gĩkũyũ, English or Kiswahili', filled: true, fillColor: AppColors.adapt(context, AppColors.surface), border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none)))),
          const SizedBox(width: 8),
          IconButton.filled(tooltip: 'Send question', onPressed: _busy || _loading ? null : () => _send(), icon: const Icon(Icons.arrow_upward)),
        ]),
      ])),
    ]);
  }

  Widget _welcome() => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    Text('Learn with your grammar', style: Theme.of(context).textTheme.titleLarge),
    const SizedBox(height: 6),
    const Text('Ask a question, compare words, practise a conversation or request a correction. The tutor uses relevant passages from your offline curriculum when available.'),
    const SizedBox(height: 8),
    for (final prompt in ['What is the difference between tua and kua?', 'Explain noun class 1 and 2.', 'Teach me the verbal root in section 3.1.'])
      Align(alignment: Alignment.centerLeft, child: ActionChip(label: Text(prompt), onPressed: () => _fill(prompt))),
  ]);

  Widget _question(String question, TutorMode mode) => Align(alignment: Alignment.centerRight, child: Container(
    margin: const EdgeInsets.only(bottom: 8, top: 8), padding: const EdgeInsets.all(12),
    decoration: BoxDecoration(color: AppColors.terracotta, borderRadius: BorderRadius.circular(16)),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(mode.label, style: const TextStyle(color: Colors.white70, fontSize: 12)),
      SelectableText(question, style: const TextStyle(color: Colors.white, fontSize: 16, height: 1.4)),
    ]),
  ));

  Widget _section(String label, String content, {Color? tint}) {
    if (content.isEmpty) return const SizedBox.shrink();
    return Padding(padding: const EdgeInsets.only(top: 10), child: Container(
      width: double.infinity, padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(color: tint ?? AppColors.adapt(context, AppColors.bg), borderRadius: BorderRadius.circular(10)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(label, style:  TextStyle(color: AppColors.adapt(context, AppColors.muted), fontWeight: FontWeight.w600, fontSize: 12)),
        const SizedBox(height: 4), SelectableText(content, style: const TextStyle(height: 1.45, fontSize: 15)),
      ]),
    ));
  }

  bool _canPractise(TutorCitation citation) {
    final bundle = ref.watch(grammarRetrieverProvider).valueOrNull?.bundle;
    final study = ref.watch(studyContentProvider).valueOrNull;
    return bundle != null && citation.matches(bundle) && study != null && study.questionsFor(citation.lessonId).isNotEmpty;
  }

  Widget _answer(TutorTurn turn) {
    final r = turn.response;
    return Container(margin: const EdgeInsets.only(bottom: 16), padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(color: AppColors.adapt(context, AppColors.surface), borderRadius: BorderRadius.circular(18)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(r.offlineReference ? 'OFFLINE GRAMMAR' : (r.model.startsWith('openai:') ? 'MŨRUTANI · OPENAI' : 'MŨRUTANI · GEMINI'), style:  TextStyle(color: AppColors.foreground(context, AppColors.green), fontWeight: FontWeight.w600, fontSize: 12)),
        const SizedBox(height: 8),
        Text(r.title.isEmpty ? 'Learning response' : r.title, style: Theme.of(context).textTheme.titleLarge),
        if (r.notice.isNotEmpty) _section('Service notice', r.notice, tint: AppColors.adapt(context, AppColors.roseTint)),
        if (r.replyKikuyu.isNotEmpty) _section('Gĩkũyũ', r.replyKikuyu, tint: AppColors.adapt(context, AppColors.greenTint)),
        _section('English translation', r.englishTranslation),
        _section('Kiswahili translation', r.swahiliTranslation),
        _section(r.offlineReference ? 'How to use these passages' : 'Explanation', r.explanation),
        _section('Correction', r.correction, tint: AppColors.adapt(context, AppColors.roseTint)),
        _section('Grammar rule', r.grammarTip, tint: AppColors.adapt(context, AppColors.greenTint)),
        if (r.examples.isNotEmpty) ...[
          const SizedBox(height: 12), Text('Worked examples', style: Theme.of(context).textTheme.titleMedium),
          for (final e in r.examples) _section(e.kikuyu, [e.english, if(e.swahili.isNotEmpty) 'Kiswahili: ${e.swahili}', e.note].where((s) => s.isNotEmpty).join('\n'), tint: AppColors.adapt(context, AppColors.bg)),
        ],
        if (r.wordBreakdown.isNotEmpty) ...[
          const SizedBox(height: 12), Text('Word breakdown', style: Theme.of(context).textTheme.titleMedium),
          for (final w in r.wordBreakdown) Padding(padding: const EdgeInsets.symmetric(vertical: 5), child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Expanded(flex: 2, child: SelectableText(w.form, style:  TextStyle(fontWeight: FontWeight.w600, color: AppColors.foreground(context, AppColors.green)))),
            const SizedBox(width: 12), Expanded(flex: 3, child: SelectableText(w.meaning)),
          ])),
        ],
        _section('Pronunciation guidance (not audio)', r.pronunciationGuide),
        _section('Uncertainty / limitations', r.uncertainty, tint: AppColors.adapt(context, AppColors.roseTint)),
        const SizedBox(height: 12),
        if (!r.offlineReference) Text(r.citations.isEmpty ? 'AI explanation · No validated grammar quotation. Verify language usage.' : 'AI explanation · Quotations checked against the grammar; interpretations and generated examples are not independently verified.', style:  TextStyle(color: AppColors.adapt(context, AppColors.muted), fontSize: 12)),
        if (r.citations.isNotEmpty) ...[
          const SizedBox(height: 8), Text('Grammar sources', style: Theme.of(context).textTheme.titleMedium),
          for (final citation in r.citations) Padding(padding: const EdgeInsets.only(top: 8), child: Container(padding: const EdgeInsets.all(10), decoration: BoxDecoration(color: AppColors.adapt(context, AppColors.bg), borderRadius: BorderRadius.circular(10)), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(citation.title, style: const TextStyle(fontWeight: FontWeight.w600)),
            ExpansionTile(title: const Text('Supporting excerpt'), children: [SelectableText(citation.quote)]),
            TextButton.icon(onPressed: () => _openSource(citation), icon: const Icon(Icons.menu_book_outlined), label: const Text('Open lesson')),
            if (_canPractise(citation)) TextButton.icon(onPressed: _busy ? null : () => Navigator.push(context,MaterialPageRoute<void>(builder:(_)=>PracticeScreen(topicId:citation.lessonId,standalone:true))),icon:const Icon(Icons.bolt_outlined),label:const Text('Practise topic offline')),
          ]))),
        ],
        _section('Your next step', r.followUpQuestion),
        const SizedBox(height: 6),
        Wrap(spacing: 6, children: [
          TextButton.icon(onPressed: () => _saveNote(turn), icon: const Icon(Icons.bookmark_border), label: const Text('Save note')),
          TextButton.icon(onPressed: () async { await Clipboard.setData(ClipboardData(text: r.plainText)); if (mounted) _snack('Response copied.'); }, icon: const Icon(Icons.copy), label: const Text('Copy')),
        ]),
      ]));
  }

  @override
  void dispose() { _ctrl.dispose(); _scroll.dispose(); super.dispose(); }
}
