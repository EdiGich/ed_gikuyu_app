import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../idioms/idioms_data.dart';
import '../theme/app_theme.dart';
import '../widgets/common.dart';
import '../widgets/ui_kit.dart';

/// The idioms' accent: indigo dusk on light pages, a soft lilac on dark ones.
Color idiomAccent(BuildContext context) => Theme.of(context).brightness == Brightness.dark
    ? const Color(0xFFC9BEF0) : AppPalettes.dusk.first;

/// Ciugo: Gĩkũyũ idioms. An idiom of the day to guess, then every idiom by theme.
class IdiomsScreen extends ConsumerStatefulWidget {
  const IdiomsScreen({super.key, this.now});
  /// The date that picks the idiom of the day; defaults to today.
  final DateTime? now;
  @override
  ConsumerState<IdiomsScreen> createState() => _IdiomsScreenState();
}

class _IdiomsScreenState extends ConsumerState<IdiomsScreen> {
  String? _theme; // null: every theme
  final _open = <int>{};

  @override
  Widget build(BuildContext context) {
    final book = ref.watch(idiomsProvider);
    return Scaffold(
      appBar: flatAppBar(context),
      body: book.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Padding(padding: const EdgeInsets.all(24), child: Column(mainAxisSize: MainAxisSize.min, children: [
          const Text('The idioms could not be loaded.', textAlign: TextAlign.center),
          TextButton(onPressed: () => ref.invalidate(idiomsProvider), child: const Text('Try again')),
        ]))),
        data: _list,
      ),
    );
  }

  Widget _list(IdiomBook book) {
    final today = book.ofTheDay(widget.now ?? DateTime.now());
    final shown = _theme == null ? book.themes : book.themes.where((t) => t.id == _theme).toList();
    return ListView(
      key: const Key('idioms_list'),
      padding: EdgeInsets.fromLTRB(20, 0, 20, 24 + MediaQuery.paddingOf(context).bottom),
      children: [
        ScreenHeader(eyebrow: 'Ciugo · Idioms', title: 'Words that mean more.',
          subtitle: '${book.idioms.length} Gĩkũyũ idioms: what the words say, and what they really mean.'),
        IdiomOfTheDay(idiom: today, theme: book.themeOf(today)),
        const SizedBox(height: 26),
        const KenteHeading('Browse by theme'),
        const SizedBox(height: 10),
        _ThemeChips(themes: book.themes, selected: _theme, onSelected: (id) => setState(() => _theme = id)),
        for (final theme in shown) ...[
          const SizedBox(height: 22),
          KenteHeading('${theme.label} · ${theme.kikuyu}'),
          const SizedBox(height: 10),
          for (final idiom in book.idioms.where((i) => i.theme == theme.id)) Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: IdiomCard(idiom: idiom, open: _open.contains(idiom.id),
              onTap: () => setState(() => _open.contains(idiom.id) ? _open.remove(idiom.id) : _open.add(idiom.id))),
          ),
        ],
        const SizedBox(height: 16),
        _SourceNote(source: book.source),
      ],
    );
  }
}

/// Today's idiom on a dusk card: guess from the words, then reveal the meaning.
class IdiomOfTheDay extends StatefulWidget {
  const IdiomOfTheDay({super.key, required this.idiom, required this.theme});
  final Idiom idiom;
  final IdiomTheme theme;
  @override
  State<IdiomOfTheDay> createState() => _IdiomOfTheDayState();
}

class _IdiomOfTheDayState extends State<IdiomOfTheDay> {
  bool _shown = false;
  @override
  Widget build(BuildContext context) {
    final i = widget.idiom;
    final soft = Colors.white.withValues(alpha: .82);
    return TexturedCard(
      key: const Key('idiom_of_the_day'),
      colors: AppPalettes.dusk,
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          const IconBubble(LucideIcons.messageSquareQuote, onDark: true, size: 46),
          const SizedBox(width: 12),
          Expanded(child: Text('IDIOM OF THE DAY', style: TextStyle(color: soft,
            fontSize: 12, fontWeight: FontWeight.w600, letterSpacing: .6))),
        ]),
        const SizedBox(height: 18),
        Text(i.kikuyu, style: Theme.of(context).textTheme.headlineSmall?.copyWith(color: Colors.white, fontSize: 26)),
        const SizedBox(height: 4),
        Text('Literally: “${i.literal}”', style: TextStyle(color: soft, fontSize: 15, fontStyle: FontStyle.italic)),
        const SizedBox(height: 18),
        AnimatedSize(duration: const Duration(milliseconds: 220), curve: Curves.easeOut, alignment: Alignment.topLeft,
          child: _shown
            ? Semantics(liveRegion: true, child: Container(
                key: const Key('idiom_of_the_day_meaning'),
                width: double.infinity,
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(color: Colors.white.withValues(alpha: .12), borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: AppColors.gold.withValues(alpha: .7))),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('IT MEANS', style: TextStyle(color: AppColors.gold, fontSize: 11.5, fontWeight: FontWeight.w700, letterSpacing: .6)),
                  const SizedBox(height: 4),
                  Text(i.meaning, style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w700)),
                  const SizedBox(height: 8),
                  Text(i.note, style: TextStyle(color: soft, fontSize: 13.5, height: 1.4)),
                ]),
              ))
            : Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('What do you think it means?', style: TextStyle(color: soft, fontSize: 14)),
                const SizedBox(height: 12),
                ArrowPillButton(onDark: true, label: 'Show the meaning', onPressed: () => setState(() => _shown = true)),
              ]),
        ),
        const SizedBox(height: 14),
        GlassChip(label: widget.theme.label),
      ]),
    );
  }
}

