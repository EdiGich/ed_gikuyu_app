import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../theme/app_theme.dart';
import '../widgets/cultural_icons.dart';
import '../widgets/ui_kit.dart';

/// Whether the welcome tour has been seen. True by default, so only a real
/// first launch (loaded at startup) shows it.
final welcomeSeenProvider = StateProvider<bool>((_) => true);

/// Remembers the tour in a one-word file, like the appearance setting.
class WelcomeStore {
  static Future<File> _file() async => File(p.join((await getApplicationSupportDirectory()).path, 'welcome.txt'));
  static Future<bool> load() async {
    try { return (await (await _file()).readAsString()).trim() == 'seen'; } catch (_) { return false; }
  }
  static Future<void> save() async {
    try {
      final file = await _file();
      final temp = File('${file.path}.tmp');
      await temp.writeAsString('seen', flush: true);
      await temp.rename(file.path);
    } catch (_) { /* the tour shows again next time; nothing else depends on it */ }
  }
}

class WelcomePage {
  const WelcomePage({required this.eyebrow, required this.title, required this.body, required this.colors, this.icon, this.glyph});
  final String eyebrow, title, body;
  final List<Color> colors;
  final IconData? icon;
  final Widget? glyph;
}

const welcomePages = <WelcomePage>[
  WelcomePage(eyebrow: 'Lessons', icon: LucideIcons.bookOpenText, colors: AppPalettes.forest,
    title: 'Wĩ mwega, Wanjikũ!',
    body: 'Let\u2019s learn Gĩkũyũ one step at a time. Short lessons take you from greetings to stories, and you can pick up where you left off. Under Lessons you\u2019ll also find the roots and dialects of the language.'),
  WelcomePage(eyebrow: 'Play', icon: LucideIcons.gamepad2, colors: AppPalettes.terracotta,
    title: 'Play to remember.',
    body: 'Games turn your words and proverbs into quick rounds. Build combos, earn XP, and retry the ones you missed.'),
  WelcomePage(eyebrow: 'Thimo · Proverbs', icon: LucideIcons.quote, colors: AppPalettes.ochre,
    title: 'Wisdom of the elders.',
    body: 'Proverbs with their meanings and a word-by-word breakdown. Swipe right to keep one you love.'),
  WelcomePage(eyebrow: 'Ciugo · Idioms', icon: LucideIcons.messageSquareQuote, colors: AppPalettes.dusk,
    title: 'Words that mean more.',
    body: '“Kũringa mũkũyũ”, to strike the fig tree, means to strike it lucky. Guess an idiom each day, then reveal what it means.'),
  WelcomePage(eyebrow: 'Progress', icon: LucideIcons.sprout, colors: AppPalettes.lake,
    title: 'Watch your roots grow.',
    body: 'Your lessons, games and saved words, kept on this phone. See your week and the topics worth revisiting.'),
  WelcomePage(eyebrow: 'Mũrutani · AI tutor', glyph: MugumoIcon(), colors: AppPalettes.earth,
    title: 'Ask your tutor anything.',
    body: 'Mũrutani explains words and your mistakes. It needs internet and your own AI key, added in Settings. Everything else works offline.'),
];

/// The first-launch tour: swipeable cards, skippable, ending in "Start learning".
class WelcomeScreen extends StatefulWidget {
  const WelcomeScreen({super.key, required this.onDone, this.pages = welcomePages});
  final VoidCallback onDone;
  final List<WelcomePage> pages;
  @override
  State<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends State<WelcomeScreen> {
  final _controller = PageController();
  int _page = 0;

  @override
  void dispose() { _controller.dispose(); super.dispose(); }

  bool get _last => _page == widget.pages.length - 1;

  void _next() {
    if (_last) { widget.onDone(); return; }
    final calm = MediaQuery.disableAnimationsOf(context);
    calm ? _controller.jumpToPage(_page + 1)
      : _controller.nextPage(duration: const Duration(milliseconds: 320), curve: Curves.easeOutCubic);
  }

  @override
  Widget build(BuildContext context) {
    final muted = AppColors.adapt(context, AppColors.muted);
    return Scaffold(
      body: SafeArea(child: Column(children: [
        Padding(padding: const EdgeInsets.fromLTRB(20, 8, 8, 0), child: Row(children: [
          Expanded(child: Text('Learn Gĩkũyũ', style: Theme.of(context).textTheme.titleMedium)),
          if (!_last) TextButton(key: const Key('welcome_skip'), onPressed: widget.onDone, child: const Text('Skip')),
          if (_last) const SizedBox(height: 48),
        ])),
        Expanded(child: PageView(
          key: const Key('welcome_pages'),
          controller: _controller,
          onPageChanged: (i) => setState(() => _page = i),
          children: [for (final page in widget.pages) _WelcomeCard(page: page)],
        )),
        Semantics(label: 'Card ${_page + 1} of ${widget.pages.length}', child: ExcludeSemantics(child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [for (var i = 0; i < widget.pages.length; i++) AnimatedContainer(
            duration: const Duration(milliseconds: 220),
            margin: const EdgeInsets.symmetric(horizontal: 3),
            width: i == _page ? 22 : 8, height: 8,
            decoration: BoxDecoration(borderRadius: BorderRadius.circular(4),
              color: i == _page ? AppColors.foreground(context, AppColors.terracotta) : muted.withValues(alpha: .35)),
          )],
        ))),
        Padding(padding: const EdgeInsets.fromLTRB(20, 18, 20, 20), child: Align(
          alignment: Alignment.centerRight,
          child: ArrowPillButton(key: const Key('welcome_next'), label: _last ? 'Start learning' : 'Next', onPressed: _next),
        )),
      ])),
    );
  }
}

class _WelcomeCard extends StatelessWidget {
  const _WelcomeCard({required this.page});
  final WelcomePage page;
  @override
  Widget build(BuildContext context) => LayoutBuilder(builder: (context, box) => SingleChildScrollView(
    padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
    // Centred when it fits; scrolls when large text makes it taller than the screen.
    child: ConstrainedBox(constraints: BoxConstraints(minHeight: (box.maxHeight - 24).clamp(0, double.infinity)), child: Center(child: TexturedCard(
      colors: page.colors,
      padding: const EdgeInsets.fromLTRB(22, 26, 22, 26),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        IconBubble(page.icon, glyph: page.glyph, onDark: true, size: 72),
        const SizedBox(height: 28),
        Text(page.eyebrow.toUpperCase(), style: TextStyle(color: Colors.white.withValues(alpha: .8),
          fontSize: 12, fontWeight: FontWeight.w600, letterSpacing: .6)),
        const SizedBox(height: 8),
        Text(page.title, style: Theme.of(context).textTheme.headlineMedium?.copyWith(color: Colors.white)),
        const SizedBox(height: 12),
        Text(page.body, style: TextStyle(color: Colors.white.withValues(alpha: .88), fontSize: 16, height: 1.45)),
      ]),
    ))),
  ));
}
