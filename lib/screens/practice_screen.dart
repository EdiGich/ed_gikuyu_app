import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../lessons/learner_content.dart';
import '../learning/learner_path.dart';
import '../learning/learning_links.dart';
import '../learning/learning_navigation.dart';
import '../learning/learning_providers.dart';
import '../lessons/study_content.dart';
import '../models/practice.dart';
import '../providers.dart';
import '../services/practice_service.dart';
import '../theme/app_theme.dart';
import '../widgets/common.dart';
import 'settings_screen.dart';
import 'games_screen.dart';

String practiceSourceLabel(PracticeSource source) => switch (source) {
  PracticeSource.daily => 'Offline curriculum',
  PracticeSource.generated => 'AI-generated',
  PracticeSource.mixed => 'Mixed AI + offline',
  PracticeSource.cached => 'Saved AI questions',
  PracticeSource.review => 'Spaced revision',
  PracticeSource.challenge => 'Daily challenge',
  PracticeSource.mistakes => 'Practise mistakes',
};

class PracticeScreen extends ConsumerStatefulWidget {
  const PracticeScreen({super.key, this.topicId, this.standalone = false, this.initialSource = PracticeSource.daily, this.sessionId});
  final String? topicId;
  final bool standalone;
  final PracticeSource initialSource;
  final String? sessionId;
  @override
  ConsumerState<PracticeScreen> createState() => _PracticeScreenState();
}

class _PracticeScreenState extends ConsumerState<PracticeScreen> {
  PracticeSource _source = PracticeSource.daily;
  int _count = 5;
  String? _topic;
  PracticeSession? _session;
  List<PracticeSession> _history = [];
  int _due = 0, _cached = 0;
  bool _busy = true;
  String? _notice;

  @override
  void initState() {
    super.initState();
    _topic = widget.topicId;
    _source = widget.initialSource;
    Future.microtask(_initialize);
  }

