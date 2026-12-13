# v1.3.0+4 source development verification

## Scope and decisions
"Phases 3 and 4" interpreted as the remaining offline-intelligence/expanded-learning phase and final integration/quality-assurance phase (passes 6–8 of the agreed roadmap), building on the delivered v1.2.0 ZIP. Original source assets and screenshots preserved. No new dependencies or database schema changes; new local library uses its own JSON file.

## Executed checks
| Check | Result |
|---|---|
| `python tools/verify_study_content.py` | PASS: 729 cards, 794 questions; evidence and option contracts; all seven appendix texts represented |
| `python tools/verify_learning_integration.py` | PASS: 184 path nodes, 156 leaves, 794 question identities and source links; configured Gemini names agree, availability not tested |
| `python tools/verify_v120.py` | PASS: canonical SHA-256, all 1,309 source spans, 31 learner-hidden cards, all question/teaching targets still visible; game content pools; 11 original screenshots |
| `python tools/verify_v130.py` | PASS: independent mirror of data/index and lexical practice rules; 129 distinct lexical entries and 578 distinct worked examples; 9 forms have multiple recorded meanings; 195 lexical questions match source card, 192 eligible for related distractors, 1 ambiguous question excluded in new local practice; 7 narratives and 100 proverbs; static navigation contracts |
| `python tools/verify_grammar_bundle.py` | FAIL (pre-existing display-transformation mismatch at line 32). The separate exact source span and SHA-256 verification passes. No canonical assets were changed. |

The checks above are independent Python checks and do not execute Dart. The new Dart regression suite `test/v130_knowledge_test.dart` covers exact/loose search, alternatives, daily selection, preserved source links after question option changes, offline tutor lookup, concurrent library writes, reload, grading and bookmarks. It is supplied but has not been executed here.

## Device acceptance outstanding
Flutter/Dart SDK not installed in this environment. The input archive lacks generated platform directories. No APK, live Gemini API request, rendered screenshot, Flutter analyzer result or runtime pass is claimed.

On a Flutter machine, follow README setup, run `flutter analyze`, `flutter test`, and `flutter run`. Confirm:
1. Launch in airplane mode. Search `mbuku` and `mbũkũ`; both may be found using accent-tolerant search but their recorded meanings differ. Exact tutor lookup must distinguish them. Search `tata` to see alternatives.
2. Save vocabulary, reveal meaning, mark remembered or again tomorrow, restart and check the saved entries and review schedule. Review intervals: 1, 3, 7, 14, 30 days after correct recall; a miss resets to 1 day. Review schedule is separate from existing practice-question revision.
3. Bookmark a lesson card, restart, reopen it from the library, remove bookmark. Test small phone screen, large accessibility font and landscape. Verify no accidental loss of old progress.
4. Tap the daily proverb, confirm correct card; browse all seven cultural readings. Confirm previous games/proverb features and every screenshot issue in the v1.2.0 report.
5. Create new local practice and review an old session; check related options, correct answer and source link. Verify existing history, XP, lesson completion and saved reading positions survive the update.
6. Ask Mũrutani an exact vocabulary question offline and an unfamiliar question; ensure exact source citations and explicit retrieval limitation. Test live Gemini only with your own key and enabled model.
7. Once the original 11 screenshots are corrected and device-accepted, add genuine corrected screenshots and rename the pending folder to `Resolved Version Errors - v1.1.0`.

## Limits
No verified pronunciation recordings are supplied; no audio feature was invented. No new folktales, Kiswahili translations or conversational examples were fabricated. Library is a limited grammar-derived dictionary; alternate senses and language usage require native-speaker review. Offline tutor is lookup/retrieval, not local generative AI. Ordinary practice improvement is limited to eligible lexical questions; other items, embedded checks and historical sessions are not rewritten. Source layout may still require editorial and visual review. The existing DB export does not cover local JSON files, including the new personal library; use a full device backup if migrating. The inherited Gemini model ID is not verified. Flutter runtime acceptance, performance profiling and final production release remain pending.
