# Changelog

## Unreleased — Learner curriculum replaces textbook lessons

- New learning path ordered by everyday usefulness: 14 units and 58 lessons, from Greetings, Sounds, People, Numbers & time, Body & animals and Food & home through Questions, Actions, Past & future and Describing to real Stories. Built by `tools/build_learner_path.py` into `assets/curriculum/learner_path.json`.
- Each lesson has a goal, a plain-English tip, one card per word or sentence and a five-question quick check from its own items; finishing it marks the lesson learned. Related practice, games and Mũrutani are offered at the end.
- 464 items: 275 copied from the grammar, 88 from the grammar with spelling or English cleaned up (e.g. long vowels written double: ndaa, thaa), 77 drafted (greetings, some family words, counting forms two and six, tomorrow, evening, the Wambũi stories), 24 from African Storybook. Every item records its status and grammar source; drafted items and all tips await native-speaker confirmation.
- Grammar chapters, the slide reader and the Grammar reference screen are removed from the learner side. The grammar stays bundled for practice questions and tutor citations; links that pointed at grammar slides (daily word, bookmarks, practice review, readings, tutor) now open the lesson that teaches that material.
- Stories unit rebuilt: three Gĩkũyũ books from African Storybook (CC BY 4.0, text only, each lesson showing title, author, translators, licence, link and changes; also listed under About & sources), then four drafted stories about Wambũi and her older sister Wairimũ that reuse earlier units (market, lost goat, school day, visiting grandma). The grammar's own readings stay in Explore → Readings.
- Footnote numbers that had stuck to words in three grammar examples ("morning10", "gĩtheri8") are removed.
- Home: progress reads "N of 58 lessons learned", the card names the unit and lesson ("Unit 3 · Lesson 2: Family"), new learners see "Start here", and finishing the path shows a completion message. The word of the day now comes from words the path teaches (no sound drills or commands). New "Read today" section with today's story (next unread story) and a proverb of the day.
- Lessons tab: new "Explore more" links to the Dictionary & saved words, Proverbs, Recorded readings and Gospel songs. The last three screens, and the library in practice, had no way in before.
- Practice topics are now curriculum lessons. Old lesson progress and reading positions keyed by grammar sections no longer count towards the new path.

## 1.6.2+10 — Optional OpenAI tutor

- Based on the delivered 1.6.1 Gospel Songs ZIP. Add explicit OpenAI tutor mode, separate secure key storage, connection test, and provider-labelled history.
- Preserve Gemini, Auto (Gemini/offline), offline reference, and all existing content. Gemini-only lesson generation and AI practice unchanged. No additional dependencies.
- Direct personal-device API access has key exposure risks; use a backend for distribution. Flutter and live API tests pending.

## 1.6.1+9 — Gospel songs catalogue (original 1.6.0 baseline)

- Add a local catalogue of 20 artist/title pairs with external Spotify search links and copy-link fallback.
- Add Home navigation and Spotify attribution in About & sources.
- Add url_launcher dependency; resolve the dependency lock using flutter pub get.
- This is not the missing combined 1.7.0 build. Existing learning assets and features are unchanged. Flutter/device testing pending.

## 1.6.0+8 — Thimo research review and project credits

- Add About & sources in Settings and Progress, with GitHub repository EdiGich/ed_gikuyu_app, grammar credit and proverb research references. Links are selectable and copyable; no new dependency.
- Prepare exactly 50 new candidate sayings in a private, non-bundled review pack with source spelling, meaning drafts, suggested use and illustrative scenarios. Existing 100 are unchanged; no new proverb is cleared for publication yet.
- Add optional approved usage/context, source credit and sharing to proverb cards, plus gated promotion script. Keep unavailable audio hidden.
- Static checks passed; Flutter runtime, permission and linguistic review outstanding.

## 1.5.1+7 — Hide unavailable pronunciation

- Home shows pronunciation only after a non-empty reviewed recording manifest passes validation. Empty, loading and invalid packs have no visible entry. The current pack is empty.
- Added regression coverage; Flutter execution remains pending. Conversational proverb usage explanations remain outstanding pending linguistic review.


## 1.5.0+6 — Phases 7 and 8: adaptive learning and acceptance preparation