  Future<void> _initialize() async {
    try {
      await _refresh();
      if (!mounted) return;
      if (widget.sessionId != null) {
        final session = await ref.read(dbProvider).getPracticeSession(widget.sessionId!);
        if (mounted) setState(() { _session = session; if (session == null) _notice = 'Saved session not found.'; });
      } else if (!widget.standalone && widget.topicId == null) {
        final latest = await ref.read(dbProvider).latestIncompletePractice();
        if (mounted) setState(() => _session = latest);
      }
    } catch (_) {
      if (mounted) setState(() => _notice = 'Could not load saved practice. Retry below.');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _refresh() async {
    final db = ref.read(dbProvider);
    final service = await ref.read(practiceServiceProvider.future);
    final history = (await db.getAllPracticeSessions()).where((s) => s.id.startsWith('p3_')).toList()
      ..sort((a,b) => b.createdAt.compareTo(a.createdAt));
    final due = await service.dueCount();
    final cached = await service.cachedCount();
    if (mounted) setState(() { _history = history; _due = due; _cached = cached; });
  }

  Future<void> _start() async {
    if (_busy) return;
    setState(() { _busy = true; _notice = null; });
    try {
      final service = await ref.read(practiceServiceProvider.future);
      final result = await service.start(source: _source, count: _count, topic: _topic);
      if (mounted) setState(() { _session = result.session; _notice = result.notice; });
    } catch (e) {
      // Only our own domain errors are shown; avoid exposing API credentials/response bodies.
      if (mounted) setState(() => _notice = e is StateError ? e.message.toString() : 'Could not start practice. Try again or choose offline curriculum.');
    } finally { if (mounted) setState(() => _busy = false); }
  }

  Future<void> _answer(int choice) async {
    final s = _session;
    if (_busy || s == null || s.isCompleted || s.currentQuestion.isAnswered) return;
    setState(() => _busy = true);
    try {
      final next = await ref.read(dbProvider).recordPracticeAnswer(s.id, s.currentIndex, choice);
      if (mounted) setState(() => _session = next);
    } catch (_) {
      if (mounted) setState(() => _notice = 'Could not save your answer. Reopen the session to retry.');
    } finally { if (mounted) setState(() => _busy = false); }
  }

  Future<void> _next() async {
    final s = _session;
    if (_busy || s == null || s.isCompleted || !s.currentQuestion.isAnswered) return;
    setState(() => _busy = true);
    try {
      final next = await ref.read(dbProvider).advancePractice(s.id, s.currentIndex);
      if (mounted) setState(() => _session = next);
    } catch (_) {
      if (mounted) setState(() => _notice = 'Could not save your progress. Reopen the session to retry.');
    } finally { if (mounted) setState(() => _busy = false); }
  }

  Future<void> _exit() async {
    if (_busy) return;
    setState(() { _session = null; _notice = null; _busy = true; });
    try { await _refresh(); }
    catch (_) { if (mounted) setState(() => _notice = 'Could not refresh session history.'); }
    finally { if (mounted) setState(() => _busy = false); }
  }

  Future<void> _open(PracticeSession s) async {
    if (_busy) return;
    setState(() { _busy = true; _notice = null; });
    try {
      final latest = await ref.read(dbProvider).getPracticeSession(s.id);
      if (latest == null) throw StateError('Session missing');
      if (mounted) setState(() => _session = latest);
    } catch (_) { if (mounted) setState(() => _notice = 'Could not open this session.'); }
    finally { if (mounted) setState(() => _busy = false); }
  }

  Future<void> _reloadAfterNavigation() async {
    if (!mounted || _busy || widget.standalone) return;
    setState(() => _busy = true);
    try {
      final id = _session?.id;
      if (id != null) {
        final saved = await ref.read(dbProvider).getPracticeSession(id);
        if (mounted) setState(() => _session = saved);
      }
      if (mounted) await _refresh();
    } catch (_) { if (mounted) setState(() => _notice = 'Could not refresh saved practice.'); }
    finally { if (mounted) setState(() => _busy = false); }
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.standalone) {
      ref.listen(activeLearningTabProvider, (previous, next) {
        if (next == 2 && previous != 2) _reloadAfterNavigation();
      });
    }
    final Widget body;
    final session = _session;
    if (session != null) {
      body = session.isCompleted ? _results(session) : _question(session);
    } else {
      body = _setup();
    }
    return widget.standalone ? Scaffold(appBar: AppBar(title: const Text('Lesson practice')), body: SafeArea(child: body)) : body;
  }

  Widget _noticeView() => _notice == null ? const SizedBox.shrink() : Padding(
    padding: const EdgeInsets.only(bottom: 12), child: SurfaceCard(color: AppColors.roseTint,
      child: Text(_notice!, style:  TextStyle(color: AppColors.adapt(context, AppColors.ink)))));

  Widget _setup() {
    final path = ref.watch(learnerPathProvider).valueOrNull;
    final service = ref.watch(practiceServiceProvider);
    final available = service.valueOrNull?.localPool(_topic).length;
    final topicSupported = _source != PracticeSource.cached && _source != PracticeSource.review && _source != PracticeSource.challenge;
    final pool = service.valueOrNull;
    final options = path?.lessons.where((l) => l.id == _topic || (pool != null && pool.localPool(l.id).isNotEmpty)).toList() ?? <LearnerLesson>[];
    final topicValue = options.any((l) => l.id == _topic) ? _topic : null;
    return ListView(padding: const EdgeInsets.fromLTRB(24, 16, 24, 24), children: [
      const ScreenHeader(eyebrow: 'Learn by doing', title: 'Practise Gĩkũyũ.', subtitle: 'Choose a source and complete a finite session.'),
      SurfaceCard(color: AppColors.greenTint, onTap: _busy ? null : () => Navigator.push(context, MaterialPageRoute<void>(builder: (_) => GamesScreen(topicIds: widget.topicId == null ? null : (path?.lesson(widget.topicId!)?.sources.toSet() ?? {widget.topicId!})))), child:  Row(children: [Icon(Icons.sports_esports_outlined, color: AppColors.foreground(context, AppColors.green)), SizedBox(width: 12), Expanded(child: Text('Learning games · Bubble Pop and more')), Icon(Icons.chevron_right)])),
      const SizedBox(height: 12),
      _noticeView(),
      if (_busy) const LinearProgressIndicator(),
      for (final source in PracticeSource.values)
        Padding(padding: const EdgeInsets.only(bottom: 8), child: SurfaceCard(
          border: _source == source ? AppColors.terracotta : AppColors.line,
          color: _source == source ? AppColors.roseTint : AppColors.surface,
          onTap: _busy ? null : () => setState(() => _source = source),
          child: Row(children: [Icon(_source == source ? Icons.radio_button_checked : Icons.radio_button_off, color: AppColors.foreground(context, AppColors.terracotta)),
            const SizedBox(width: 12), Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(practiceSourceLabel(source), style: const TextStyle(fontWeight: FontWeight.bold)),
              Text(switch(source) {
                PracticeSource.daily => 'Bundled questions · no internet needed',
                PracticeSource.generated => 'Generate with Gemini · internet + key required',
                PracticeSource.mixed => 'AI questions combined with offline curriculum',
                PracticeSource.cached => '$_cached saved questions · offline',
                PracticeSource.review => '$_due due questions · offline',
                PracticeSource.challenge => 'Five questions personalised to recent mistakes · one saved session per day',
                PracticeSource.mistakes => 'Retry source-backed questions you last answered incorrectly',
              }, style:  TextStyle(color: AppColors.adapt(context, AppColors.muted), fontSize: 13)),
            ]))],
          ))),
      const SizedBox(height: 16),
      if (topicSupported) ...[
        const Eyebrow('Topic'),
        DropdownButtonFormField<String>(
          value: topicValue ?? 'all', isExpanded: true,
          decoration: const InputDecoration(labelText: 'Lesson'),
          items: [const DropdownMenuItem<String>(value: 'all', child: Text('All lessons')),
            for (final l in options) DropdownMenuItem<String>(value: l.id, child: Text(l.title, maxLines: 1, overflow: TextOverflow.ellipsis))],
          onChanged: _busy ? null : (value) => setState(() => _topic = value == 'all' ? null : value)),
        if (available != null) Padding(padding: const EdgeInsets.only(top: 8), child: Text('$available bundled questions for this selection.', style:  TextStyle(color: AppColors.adapt(context, AppColors.muted)))),
        const SizedBox(height: 16),
      ],
      if (_source != PracticeSource.challenge) ...[
      const Eyebrow('Session length'),
      const SizedBox(height: 8),
      Wrap(spacing: 8, children: [for (final n in [5,10,20,30]) ChoiceChip(label: Text('$n'), selected: _count == n, onSelected: _busy ? null : (_) => setState(() => _count = n))]),
      ] else const Text('Today’s challenge has up to five questions. Your existing session will resume or show results.'),
      const SizedBox(height: 12),
      FilledButton(onPressed: _busy || service.isLoading || service.hasError ? null : _start,
        child: Text(_busy ? 'Loading…' : 'Start practice')),
      if (service.hasError) TextButton(onPressed: () { ref.invalidate(studyContentProvider); ref.invalidate(practiceServiceProvider); _initialize(); }, child: const Text('Retry loading practice content')),
      if (_source == PracticeSource.generated || _source == PracticeSource.mixed) TextButton.icon(
        onPressed: _busy ? null : () => Navigator.push(context, MaterialPageRoute<void>(builder: (_) => const SettingsScreen())), icon: const Icon(Icons.key), label: const Text('Configure Gemini API key')),
      const SizedBox(height: 18),
      Text('Saved sessions', style: Theme.of(context).textTheme.titleLarge),
      if (_history.isEmpty) const Padding(padding: EdgeInsets.symmetric(vertical: 12), child: Text('Your completed and unfinished sessions will appear here.')),
      for (final s in _history.take(20)) ListTile(contentPadding: EdgeInsets.zero,
        title: Text(practiceSourceLabel(s.source)),
        subtitle: Text(s.isCompleted ? '${s.correctCount}/${s.questions.length} correct · ${_date(s.createdAt)}' : '${s.answeredCount}/${s.questions.length} answered · ${_date(s.createdAt)}'),
        trailing: Text(s.isCompleted ? 'Results' : 'Resume'),
        onTap: _busy ? null : () => _open(s)),
      if (_history.length > 20) const Text('Showing the 20 most recent sessions. All questions remain saved for revision.'),
    ]);
  }

  String _date(DateTime d) => '${d.day}/${d.month}/${d.year}';

  Widget _question(PracticeSession s) {
    final q = s.currentQuestion;
    final correct = q.userAnswer == q.correctIndex;
    return Column(children: [
      Expanded(child: ListView(key: ValueKey(q.id), padding: const EdgeInsets.fromLTRB(24, 12, 24, 24), children: [
        Row(children: [IconButton(tooltip: 'Save and exit', onPressed: _busy ? null : _exit, icon: const Icon(Icons.close)),
          Expanded(child: Text(practiceSourceLabel(s.source), textAlign: TextAlign.center, style: const TextStyle(fontWeight: FontWeight.w700))),
          Text('${s.currentIndex + 1} / ${s.questions.length}', style:  TextStyle(color: AppColors.foreground(context, AppColors.terracotta), fontWeight: FontWeight.w700))]),
        const SizedBox(height: 12), AppProgressBar(s.answeredCount / s.questions.length),
        const SizedBox(height: 12), _noticeView(),
        if (_busy) const LinearProgressIndicator(),
        Eyebrow(q.id.endsWith('|ai') ? 'AI-generated · source checked' : s.source == PracticeSource.review ? 'Revision' : 'Curriculum practice'),
        const SizedBox(height: 10), Text(learnerQuestionPrompt(q.prompt), style: Theme.of(context).textTheme.headlineSmall),
        const SizedBox(height: 20),
        for (var k = 0; k < q.options.length; k++) Padding(padding: const EdgeInsets.only(bottom: 10), child: SurfaceCard(
          color: q.isAnswered && k == q.correctIndex ? AppColors.greenTint : q.isAnswered && q.userAnswer == k ? AppColors.roseTint : AppColors.bg,
          border: q.isAnswered && k == q.correctIndex ? AppColors.green : q.isAnswered && q.userAnswer == k ? AppColors.terracotta : AppColors.line,
          onTap: _busy || q.isAnswered ? null : () => _answer(k),
          child: Row(children: [Icon(q.isAnswered && k == q.correctIndex ? Icons.check_circle : q.isAnswered && q.userAnswer == k ? Icons.cancel_outlined : Icons.radio_button_unchecked,
            color: q.isAnswered && k == q.correctIndex ? AppColors.foreground(context, AppColors.green) : AppColors.adapt(context, AppColors.muted)), const SizedBox(width: 12), Expanded(child: Text(q.options[k], style: const TextStyle(fontSize: 18, height: 1.4)))]))),
        if (q.isAnswered) SurfaceCard(color: correct ? AppColors.greenTint : AppColors.roseTint,
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(correct ? 'Correct' : 'Not quite', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20, color: correct ? AppColors.foreground(context, AppColors.green) : AppColors.foreground(context, AppColors.terracotta))),
            if (!correct) Padding(padding: const EdgeInsets.only(top: 8), child: Text('Correct answer: ${q.options[q.correctIndex]}')) ,
            if (learnerFeedback(q.explanation).isNotEmpty) SelectableText(learnerFeedback(q.explanation)),
            if (q.id.endsWith('|ai'))  Text('AI-generated; not native-speaker verified.', style: TextStyle(color: AppColors.adapt(context, AppColors.muted))),
            if (q.swahili.isNotEmpty) Text(q.swahili),
            _learningActions(q),
          ])),
      ])),
      if (q.isAnswered) SafeArea(top: false, child: Padding(padding: const EdgeInsets.fromLTRB(24, 4, 24, 12), child: SizedBox(width: double.infinity, child: FilledButton(
        onPressed: _busy ? null : _next, child: Text(s.currentIndex == s.questions.length - 1 ? 'See results' : 'Continue'))))),
    ]);
  }

  Widget _learningActions(PracticeQuestion q) {
    final source = ref.watch(learningSourceIndexProvider).valueOrNull?.resolve(q);
    if (source == null) return const SizedBox.shrink();
    return Wrap(spacing: 4, children: [
      TextButton.icon(onPressed: _busy ? null : () => openLearningSource(context,ref,source), icon: const Icon(Icons.menu_book_outlined), label: const Text('Review lesson')),
      if (q.isAnswered && q.userAnswer != q.correctIndex)
        TextButton.icon(onPressed: _busy ? null : () => askTutor(context,ref,
          mistakeTutorQuestion(q, source)),
          icon: const Icon(Icons.auto_awesome_outlined),label: const Text('Explain my mistake')),
    ]);
  }

  Widget _results(PracticeSession s) => ListView(padding: const EdgeInsets.all(24), children: [
    const ScreenHeader(eyebrow: 'Session complete', title: 'Review your progress.', subtitle: 'Your answers and revision schedule have been saved.'),
    SurfaceCard(color: AppColors.greenTint, child: Column(children: [
      Text('${s.correctCount} / ${s.questions.length}', style: Theme.of(context).textTheme.headlineMedium),
      const Text('Correct answers'), const SizedBox(height: 12), AppProgressBar(s.correctCount / s.questions.length, color: AppColors.green),
    ])),
    const SizedBox(height: 16), _noticeView(),
    Text('Answer review', style: Theme.of(context).textTheme.titleLarge),
    for (final q in s.questions) ExpansionTile(
      leading: Icon(q.userAnswer == q.correctIndex ? Icons.check_circle : Icons.cancel_outlined, color: q.userAnswer == q.correctIndex ? AppColors.foreground(context, AppColors.green) : AppColors.foreground(context, AppColors.terracotta)),
      title: Text(learnerQuestionPrompt(q.prompt)), subtitle: Text('Correct: ${q.options[q.correctIndex]}'),
      children: [Padding(padding: const EdgeInsets.all(16), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        if (q.userAnswer != null) Text('Your answer: ${q.options[q.userAnswer!]}'), const SizedBox(height: 8), if (learnerFeedback(q.explanation).isNotEmpty) SelectableText(learnerFeedback(q.explanation)), _learningActions(q),
      ]))]),
    FilledButton(onPressed: _busy ? null : _exit, child: const Text('Back to practice')),
  ]);
}
