import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../learning/learning_links.dart';
import '../learning/learning_navigation.dart';
import '../learning/learning_providers.dart';
import '../learning/learning_summary.dart';
import '../models/practice.dart';
import '../providers.dart';
import '../theme/app_theme.dart';
import '../widgets/common.dart';
import '../widgets/cultural_icons.dart';
import '../widgets/ui_kit.dart';
import 'practice_screen.dart';
import 'settings_screen.dart';
import 'games_screen.dart';
import 'backup_screen.dart';
import 'appearance_screen.dart';
import 'about_sources_screen.dart';

class ProgressScreen extends ConsumerWidget {
  const ProgressScreen({super.key});

  void _push(BuildContext context, Widget screen) =>
      Navigator.push(context, MaterialPageRoute<void>(builder: (_) => screen));

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(learningSummaryProvider);
    final muted = AppColors.adapt(context, AppColors.muted);
    return RefreshIndicator(
      onRefresh: () async {
        ref.invalidate(learningSummaryProvider);
        try { await ref.read(learningSummaryProvider.future); } catch (_) { /* the error state is displayed below */ }
      },
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: EdgeInsets.fromLTRB(24, 16, 24, 24 + MediaQuery.paddingOf(context).bottom),
        children: [
          const ScreenHeader(eyebrow: 'Your growing roots', title: 'Look how far you’ve come.',
            subtitle: 'Your actual learning activity, saved on this device.'),
          state.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (_, __) => RaisedTile(child: Column(children: [
              const Text('Could not load learning records.'),
              TextButton(onPressed: () => ref.invalidate(learningSummaryProvider), child: const Text('Retry')),
            ])),
            data: (s) => _summary(context, ref, s),
          ),
          const SizedBox(height: 16),
          const GameRewardsCard(),
          const SizedBox(height: 26),
          const KenteHeading('Saved learning notes'),
          const SizedBox(height: 12),
          ref.watch(savedNotesProvider).when(
            loading: () => const LinearProgressIndicator(),
            error: (_, __) => const Text('Could not read saved notes.'),
            data: (notes) => notes.isEmpty
                ? Text('Save explanations from Mũrutani to revisit here offline.', style: TextStyle(color: muted))
                : GroupedCard(dividerIndent: 16, children: [
                    for (final note in notes) ExpansionTile(
                      shape: const Border(), collapsedShape: const Border(),
                      leading: const IconBubble(LucideIcons.notebookPen, color: AppColors.green, size: 38),
                      title: Text(note.userPrompt, maxLines: 2, overflow: TextOverflow.ellipsis),
                      subtitle: Text('${note.createdAt.toLocal().day}/${note.createdAt.toLocal().month}/${note.createdAt.toLocal().year}'),
                      children: [Padding(padding: const EdgeInsets.all(16), child: SelectableText(note.aiCorrection))],
                    ),
                  ]),
          ),
          const SizedBox(height: 26),
          const KenteHeading('Settings & more'),
          const SizedBox(height: 12),
          GroupedCard(children: [
            GroupedRow(icon: LucideIcons.sunMoon, accent: AppColors.gold, title: 'Appearance',
              subtitle: 'Light, dark or device theme', onTap: () => _push(context, const AppearanceScreen())),
            GroupedRow(icon: LucideIcons.archive, accent: AppColors.green, title: 'Learning backup & restore',
              subtitle: 'Save your local progress, vocabulary, games and notes.', onTap: () => _push(context, const BackupScreen())),
            GroupedRow(icon: LucideIcons.keyRound, accent: AppColors.terracotta, title: 'AI Tutor settings',
              subtitle: 'Personal Gemini API key', onTap: () => _push(context, const SettingsScreen())),
            GroupedRow(icon: LucideIcons.info, accent: AppColors.green, title: 'About & sources',
              subtitle: 'Project repository and material credits', onTap: () => _push(context, const AboutSourcesScreen())),
          ]),
        ],
      ),
    );
  }

  Widget _summary(BuildContext context, WidgetRef ref, LearningSummary s) {
    final muted = AppColors.adapt(context, AppColors.muted);
    final activeCount = s.week.where(s.activeDays.contains).length;
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      TexturedCard(
        key: const Key('progress_completion'),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            const IconBubble(LucideIcons.route, onDark: true, size: 44),
            const SizedBox(width: 12),
            Expanded(child: Text('CURRICULUM COMPLETION', style: TextStyle(color: Colors.white.withValues(alpha: .8),
              fontSize: 12, fontWeight: FontWeight.w600, letterSpacing: .6))),
          ]),
          const SizedBox(height: 14),
          Text('${s.learnedTopics} / ${s.totalTopics}', style: Theme.of(context).textTheme.headlineMedium?.copyWith(color: Colors.white)),
          Text('Topics marked learned (not a mastery score).', style: TextStyle(color: Colors.white.withValues(alpha: .85))),
          const SizedBox(height: 14),
          AppProgressBar(s.completion, color: AppColors.gold, track: Colors.white24),
        ]),
      ),
      const SizedBox(height: 14),
      TileGrid(children: [
        StatTile(value: '${s.completedSessions}', label: 'Completed practice', icon: LucideIcons.listChecks, accent: AppColors.green),
        StatTile(value: '${s.answered}', label: 'Answers recorded', icon: LucideIcons.messageSquare),
        StatTile(value: s.accuracy == null ? '—' : '${(s.accuracy! * 100).round()}%', label: 'Practice accuracy', icon: LucideIcons.percent, accent: AppColors.gold),
        StatTile(value: '${s.todayAnswers}', label: 'Answers today', icon: LucideIcons.calendarCheck, accent: AppColors.green),
        StatTile(value: '${s.tutorTurns}', label: 'Retained tutor turns', glyph: const MugumoIcon()),
        StatTile(value: '${s.savedNotes}', label: 'Saved notes', icon: LucideIcons.notebookPen, accent: AppColors.gold),
      ]),
      const SizedBox(height: 26),
      const KenteHeading('Activity · last 7 days'),
      const SizedBox(height: 12),
      RaisedTile(
        key: const Key('progress_week'),
        accent: AppColors.green, padding: const EdgeInsets.fromLTRB(10, 14, 10, 14),
        child: Column(children: [
          Row(children: [
            for (final day in s.week) Expanded(child: _DayDot(day: day.substring(8), active: s.activeDays.contains(day))),
          ]),
          const SizedBox(height: 12),
          Text('$activeCount/7 active days · recorded reading, practice or retained tutor activity',
            textAlign: TextAlign.center, style: TextStyle(color: muted, fontSize: 12)),
        ]),
      ),
      const SizedBox(height: 16),
      RaisedTile(
        key: const Key('progress_due'),
        color: AppColors.greenTint, accent: AppColors.green, padding: const EdgeInsets.all(16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            const IconBubble(LucideIcons.history, color: AppColors.green, size: 44),
            const SizedBox(width: 12),
            Expanded(child: Text('${s.due} questions due for revision', style: Theme.of(context).textTheme.titleLarge)),
          ]),
          const SizedBox(height: 8),
          const Text('Review previously answered questions according to their saved schedule.'),
          const SizedBox(height: 14),
          ArrowPillButton(label: 'Start due revision', onPressed: s.due == 0 ? null
            : () => _push(context, const PracticeScreen(standalone: true, initialSource: PracticeSource.review))),
        ]),
      ),
      const SizedBox(height: 26),
      const KenteHeading('Topics to revisit'),
      const SizedBox(height: 6),
      Text('Based on the latest answer to each source-linked question, not on estimated mastery.', style: TextStyle(color: muted)),
      if (s.reviews.isEmpty)
        const Padding(padding: EdgeInsets.symmetric(vertical: 12), child: Text('No outstanding source-linked mistakes recorded yet.')),
      for (final review in s.reviews) Padding(
        padding: const EdgeInsets.only(top: 12),
        child: RaisedTile(accent: AppColors.terracotta, padding: const EdgeInsets.all(16), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const IconBubble(LucideIcons.rotateCcw, color: AppColors.terracotta, size: 38),
            const SizedBox(width: 12),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('${review.topic.node.id} · ${review.topic.node.title}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
              Text('${review.missed} of ${review.attempted} distinct questions missed on latest attempt'),
            ])),
          ]),
          const SizedBox(height: 8),
          Text('Recent mistake: ${review.example.prompt}', maxLines: 3, overflow: TextOverflow.ellipsis, style: TextStyle(color: muted)),
          Wrap(spacing: 4, children: [
            TextButton.icon(onPressed: () => openLearningTopic(context, ref, review.topic),
              icon: const Icon(LucideIcons.bookOpen, size: 18), label: const Text('Read lesson')),
            if (review.localCount > 0) TextButton.icon(
              onPressed: () => _push(context, PracticeScreen(standalone: true, topicId: review.topic.node.id, initialSource: PracticeSource.mistakes)),
              icon: const Icon(LucideIcons.zap, size: 18), label: const Text('Retry mistakes')),
            TextButton.icon(onPressed: () => askTutor(context, ref, mistakeTutorQuestion(review.example, review.exampleSource)),
              icon: const MugumoIcon(size: 18), label: const Text('Ask tutor')),
          ]),
        ])),
      ),
      if (s.unattributed > 0) Padding(padding: const EdgeInsets.only(top: 8), child: Text(
        '${s.unattributed} answers have no unambiguous current grammar source; included in total accuracy, excluded from topic recommendations.',
        style: TextStyle(color: muted, fontSize: 12))),
      for (final warning in s.warnings) Padding(padding: const EdgeInsets.only(top: 8),
        child: Text(warning, style: TextStyle(color: AppColors.foreground(context, AppColors.terracotta)))),
    ]);
  }
}

/// One day of the week: a filled green circle with a tick when active.
class _DayDot extends StatelessWidget {
  const _DayDot({required this.day, required this.active});
  final String day;
  final bool active;
  @override
  Widget build(BuildContext context) {
    final green = AppColors.foreground(context, AppColors.green);
    return Semantics(
      label: 'Day $day, ${active ? 'active' : 'no activity'}', excludeSemantics: true,
      child: Column(children: [
        Container(
          width: 32, height: 32,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: active ? AppColors.green : Colors.transparent,
            border: Border.all(color: active ? AppColors.green : AppColors.adapt(context, AppColors.line), width: 2),
          ),
          child: active ? const Icon(LucideIcons.check, size: 16, color: Colors.white) : null,
        ),
        const SizedBox(height: 4),
        Text(day, style: TextStyle(fontSize: 12, color: active ? green : AppColors.adapt(context, AppColors.muted))),
      ]),
    );
  }
}
