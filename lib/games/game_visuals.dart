import 'package:flutter/material.dart';
import 'game_content.dart';

class GameStyle {
  const GameStyle(this.color, this.icon, this.description);
  final Color color;
  final IconData icon;
  final String description;
}

const gameStyles = <GameMode, GameStyle>{
  GameMode.bubbles: GameStyle(Color(0xFF2E7D32), Icons.bubble_chart, 'Pick the right word from floating bubbles.'),
  GameMode.matching: GameStyle(Color(0xFF5C6BC0), Icons.compare_arrows, 'Connect Gĩkũyũ words to their meanings.'),
  GameMode.spelling: GameStyle(Color(0xFFC62828), Icons.spellcheck, 'Fill in the missing special character.'),
  GameMode.sentences: GameStyle(Color(0xFFEF6C00), Icons.extension, 'Reorder words to build a sentence.'),
  GameMode.grammar: GameStyle(Color(0xFF6A1B9A), Icons.emoji_events_outlined, 'Answer grammar concept questions.'),
  GameMode.nounClasses: GameStyle(Color(0xFF00695C), Icons.category_outlined, 'Sort words into noun groups.'),
  GameMode.prefixes: GameStyle(Color(0xFFAA4E32), Icons.text_fields, 'Find the right word beginning.'),
  GameMode.translation: GameStyle(Color(0xFF355D80), Icons.translate, 'Translate words and phrases.'),
  GameMode.stories: GameStyle(Color(0xFF77502C), Icons.auto_stories, 'Recall meanings from the reading collection.'),
  GameMode.memory: GameStyle(Color(0xFF7B397C), Icons.style, 'Turn over cards and remember matching meanings.'),
  GameMode.wordSearch: GameStyle(Color(0xFF326D48), Icons.grid_on, 'Find a hidden Gĩkũyũ word in a letter grid.'),
  GameMode.scramble: GameStyle(Color(0xFF80501B), Icons.shuffle, 'Unscramble a word using its meaning.'),
  GameMode.proverbs: GameStyle(Color(0xFF884938), Icons.format_quote, 'Connect a Gĩkũyũ saying to its meaning.'),
};