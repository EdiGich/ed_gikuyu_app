import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../learning/learning_links.dart';
import '../learning/learning_providers.dart';
import '../learning/learning_summary.dart';
import '../models/practice.dart';
import '../lessons/study_content.dart';
import '../theme/app_theme.dart';
import '../widgets/common.dart';
import 'practice_screen.dart';
import 'proverbs_screen.dart';
import 'games_screen.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key, required this.onGoTo});
  final void Function(int) onGoTo;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final summary = ref.watch(learningSummaryProvider);
    final s = summary.valueOrNull;
    final session = s?.incompleteSession;
    return ListView(padding: const EdgeInsets.fromLTRB(24, 16, 24, 24), children: [
      const ScreenHeader(eyebrow: 'Gĩkũyũ', title: 'Your roots, rediscovered.', subtitle: 'Continue learning at your own pace.', trailing: PillTag('On device', bg: AppColors.surface, fg: AppColors.muted)),
      summary.when(
        loading: () => const LinearProgressIndicator(),
        error: (_, __) => SurfaceCard(child: Column(children: [
          const Text('Could not read your learning progress.'),
          TextButton(onPressed: () => ref.invalidate(learningSummaryProvider), child: const Text('Retry')),
          TextButton(onPressed: () => onGoTo(1), child: const Text('Open lessons')),
        ])),
        data: (s) => _next(context, ref, s),
      ),
      const SizedBox(height: 16),

      // Proverbs button moved UP - now at the top after learning progress
      SurfaceCard(
        onTap: () => Navigator.push(context, MaterialPageRoute<void>(builder: (_) => const ProverbsScreen())),
        color: AppColors.terracotta.withValues(alpha: 0.1),
        border: AppColors.terracotta,
        child: const Row(children: [
          Icon(Icons.format_quote_rounded, color: AppColors.terracotta, size: 28),
          SizedBox(width: 12),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('Thimo · Proverbs', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
            Text('Read, save and share sayings from the elders.', style: TextStyle(fontSize: 14)),
          ])),
          Icon(Icons.chevron_right),
        ]),
      ),
      const SizedBox(height: 16),

      if (s != null) ...[
        if (session != null) ...[
          SurfaceCard(onTap: () => Navigator.push(context, MaterialPageRoute<void>(builder: (_) => PracticeScreen(standalone: true, sessionId: session.id))), child: Row(children: [
            const Icon(Icons.play_circle_outline, color: AppColors.terracotta), const SizedBox(width: 12), Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Text('Resume practice', style: TextStyle(fontWeight: FontWeight.bold)), Text('${session.answeredCount}/${session.questions.length} answered · ${practiceSourceLabel(session.source)}'),
            ])), const Icon(Icons.chevron_right), ])), const SizedBox(height: 12),
        ],
        SurfaceCard(onTap: s.due > 0 ? () => Navigator.push(context, MaterialPageRoute<void>(builder: (_) => const PracticeScreen(standalone: true, initialSource: PracticeSource.review))) : () => onGoTo(2), child: Row(children: [
          const Icon(Icons.history, color: AppColors.terracotta), const SizedBox(width: 12), Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(s.due == 0 ? 'No revisions due' : '${s.due} questions due for revision', style: const TextStyle(fontWeight: FontWeight.bold)),
            Text(s.due == 0 ? 'Start a fresh offline practice session.' : 'Revisit scheduled questions offline.'),
          ])), const Icon(Icons.chevron_right), ])), const SizedBox(height: 12),
        if (s.reviews.isNotEmpty) ...[
          SurfaceCard(onTap: () => onGoTo(3), child: Row(children: [const Icon(Icons.psychology_outlined, color: AppColors.terracotta), const SizedBox(width: 12), Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Text('Focus your next review', style: TextStyle(fontWeight: FontWeight.bold)), Text(s.reviews.first.topic.node.title), Text('${s.reviews.first.missed} latest answers missed · See progress'),
          ])), const Icon(Icons.chevron_right)])), const SizedBox(height: 12),
        ],
        for (final warning in s.warnings) Text(warning, style: const TextStyle(color: AppColors.terracotta)),
      ],

      ref.watch(studyContentProvider).maybeWhen(data: (study) => _dailyExample(context, ref, study), orElse: () => const SizedBox.shrink()),
      const SizedBox(height: 12),

      // AI Tutor
      SurfaceCard(onTap: () => onGoTo(4), child: const Row(children: [
        Icon(Icons.auto_awesome_outlined, color: AppColors.terracotta), SizedBox(width: 12), Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text('Mũrutani · AI Tutor', style: TextStyle(fontWeight: FontWeight.bold)), Text('Ask a question or search the offline grammar.') ])), Icon(Icons.chevron_right)])), const SizedBox(height: 12),

      // Games Button - Neon Green with animated icon
      GamesButton(onTap: () => Navigator.push(context, MaterialPageRoute<void>(builder: (_) => const GamesScreen()))),
      const SizedBox(height: 12),

      // Proverbs (also accessible from bottom navigation)
      SurfaceCard(onTap: () => Navigator.push(context, MaterialPageRoute<void>(builder: (_) => const ProverbsScreen())), child: const Row(children: [
        Icon(Icons.format_quote_rounded, color: AppColors.terracotta), SizedBox(width: 12), Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text('Thimo · Proverbs', style: TextStyle(fontWeight: FontWeight.bold)), Text('Read, save and share sayings from the elders.')])), Icon(Icons.chevron_right),
      ])),
    ]);
  }

  Widget _dailyExample(BuildContext context, WidgetRef ref, StudyContent study) {
    final examples = <({TeachingCard card, LearningSource source})>[];
    for (final e in study.slides.entries) {
      final parts = e.key.split(':');
      final slideIndex = int.tryParse(parts.last);
      if (slideIndex == null) continue;
      for (final card in e.value.where((c) => c.kind == 'pair' && c.form.isNotEmpty && c.meaning.isNotEmpty)) {
        examples.add((card: card, source: LearningSource(parts.first, slideIndex)));
      }
    }
    if (examples.isEmpty) return const SizedBox.shrink();
    final now = DateTime.now();
    final day = DateTime.utc(now.year, now.month, now.day).difference(DateTime.utc(2020)).inDays;
    final example = examples[day % examples.length];
    return SurfaceCard(onTap: () => openLearningSource(context, ref, example.source), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      const Eyebrow('Word or phrase of the day', color: AppColors.muted), const SizedBox(height: 8),
      Text(example.card.form, style: Theme.of(context).textTheme.headlineSmall), Text(example.card.meaning), const SizedBox(height: 8),
      Text('Grammar ${example.source.lessonId} · Tap to read the source', style: const TextStyle(color: AppColors.muted, fontSize: 12)),
    ]));
  }

  Widget _next(BuildContext context, WidgetRef ref, LearningSummary s) {
    final topic = s.resumeTopic;
    return Container(padding: const EdgeInsets.all(20), decoration: BoxDecoration(color: AppColors.terracotta, borderRadius: BorderRadius.circular(26)), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      const Text('YOUR NEXT STEP', style: TextStyle(color: Colors.white70, fontSize: 12, fontWeight: FontWeight.bold)), const SizedBox(height: 10),
      Text(topic?.node.title ?? 'All learning topics marked complete.', style: Theme.of(context).textTheme.headlineSmall?.copyWith(color: Colors.white)),
      const SizedBox(height: 8), Text(topic == null ? 'Revisit the grammar or practise what you learned.' : s.resumePage == null ? '${topic.node.id} · Stage ${topic.chapter.number}' : '${topic.node.id} · Resume source slide ${s.resumePage}', style: const TextStyle(color: Colors.white70)),
      const SizedBox(height: 14), AppProgressBar(s.completion, color: Colors.white, track: const Color(0x55000000)), const SizedBox(height: 8),
      Text('${s.learnedTopics}/${s.totalTopics} topics marked learned', style: const TextStyle(color: Colors.white70)), const SizedBox(height: 14),
      PrimaryButton(topic == null ? 'Browse lessons' : s.resumePage == null ? 'Start topic' : 'Continue lesson', inverted: true, onTap: topic == null ? () => onGoTo(1) : () => openLearningTopic(context, ref, topic, readingPage: s.resumePage)),
    ]));
  }
}