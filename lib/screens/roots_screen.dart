import 'dart:math';

import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../games/game_content.dart';
import '../lessons/study_content.dart';
import '../roots/roots_content.dart';
import '../theme/app_theme.dart';
import '../widgets/common.dart';
import '../widgets/ui_kit.dart';
import 'games_screen.dart';

/// Mĩri ya Gĩkũyũ: where the language comes from, its dialects and its
/// idioms, told in short sections, each ending in one quick question.
class RootsScreen extends StatelessWidget {
  const RootsScreen({super.key});

  void _quiz(BuildContext context) {
    final rounds = buildGameRounds(const StudyContent({}, []), GameMode.roots, limit: 8, random: Random());
    GamesScreen.playRounds(context, GameMode.roots, rounds);
  }

  @override
  Widget build(BuildContext context) {
    final muted = AppColors.adapt(context, AppColors.muted);
    return Scaffold(
      appBar: flatAppBar(context),
      body: ListView(
        key: const Key('roots_list'),
        padding: EdgeInsets.fromLTRB(20, 0, 20, 24 + MediaQuery.paddingOf(context).bottom),
        children: [
          PageHero(
            key: const Key('roots_hero'),
            eyebrow: 'Mĩri ya Gĩkũyũ · Roots',
            title: 'Where your language comes from.',
            subtitle: 'Its family, its home, its dialects, and the elders and singers who kept its idioms alive.',
            icon: LucideIcons.sprout,
            colors: AppPalettes.earth,
            children: [
              Wrap(spacing: 8, runSpacing: 8, children: [
                for (final f in rootsSections.first.facts) GlassChip(label: '${f.label}: ${f.text}'),
              ]),
            ],
          ),
          const SizedBox(height: 22),
          for (var i = 0; i < rootsSections.length; i++) ...[
            _SectionCard(section: rootsSections[i], number: i + 1),
            const SizedBox(height: 18),
          ],
          TexturedCard(
            key: const Key('roots_quiz'),
            colors: AppPalettes.fromAccent(const Color(0xFF6B4A2E)),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const IconBubble(LucideIcons.trophy, onDark: true, size: 46),
              const SizedBox(height: 14),
              Text('Ready for the Roots quiz?', style: Theme.of(context).textTheme.headlineSmall?.copyWith(color: Colors.white)),
              const SizedBox(height: 6),
              Text('Eight questions on everything above. It counts towards your game XP.',
                style: TextStyle(color: Colors.white.withValues(alpha: .85))),
              const SizedBox(height: 16),
              ArrowPillButton(onDark: true, label: 'Start the quiz', onPressed: () => _quiz(context)),
            ]),
          ),
          const SizedBox(height: 18),
          Row(key: const Key('roots_source'), crossAxisAlignment: CrossAxisAlignment.start, children: [
            Icon(LucideIcons.bookOpen, size: 16, color: muted),
            const SizedBox(width: 8),
            Expanded(child: Text('Retold from $rootsSource',
              style: TextStyle(color: muted, fontSize: 12.5, height: 1.4))),
          ]),
        ],
      ),
    );
  }
}

class _SectionCard extends StatelessWidget {
  const _SectionCard({required this.section, required this.number});
  final RootsSection section;
  final int number;
  @override
  Widget build(BuildContext context) {
    final accent = AppColors.foreground(context, AppColors.terracotta);
    return RaisedTile(
      key: Key('roots_section_${section.id}'),
      padding: const EdgeInsets.fromLTRB(18, 18, 18, 18),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Container(width: 32, height: 32, alignment: Alignment.center,
            decoration: BoxDecoration(shape: BoxShape.circle, color: accent.withValues(alpha: .14)),
            child: Text('$number', textScaler: TextScaler.noScaling, style: TextStyle(color: accent, fontWeight: FontWeight.w700))),
          const SizedBox(width: 10),
          Expanded(child: Eyebrow(section.kikuyu)),
        ]),
        const SizedBox(height: 10),
        Text(section.title, style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 8),
        for (final p in section.paragraphs) Padding(padding: const EdgeInsets.only(bottom: 10),
          child: Text(p, style: const TextStyle(fontSize: 15, height: 1.5))),
        if (section.id == 'dialects') ...[
          const SizedBox(height: 4),
          const _DialectList(),
          const SizedBox(height: 14),
        ],
        if (section.facts.isNotEmpty && section.id != 'bantu') ...[
          Wrap(spacing: 8, runSpacing: 8, children: [
            for (final f in section.facts) PillTag('${f.label}: ${f.text}', bg: AppColors.greenTint, fg: AppColors.green),
          ]),
          const SizedBox(height: 14),
        ],
        QuickCheck(question: section.check, key: Key('roots_check_${section.id}')),
      ]),
    );
  }
}

/// Mutahi's seven dialects, each with where it is spoken.
class _DialectList extends StatelessWidget {
  const _DialectList();
  @override
  Widget build(BuildContext context) {
    final muted = AppColors.adapt(context, AppColors.muted);
    final line = AppColors.adapt(context, AppColors.line);
    return Container(
      key: const Key('roots_dialects'),
      decoration: BoxDecoration(borderRadius: BorderRadius.circular(16), border: Border.all(color: line)),
      child: Column(children: [
        for (var i = 0; i < mutahiDialects.length; i++) ...[
          if (i > 0) Divider(height: 1, color: line),
          Padding(padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10), child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Icon(LucideIcons.mapPin, size: 16, color: AppColors.foreground(context, AppColors.green)),
            const SizedBox(width: 8),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(mutahiDialects[i].name, style: const TextStyle(fontWeight: FontWeight.w700)),
              Text(mutahiDialects[i].where + (mutahiDialects[i].alsoCalled == null ? '' : ' · also ${mutahiDialects[i].alsoCalled}'),
                style: TextStyle(color: muted, fontSize: 13)),
            ])),
          ])),
        ],
      ]),
    );
  }
}

/// One question with four answers in a fixed shuffled order, then the reason.
class QuickCheck extends StatefulWidget {
  const QuickCheck({super.key, required this.question});
  final RootsQuestion question;
  @override
  State<QuickCheck> createState() => _QuickCheckState();
}

class _QuickCheckState extends State<QuickCheck> {
  late final List<String> _options = [widget.question.answer, ...widget.question.wrong]
    ..shuffle(Random(widget.question.question.hashCode));
  String? _picked;

  @override
  Widget build(BuildContext context) {
    final q = widget.question;
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Row(children: [
        Icon(LucideIcons.circleHelp, size: 18, color: AppColors.foreground(context, AppColors.gold)),
        const SizedBox(width: 6),
        const Flexible(child: Text('QUICK CHECK', style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700, letterSpacing: .6))),
      ]),
      const SizedBox(height: 6),
      Text(q.question, style: Theme.of(context).textTheme.titleMedium),
      const SizedBox(height: 10),
      for (var i = 0; i < _options.length; i++) Padding(padding: const EdgeInsets.only(bottom: 8), child: AnswerTile(
        label: _options[i], index: i, fontSize: 15,
        look: _picked == null ? AnswerLook.idle
          : _options[i] == q.answer ? AnswerLook.correct
          : _options[i] == _picked ? AnswerLook.wrong : AnswerLook.faded,
        onTap: _picked == null ? () => setState(() => _picked = _options[i]) : null,
      )),
      if (_picked != null) ResultTile(right: _picked == q.answer,
        title: _picked == q.answer ? 'Nĩ ma! That\u2019s right.' : 'Not quite',
        children: [Text(q.why)]),
    ]);
  }
}