class _ThemeChips extends StatelessWidget {
  const _ThemeChips({required this.themes, required this.selected, required this.onSelected});
  final List<IdiomTheme> themes;
  final String? selected;
  final ValueChanged<String?> onSelected;
  @override
  Widget build(BuildContext context) {
    final accent = idiomAccent(context);
    Widget chip(String label, String? id) => Padding(padding: const EdgeInsets.only(right: 8), child: ChoiceChip(
      label: Text(label), selected: selected == id, showCheckmark: false,
      selectedColor: accent.withValues(alpha: .18),
      side: BorderSide(color: selected == id ? accent : AppColors.adapt(context, AppColors.line)),
      shape: const StadiumBorder(),
      labelStyle: TextStyle(color: selected == id ? accent : AppColors.adapt(context, AppColors.ink), fontWeight: FontWeight.w600),
      onSelected: (_) => onSelected(id)));
    return SizedBox(height: 44, child: ListView(key: const Key('idiom_themes'), scrollDirection: Axis.horizontal, children: [
      chip('All', null),
      for (final t in themes) chip(t.label, t.id),
    ]));
  }
}

/// One idiom: the words, what they say, what they mean. Tap for the story behind it.
class IdiomCard extends StatelessWidget {
  const IdiomCard({super.key, required this.idiom, required this.open, required this.onTap});
  final Idiom idiom;
  final bool open;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) {
    final accent = idiomAccent(context);
    final muted = AppColors.adapt(context, AppColors.muted);
    return Semantics(
      expanded: open,
      child: RaisedTile(
        key: Key('idiom_${idiom.id}'), textured: false, accent: AppColors.gold, onTap: onTap,
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Expanded(child: Text(idiom.kikuyu, style: Theme.of(context).textTheme.titleMedium?.copyWith(color: accent, fontWeight: FontWeight.w700))),
            const SizedBox(width: 8),
            AnimatedRotation(turns: open ? .5 : 0, duration: const Duration(milliseconds: 200),
              child: Icon(LucideIcons.chevronDown, size: 20, color: muted)),
          ]),
          const SizedBox(height: 2),
          Text('“${idiom.literal}”', style: TextStyle(color: muted, fontStyle: FontStyle.italic, fontSize: 13.5)),
          const SizedBox(height: 8),
          Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Padding(padding: const EdgeInsets.only(top: 3), child: Icon(LucideIcons.cornerDownRight, size: 16, color: AppColors.foreground(context, AppColors.terracotta))),
            const SizedBox(width: 6),
            Expanded(child: Text(idiom.meaning, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15))),
          ]),
          AnimatedSize(duration: const Duration(milliseconds: 200), curve: Curves.easeOut, alignment: Alignment.topLeft,
            child: !open ? const SizedBox(width: double.infinity) : Padding(
              padding: const EdgeInsets.only(top: 10),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(idiom.note, style: TextStyle(color: AppColors.adapt(context, AppColors.ink), fontSize: 13.5, height: 1.45)),
                if (idiom.example != null) ...[
                  const SizedBox(height: 10),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
                    decoration: BoxDecoration(color: accent.withValues(alpha: .10), borderRadius: BorderRadius.circular(14),
                      border: Border(left: BorderSide(color: accent, width: 3))),
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      SelectableText(idiom.example!, style: const TextStyle(fontWeight: FontWeight.w600)),
                      if (idiom.exampleEnglish != null) ...[
                        const SizedBox(height: 2),
                        Text(idiom.exampleEnglish!, style: TextStyle(color: muted, fontSize: 13)),
                      ],
                    ]),
                  ),
                ],
              ]),
            )),
        ]),
      ),
    );
  }
}

class _SourceNote extends StatelessWidget {
  const _SourceNote({required this.source});
  final String source;
  @override
  Widget build(BuildContext context) {
    final muted = AppColors.adapt(context, AppColors.muted);
    return Row(key: const Key('idioms_source'), crossAxisAlignment: CrossAxisAlignment.start, children: [
      Icon(LucideIcons.bookOpen, size: 16, color: muted),
      const SizedBox(width: 8),
      Expanded(child: Text('Drawn from $source The explanations are retold briefly for learners. '
        'The study\u2019s speakers use the southern dialect, so some idioms may differ where you are.',
        style: TextStyle(color: muted, fontSize: 12.5, height: 1.4))),
    ]);
  }
}
