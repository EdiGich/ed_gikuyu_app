# Gĩkũyũ app (Flutter)

    flutter create . --org dev.edwin --platforms android,ios   # generates android/ ios/ folders
    flutter pub get
    dart run build_runner build --delete-conflicting-outputs   # generates app_database.g.dart (Drift)
    flutter run --dart-define=GEMINI_API_KEY=xxxx --dart-define=GEMMA_URL=https://host/gemma3-4b-q4_k_m.gguf

- Screens: Home, Lessons, Practice, Progress, AI Tutor (tab bar); Offline Packs opens from the Lessons offline banner.
- No sign-in: all data in local SQLite (Drift); JSON backup via Progress -> "Tap to back up".
- Tutor engine: Auto (Gemini online, Gemma offline) / Cloud / Offline - tap the pill on the AI Tutor header.
- TODO: wire native inference into LocalGemmaTutorEngine._generate(); add audio files under assets/audio/.

## Proverbs (Thimo)
- Data: `assets/proverbs/proverbs.json` (100 items: id, kikuyu, meaning).
- Screen: `lib/screens/proverbs_screen.dart`, opened from the Proverbs card on Home.
- Swipe right = favourite and next, swipe left = next. The heart on a card toggles a favourite, the copy icon copies the proverb and its meaning for a web search. The deck loops 1 to 100. Filter chips switch between All and Favourites.
- Favourites are stored in `proverb_favorites.json` in the app documents folder (no database change). They are not yet part of the JSON backup on the Progress screen.

## Learning Path (Lessons tab)
- Data: `assets/curriculum/grammar_path.json`, built from the grammar's table of contents by `python tools/build_grammar_path.py kikuyu_grammar.md assets/curriculum/grammar_path.json` (9 stages, 175 entries).
- `lib/screens/lessons_screen.dart`: zig-zag path, one node per chapter (ring = progress, green check = done, START marks the next one).
- `lib/screens/chapter_screen.dart`: all topics and subtopics of a chapter as expandable lists; tap an item to tick it as learned. Ticks are saved in `grammar_progress.json` (no database change).

## Lessons (slides per subtopic)
- `python tools/build_lessons.py kikuyu_grammar.md assets/curriculum/grammar_path.json assets/lessons/lessons.json` cuts the book into slide lessons (169 lessons, about 1,020 slides). Text, examples and tables are copied from the book, nothing is generated.
- Tap a topic on a chapter screen to open its slides: intro, explanation, example cards (word, morphemes, gloss, translation), tables, a tap-to-reveal review, and a finish slide with "Mark as learned" and "Next topic". The translate icon opens the gloss key (NC9, SC1, COP...).
- Topics that only group subtopics (e.g. 1.1 Consonants) have no text of their own, so they show no lesson.
- Appendix texts A to G are not included as lessons.
