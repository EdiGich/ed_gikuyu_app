import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../widgets/ui_kit.dart';
import 'game_content.dart';

class GameStyle {
  const GameStyle(this.color, this.icon, this.description);
  final Color color;
  final IconData icon;
  final String description;
}

const gameStyles = <GameMode, GameStyle>{
  GameMode.bubbles: GameStyle(Color(0xFF2E7D32), LucideIcons.circleDot, 'Pick the right word from floating bubbles.'),
  GameMode.matching: GameStyle(Color(0xFF5C6BC0), LucideIcons.arrowLeftRight, 'Connect Gĩkũyũ words to their meanings.'),
  GameMode.spelling: GameStyle(Color(0xFFC62828), LucideIcons.spellCheck, 'Fill in the missing special character.'),
  GameMode.sentences: GameStyle(Color(0xFFEF6C00), LucideIcons.puzzle, 'Reorder words to build a sentence.'),
  GameMode.grammar: GameStyle(Color(0xFF6A1B9A), LucideIcons.graduationCap, 'Answer grammar concept questions.'),
  GameMode.nounClasses: GameStyle(Color(0xFF00695C), LucideIcons.shapes, 'Sort words into noun groups.'),
  GameMode.prefixes: GameStyle(Color(0xFFAA4E32), LucideIcons.type, 'Find the right word beginning.'),
  GameMode.translation: GameStyle(Color(0xFF355D80), LucideIcons.languages, 'Translate words and phrases.'),
  GameMode.stories: GameStyle(Color(0xFF77502C), LucideIcons.bookOpenText, 'Recall meanings from the reading collection.'),
  GameMode.memory: GameStyle(Color(0xFF7B397C), LucideIcons.layers, 'Turn over cards and remember matching meanings.'),
  GameMode.wordSearch: GameStyle(Color(0xFF326D48), LucideIcons.grid3x3, 'Find a hidden Gĩkũyũ word in a letter grid.'),
  GameMode.scramble: GameStyle(Color(0xFF80501B), LucideIcons.shuffle, 'Unscramble a word using its meaning.'),
  GameMode.proverbs: GameStyle(Color(0xFF884938), LucideIcons.quote, 'Connect a Gĩkũyũ saying to its meaning.'),
  GameMode.idioms: GameStyle(Color(0xFF4A3F7A), LucideIcons.messageSquareQuote, 'Guess what a Gĩkũyũ idiom really means.'),
  GameMode.roots: GameStyle(Color(0xFF6B4A2E), LucideIcons.sprout, 'Quiz yourself on the history and dialects of Gĩkũyũ.'),
};

/// Coloured header for a game: used on game lists (tappable) and as the
/// round banner inside a session (not tappable).
class GameBanner extends StatelessWidget {
  const GameBanner({super.key, required this.mode, required this.title, this.onTap});
  final GameMode mode;
  final String title;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final style = gameStyles[mode]!;
    return TexturedCard(
      colors: AppPalettes.fromAccent(style.color), radius: 22,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      onTap: onTap, semanticLabel: title,
      child: ExcludeSemantics(child: Row(children: [
        IconBubble(style.icon, onDark: true, size: 46),
        const SizedBox(width: 14),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(title, style: Theme.of(context).textTheme.titleMedium?.copyWith(color: Colors.white, fontWeight: FontWeight.bold)),
          const SizedBox(height: 2),
          Text(style.description, style: TextStyle(color: Colors.white.withValues(alpha: .88))),
        ])),
        if (onTap != null) ...[const SizedBox(width: 8), const ArrowCircle(onDark: true, size: 30)],
      ])),
    );
  }
}

/// A tappable letter or card tile. [selected] highlights a chosen tile,
/// [correct] marks a solved one; a null [onTap] disables it.
class GameTile extends StatelessWidget {
  const GameTile({super.key, required this.label, required this.accent, this.selected = false, this.correct = false, this.large = false, this.icon, this.onTap});
  final String label;
  final Color accent;
  final bool selected, correct, large;
  final IconData? icon;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final background = correct
        ? accent.withValues(alpha: 0.22)
        : selected ? accent.withValues(alpha: 0.12) : scheme.surfaceContainerHighest;
    return Material(
      color: background,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: selected || correct ? accent : scheme.outlineVariant, width: selected || correct ? 2 : 1),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: large ? 96 : 48),
          child: Padding(
            padding: EdgeInsets.all(large ? 12 : 6),
            child: Center(child: Column(mainAxisSize: MainAxisSize.min, children: [
              if (icon != null) ...[Icon(icon, color: accent), const SizedBox(height: 4)],
              Text(label, textAlign: TextAlign.center,
                style: (large ? Theme.of(context).textTheme.bodyLarge : Theme.of(context).textTheme.titleMedium)
                    ?.copyWith(fontWeight: correct || selected ? FontWeight.bold : null)),
            ])),
          ),
        ),
      ),
    );
  }
}
