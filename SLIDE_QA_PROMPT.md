# Prompt: slide QA pass + Learning Path icon revamp

You are working on a Flutter app (Riverpod) that teaches Gĩkũyũ to one learner. The Lessons tab has a Learning Path; each topic of *A Basic Sketch Grammar of Gĩkũyũ* opens as a slide deck. Slides are generated from the book by `tools/build_lessons.py` into `assets/lessons/lessons.json` and drawn by `lib/screens/lesson_screen.dart` (data classes in `lib/lessons/lesson_data.dart`). Do Part A (slide fixes) and Part B (icons).

## Ground rules
- **Never change the book's wording.** Fix layout and parsing only. No generated or paraphrased Kikuyu or English.
- Fix problems at the source: improve `tools/build_lessons.py` and regenerate the JSON; add a new slide type only when plain text cannot show the content, and handle it in `lesson_data.dart` (parse) and `lesson_screen.dart` (render).
- Proportional app font for Kikuyu words (ĩ ũ must render well). Use monospace only where column alignment matters.
- Slide numbers below are the viewer's "n / total": slide 1 is the intro slide, the first book slide is 2.
- Verify with `python tools/lint_lessons.py assets/lessons/lessons.json` (script at the end). Target: each category below goes to 0, or you explain why it stays.

## Part A: slide problems and edits

### A1. Word lists show as one run-on line (WORDLIST + TEXT_LISTLIKE)
Cause: lines like `tua   ‘spit!’   mbũtũ ‘army’   mata ‘saliva’` are treated as an "example", so the column spaces collapse in a proportional font and the three pairs run together. Some word lists are also treated as paragraph text (e.g. 1.4 slide 4 shows `thũra (LL) ‘hate’ thũra (LH) ‘hate me’` on one line).
Edit: new slide type `wordlist`. In the builder, any block whose lines contain 2 or more `word ‘meaning’` pairs and no morpheme or gloss line becomes `{"t":"wordlist","items":[{"k":"tua","m":"spit!"}, ...]}` using the regex `([^\s‘’][^‘’]*?)\s*‘([^’]+)’`. Render as rows: Kikuyu bold 18sp on the left, meaning muted on the right, 2 columns on wide screens, header "List n" instead of "(n)". Keep any tag such as `(LL)` or `(NC3)` with its word.
WORDLIST: 14 slides in 9 lessons
   1.1.1:3,7,10,12; 1.1.2:3; 1.1.3:3; 1.1.4:3; 1.2.1:3; 1.2.3:3; 1.2.6:3,5; 1.3:3; 1.4:3,5

### A2. Rule and derivation lines are unreadable (DERIVATION, plus tables in 1.5.x)
Cause: lines such as `a + ĩ = e:   ma-ĩkũ = me:kũ   ‘where are they?’` are dumped as raw text or monospace.
Edit: new slide type `rules`. Split each line on 3 or more spaces into cells and render with a Flutter `Table`: rule in bold, example forms next, translation last in italic green. Do not render them as "examples" cards.
DERIVATION: 12 slides in 9 lessons
   1.5.2:7,10,12,15; 1.5.4.1:4; 1.5.4.2:3; 1.5.4.3:3; 1.5.5.1:3; 1.5.5.3:3; 1.5.5.4:3; 1.5.5.5:3; 1.5.5.6:3