- Daily five-question challenge with persisted same-day session and recent mistake prioritisation; dedicated canonical mistake practice.
- Noun class and prefix games; bilingual reader with 217 source-linked excerpts across seven readings.
- Persistent system/light/dark appearance, adaptive palette, wrapping and reduced-motion improvements.
- Offline pronunciation player and validated empty recording manifest; real speaker recordings and native generative inference are still outstanding.
- Batch practice-history queries and reuse the knowledge index. Correct inherited legacy widget delimiter defects and update the outdated display verifier to reflect current sanitisation.
- Align minimum SDK with existing dependency lock; add regression tests and acceptance script. All original content and issue images retained. Flutter runtime, linguistic review and device acceptance still pending.

## 1.4.0+5 — Phases 5 and 6: reliability and guided learning

- Full learning backup: six database tables and six allowlisted local stores. JSON export via file sharing or clipboard. Validated, restart-based replacement restore, pre-restore recovery copy and retained journal for interrupted restores. No secure keys or model files are included.
- Correct legacy placeholder API-key handling, refresh the tutor after key changes and retain offline mode when secure storage cannot be read.
- Serialize and atomically persist proverb favourites; protect unreadable originals and report save failures.
- Guided offline vocabulary review: deterministic due queue, up to 10 cards, reverse recall option, individual grading and session summary.
- Use source-linked question selection and ambiguity checks in grammar games, avoid duplicate prompts, and improve narrow navigation labels.
- Added reliability regression tests and independent static verification. No new dependencies, database schema changes, or modifications to original linguistic assets. Flutter/device acceptance remains pending.

## 1.3.0+4 — offline intelligence and integration development build

- Offline language library: searchable Gĩkũyũ/English lexical entries and worked examples, exact and diacritic-tolerant discovery, noun-class and numeral information; preserves alternative recorded meanings.
- Save vocabulary for personal review, reveal meanings, grade recall, and schedule 1/3/7/14/30-day reviews. Missed cards return tomorrow. Local serialized JSON storage, no schema change.
- Bookmark individual visible learning cards, reopen via canonical slide IDs, and remove bookmarks.
- Word or phrase and proverb of the day on Home; open the matching proverb directly. Dedicated reading entry points to seven original appendix texts.
- Mũrutani offline returns exact source-linked vocabulary results for simple lookup requests; falls back to existing grammar retrieval for other queries. No simulated AI inference.
- Constrain ordinary lexical practice distractors to related same-category records where possible; exclude known ambiguous matched questions from new local sessions. Preserve canonical question identity and historical session data.
- Added Dart regression tests and independent Python verification. No new packages, source asset changes or Drift schema migration.
- Device runtime and screenshot acceptance remain pending; no verified pronunciation audio or live Gemini test. See `TEST_REPORT_v1.3.0.md`.

## 1.2.0+3 — combined refinement and gamification development build

### v1.1.0 scope: refinement
- Separate learner-facing cleanup from canonical source material; hide source page and line labels, skip heading/cover/empty artifacts, and preserve source IDs, evidence, and old reading-position mappings.
- Wrap source prose and examples to the viewport, use existing structured cards (including reference-mode links), collapse advanced word structure, and use consistent knowledge-check options.
- Simplify topic rows and keep conventional expandable Topics navigation.
- Reduce repeated practice feedback; preserve source links, stored question identity and revision history. Hide tutor citation details in expandable supporting excerpts.
- Green double-bordered proverb cards, bounded horizontal gestures, previous/next/favourite, share/copy, daily selection. Existing favourites are retained.
- Name the 11 original issue screenshots; keep their folder explicitly pending device verification.

### v1.2.0 scope: gamification
- Chapter Journey view with lesson bubbles and current/completed states; Topics view remains available; stage-scoped game challenges.
- Offline Bubble Pop, word matching, diacritic completion, sentence builder, and grammar challenge. All rounds use existing source-linked content; some stage/game combinations have insufficient data and show a notice.
- Local game reward history (atomic JSON writes), XP, achievements, streak and daily practice/game target. Total XP includes existing practice correct answers and marked-learned topics; no sign-in, hearts, or required network. Game rounds are not resumed mid-session.
- Optional device system click and haptic feedback; animation honours Flutter rendering. No new packages or database schema changes.
- Reconstructed exact original Markdown from bundled sourceText (SHA-256 verified) for developer reproducibility. Original lesson and question assets are byte-for-byte unchanged.

### Verification status
Static data checks passed. Flutter SDK and device are not available here, so compilation, widget tests, gesture layouts, persistence on devices, and live Gemini remain pending. This is a source development build, not a tested APK or production release.