### A3. Wide and long tables (TABLE_WIDE, TABLE_LONG, TABLE_NO_CAPTION)
Cause: tables are dumped as monospace text 70 to 119 characters wide. They need sideways scrolling and the Kikuyu letters look different from the rest of the app. Two tables have 44 rows and one 31.
Edit: parse each table by splitting lines on 3 or more spaces and render with `Table` or `DataTable` inside a horizontal scroll: proportional font 13.5sp, a bold header row, first column sticky if the table has 5 or more columns. Split tables longer than 20 rows into slides of at most 20 rows, repeating the header row. For tables with no caption use the preceding sentence that ends with a colon (the previous text slide's last sentence, then remove it from that slide), otherwise "Table: <lesson title>".
TABLE_WIDE: 29 slides in 22 lessons
   1.2.4:4; 1.5.2:8,13; 1.5.5.1:4,6; 1.5.5.2:4; 1.5.5.4:4; 2.1.1:3; 2.1.2:3; 2.2:4,6; 2.2.1.1:3; 2.2.1.2:3; 2.2.1.3:4,6; 2.2.1.4:3; 2.2.2:4; 2.2.3:6; 2.2.4.1:3,7; 3.2.2.2:3; 3.2.4:3,8; 3.2.6:4; 4.1:5,6; 7.2.4:3; 8.1:8; orthography:4
TABLE_LONG: 3 slides in 2 lessons
   4.1:5,6; 7.2.4:3
TABLE_NO_CAPTION: 8 slides in 6 lessons
   1.2.4:4; 1.5.2:8,13; 1.5.5.1:4,6; 1.5.5.2:4; 1.5.5.4:4; 2.2:4

### A4. Lists squashed into a paragraph (TEXT_LISTLIKE, INLINE_LIST)
Cause: the builder joins every line of a block into one paragraph, so `Class 5: rĩ-/i- + stem Class 6: ma- + stem` and `a) ... b) ...` run together.
Edit: keep the line breaks of a block whose lines are all shorter than 60 characters; split before each `Class N:` and before each `a)`, `b)`, `1)` marker; render those lines as a list with a small bullet or the label in bold.
TEXT_LISTLIKE: 24 slides in 20 lessons
   1.1.2:4; 1.2.3:4; 1.2.4:3; 1.4:4; 1.5.2:4,6,9; 1.5.3:4; 1.5.5.1:5,7; 1.5.5.3:4; 2.1.1.1:3; 2.1.1.2:2; 2.1.1.3:2; 2.1.1.4:2; 2.1.1.5:5; 2.1.1.7:2; 2.1.1.10:3; 2.1.3:2,3; 3.1:7; 3.2.1:6; 5.2.1:22; 6.3:15
INLINE_LIST: 6 slides in 5 lessons
   2.1.1.5:3,4; 2.2.3:2; 2.2.6:2; 7.1:6; 7.1.3:2

### A5. Multi-line examples that fall back to raw text (MULTILINE_EXAMPLE)
Cause: examples with an extra label line (for example `piũ: ideophone indicating completeness`) or several sentences do not match the 4-line pattern, so they show as monospace dumps.
Edit: in `parse_example`, find the gloss line (the line before the translation that contains capital-letter abbreviations such as `NC9`, `SC1`, `COP`), take the line above it as morphemes and the one above that as the sentence; treat any earlier lines as a small muted label shown above the sentence. If there are several sentences, make one card per sentence.
MULTILINE_EXAMPLE: 48 slides in 27 lessons
   1.1.1:5; 1.1.4:5; 1.5.1:3; 3.2.4:10; 3.2.5:4,6,8,10; 4.5:9; 4.6:6; 5.1:3; 5.1.1:7; 5.2.1:9,23; 6.5.1:7,8; 6.5.2:3,5; 7.1:3,11; 7.1.1:5; 7.1.2:3; 7.1.3:4,6; 7.1.4:5; 7.1.5:6,8,10,12,14,17,20; 7.1.6:3,5; 7.1.7:3,5; 7.2.1:4,6,11,13,15; 7.2.2:4; 7.2.3:5; 7.3.1.1:3; 7.3.1.3:15; 7.3.2:3; 7.3.4:3,11

### A6. Gloss rows that do not line up, or have no translation (MISALIGNED, NO_TRANSLATION)
Cause: morphemes and gloss are paired by splitting on spaces, so they break when counts differ (gloss labels such as `SC1.PST` or multi-word glosses). Some examples have no `‘…’` translation line (it is on a differently formatted line).
Edit: align by character column: in the source the gloss text sits under its morpheme, so assign each gloss token to the morpheme token whose start column is nearest. Fall back to a horizontally scrollable pair of lines only if that fails. If an example truly has no translation, show nothing for it rather than an empty gap. Treat any line after the gloss that starts with ‘ “ or " as the translation.
MISALIGNED: 20 slides in 14 lessons
   1.1.5:3; 1.2.5:3; 1.5.2:10; 1.5.3:3; 1.5.5.2:3; 2.2.6.2:3,4; 2.2.6.3:3; 4.2:11; 5.1.2:7,9,10; 5.2.1:25; 5.2.2:5; 7.2.2:4,5; 7.2.3:4,5; 7.3.1.3:11,13
NO_TRANSLATION: 28 slides in 18 lessons
   1.1.2:6; 1.1.5:3,5; 1.2.2:3; 1.2.5:3; 1.5.2:3,5,10,15; 1.5.3:3; 1.5.4.1:4; 1.5.4.2:5; 1.5.4.3:5; 1.5.5.2:3; 4.2:11; 4.6:6; 5.1.2:7,9,10; 5.2.1:21,25; 5.2.2:5; 7.2.2:4,5; 7.2.3:4,5; 7.3.1.3:11,13

### A7. IPA and symbols may not render (SPECIAL_GLYPH)
Characters used: ɾ ɣ β ɔ ɛ ɸ ʒ ɲ ɹ ∅ ✓ and the combining marks U+0325 and U+0300. The Plus Jakarta Sans theme font has none of the IPA letters, so phones without a fallback font show boxes.
Edit: set `fontFamilyFallback` on the app text theme and the mono style to a font that has them (for example bundle Noto Sans and Noto Sans Symbols 2, or Charis SIL), then check on a real device that `ɾ̥` (ɾ + U+0325) and `∅` display correctly.
SPECIAL_GLYPH: 14 slides in 10 lessons
   1.1.1:6,8; 1.1.3:4; 1.1.4:4,5; 3.2.4:3,8; 3.2.5:4; 3.4.7:2; 6.5.1:7; 7.2.4:3; 7.3.1.3:15; 8.1:3,8

### A8. Slides that are too long (LONG_TEXT)
79 text slides are 500 to 640 characters, which is more than a phone screen shows without scrolling.
Edit: lower `TEXT_BUDGET` in `build_lessons.py` to about 380 characters and split on sentence ends; never split in the middle of a quoted translation. Worst lessons first:
LONG_TEXT: 79 slides in 60 lessons
   1.4:2; 1.5.1:2; 1.5.4.3:4; 1.5.5:3; 1.5.5.3:2; 2.1.1:4; 2.1.1.5:4,8; 2.1.1.8:3; 2.1.3:2,4; 2.2:5; 2.2.2:2; 2.2.3:2,3; 2.2.4:2; 2.2.4.1:4; … (+46 more lessons, run the lint)

### A9. Orphan lead-ins (ORPHAN_LINE)
Single sentences such as "The class 17 example is as follows:" sit alone on a slide, away from the example they introduce.
Edit: merge any text block under 45 characters (or ending with a colon) into the next slide.
ORPHAN_LINE: 4 slides in 4 lessons
   1.1.5:2; 2.1.1.10:5; 2.1.3:3; 2.2.1.3:7

### A10. Lessons that are too long (LONG_LESSON)
Edit: split into parts of at most 10 slides with a divider slide ("Part 2 of 3"), and add a slide-index button in the viewer app bar (bottom sheet listing slide numbers with a first line of each) so the learner can jump. Counts are slide totals:
LONG_LESSON: 10 slides in 10 lessons
   1.5.2:15; 2.2:18; 2.2.4.1:15; 5.2.1:27; 6.3:22; 7.1:15; 7.1.5:22; 7.2.1:15; 7.3.1.3:15; 8.2:18

### A11. Small fixes
- UNCLOSED_QUOTE: translations that open with ‘ but close with a straight ' (3.4.9 slide 4, 6.2.1 slide 5). Normalise ' pairs to ‘ ’ when building.
UNCLOSED_QUOTE: 2 slides in 2 lessons
   3.4.9:4; 6.2.1:5
- EMPTY_LESSON: topics that only group subtopics have no slides, so the chapter screen shows no lesson for them. Generate an "In this section" slide from the child titles only (no invented text) so every topic opens.
EMPTY_LESSON: 7 slides in 7 lessons
   1.1:1; 1.2:1; 2.1:1; 2.1.4:1; 2.2.1:1; 6.1:1; 7.3.1:1
- Review slides ("Phrases to remember"): exclude items whose Kikuyu text is longer than 70 characters or contains runs of 3 spaces.

## Part B: Learning Path node icons

Problem: the icon (22px) is small inside a 66px node and the chapter number sits under it, so the circle looks empty and crowded. Edit `lib/screens/lessons_screen.dart` and `chapterIcon()` in `lib/grammar_path/grammar_path_data.dart`.
1. Sizes: `_node = 76`, `_ring = 92`, `_itemH = 180`, ring stroke 6. The icon is 40px (about half the node), centred.
2. Move the chapter number into a 26px badge on the top-right corner of the node. Completed nodes show a white check on a green badge in that place instead.
3. States: completed = green gradient fill, white icon; current = terracotta gradient fill, white icon, glow; upcoming = white-to-surface gradient, dark icon at 78% opacity.
4. Use rounded icons (same JSON keys):
```dart
IconData chapterIcon(String name) => switch (name) {
      'record_voice_over' => Icons.record_voice_over_rounded, // 1 Sounds
      'category' => Icons.widgets_rounded,                    // 2 Nouns
      'directions_run' => Icons.directions_run_rounded,       // 3 Verbs
      'place' => Icons.pin_drop_rounded,                      // 4 Being, where
      'swap_horiz' => Icons.compare_arrows_rounded,           // 5 Who does what
      'help_outline' => Icons.question_answer_rounded,        // 6 Questions
      'account_tree' => Icons.account_tree_rounded,           // 7 Joining ideas
      'palette' => Icons.palette_rounded,                     // 8 Colours
      'menu_book' => Icons.auto_stories_rounded,              // 9 Texts
      _ => Icons.circle_outlined,
    };
```
5. Node face (replace the `Container` inside the ring painter in `_nodeWidgets`):
```dart
Widget _nodeFace(PathChapter ch, {required bool complete, required bool isCurrent}) {
  final fg = complete || isCurrent ? Colors.white : AppColors.ink.withValues(alpha: .78);
  final colors = complete
      ? const [Color(0xFF3A7357), AppColors.green]
      : isCurrent
          ? const [Color(0xFFD9704F), AppColors.terracotta]
          : const [Colors.white, AppColors.surface];
  return Stack(clipBehavior: Clip.none, children: [
    Container(
      width: _node, height: _node,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: colors),
        border: Border.all(color: complete || isCurrent ? Colors.transparent : AppColors.line, width: 1.5),
        boxShadow: isCurrent
            ? [BoxShadow(color: AppColors.terracotta.withValues(alpha: .38), blurRadius: 18, spreadRadius: 1)]
            : null,
      ),
      child: Center(child: Icon(chapterIcon(ch.icon), size: 40, color: fg)),
    ),
    Positioned(
      top: -3, right: -3,
      child: Container(
        width: 26, height: 26, alignment: Alignment.center,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: complete ? AppColors.green : Colors.white,
          border: Border.all(color: complete ? Colors.white : AppColors.line, width: 2),
        ),
        child: complete
            ? const Icon(Icons.check_rounded, size: 15, color: Colors.white)
            : Text('${ch.number}',
                style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w800, height: 1.1,
                    color: isCurrent ? AppColors.terracotta : AppColors.ink)),
      ),
    ),
  ]);
}
```
Use `_nodeFace(ch, complete: complete, isCurrent: isCurrent)` as the child of the `Center` in the ring. Move the START pill to `c.dy - _ring/2 - 22`. Check on a 360px-wide phone that the labels do not touch the next node.

## Acceptance
- `python tools/build_lessons.py kikuyu_grammar.md assets/curriculum/grammar_path.json assets/lessons/lessons.json` regenerates the JSON; the lint categories above are 0 or explained.
- Open these on a phone and screenshot: 1.1.1 (word lists), 1.5.2 (rules), 3.2.2.2 and 4.1 (tables), 2.1.1.3 (class list), 7.1.5 and 7.2.1 (multi-line examples), 1.1.3 (IPA), 5.2.1 (long lesson).
- Learning Path: all 9 nodes show a large icon, number badge in the corner, and correct done/current/upcoming styling.
- Existing features still work: lesson Next/Back, gloss key, Mark as learned, chapter progress.

## tools/lint_lessons.py
```python
#!/usr/bin/env python3
"""Report readability problems in assets/lessons/lessons.json.
usage: python tools/lint_lessons.py assets/lessons/lessons.json [CATEGORY ...]
Slide numbers are the ones shown in the viewer ("n / total"): 1 = intro slide, first book slide = 2.
Goal of the QA pass: every category below reaches 0 (or is explained)."""
import json, re, sys, collections

SPECIAL = re.compile(r'[ɾɣβɔɛɸʒɲɹ✓∅]|\u0325|\u0300')
cats = collections.defaultdict(lambda: collections.defaultdict(list))

def add(c, lid, pg): cats[c][lid].append(pg)

def lint(path):
    L = json.load(open(path, encoding='utf8'))['lessons']
    for lid, v in L.items():
        if not v['slides']: add('EMPTY_LESSON', lid, 1)
        if len(v['slides']) > 14: add('LONG_LESSON', lid, len(v['slides']))
        for i, s in enumerate(v['slides']):
            pg = i + 2
            if s['t'] == 'text':
                b = s['body']
                if b[:1].islower() or re.search(r'\S {4,}\S', b): add('TEXT_LISTLIKE', lid, pg)
                if re.search(r'Class \d+:.*Class \d+:', b): add('TEXT_LISTLIKE', lid, pg)
                if len(b) >= 500: add('LONG_TEXT', lid, pg)
                if re.search(r'\s[a-d]\)\s|\b1\)\s', b): add('INLINE_LIST', lid, pg)
                if SPECIAL.search(b): add('SPECIAL_GLYPH', lid, pg)
                if len(b) < 45: add('ORPHAN_LINE', lid, pg)
            elif s['t'] == 'examples':
                for e in s['items']:
                    raw = e.get('raw')
                    if raw:
                        t = ' '.join([e['k']] + raw)
                        if len(re.findall(r'‘[^’]*’', t)) >= 2 and not re.search(r' = | \+ ', t): add('WORDLIST', lid, pg)
                        elif re.search(r' = | \+ |→', t): add('DERIVATION', lid, pg)
                        else: add('MULTILINE_EXAMPLE', lid, pg)
                        if SPECIAL.search(t): add('SPECIAL_GLYPH', lid, pg)
                    else:
                        if 'm' in e and len(e['m'].split()) != len(e['g'].split()): add('MISALIGNED', lid, pg)
                        if not e['tr']: add('NO_TRANSLATION', lid, pg)
                    if e['tr'] and e['tr'].count("'") % 2: add('UNCLOSED_QUOTE', lid, pg)
            elif s['t'] == 'table':
                if max(len(l) for l in s['lines']) > 70: add('TABLE_WIDE', lid, pg)
                if not s['caption']: add('TABLE_NO_CAPTION', lid, pg)
                if len(s['lines']) > 30: add('TABLE_LONG', lid, pg)
                if SPECIAL.search(''.join(s['lines'])): add('SPECIAL_GLYPH', lid, pg)

if __name__ == '__main__':
    lint(sys.argv[1]); want = set(sys.argv[2:])
    for c in sorted(cats):
        if want and c not in want: continue
        m = cats[c]
        print(f'\n{c}: {sum(len(set(x)) for x in m.values())} slides in {len(m)} lessons')
        print('  ' + '; '.join(f'{k}:{",".join(str(p) for p in sorted(set(v)))}' for k, v in m.items()))
```
