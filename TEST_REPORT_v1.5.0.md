# v1.5.0+6 — verification and acceptance

## Executed in the source-editing environment

All seven Python verification scripts passed: `verify_grammar_bundle`, `verify_study_content`, `verify_learning_integration`, `verify_v120`, `verify_v130`, `verify_v140` and `verify_v150`. These are independent data checks and static wiring assertions, not Dart execution. The legacy display verifier had outdated display-sanitisation expectations; its expected transformation was aligned to the existing bundle without editing linguistic assets. Exact source round-trip and evidence checks remain in place. 226 previous original asset, grammar and screenshot files were compared byte-for-byte with v1.4.0. The new audio manifest contains zero recordings. The data supports 217 bilingual example excerpts across A–G, 729 teaching cards, 794 original questions, 129 lexical records, 578 distinct worked examples, and 100 proverbs. The previously inherited legacy slide widgets had unmatched delimiters; those were repaired and a lexical delimiter scan of non-generated Dart files passed. This is not a Dart compiler check.

## Outstanding runtime verification

Flutter/Dart SDK unavailable; SDK retrieval was unsuccessful. Original archive does not contain native platform scaffolds. No APK, simulator or device screenshots produced, no Dart tests executed, no live Gemini request. `test/v150_adaptive_test.dart` adds regression coverage for adaptive practice, local dates, grammar games, audio manifest validation, prompt cleanup and dark/large text. These tests are unexecuted. Run `bash tools/release_check.sh` on a compatible Flutter machine; use the existing native project configuration for real builds. No runtime performance measurement, full accessibility/contrast audit, or linguistic certification has been performed.

## Device acceptance checklist

- Install using the existing package ID and signing configuration; preserve a safe backup of the previous installation.
- Verify all eleven original screenshots against current screens (small and large screens, light/dark, 200% text). Only then rename the folder to resolved and add corrected screenshots.
- Daily challenge: start, close, resume, finish, reopen the same day without duplicate rewards, change local date; verify offline.
- Mistakes: answer a canonical item incorrectly, review it, answer correctly, verify it is removed; check old and restored sessions and topic filters.
- Test all seven games, XP, no-content stage handling, reduced motion and long labels. Compare the new noun/prefix questions against the source.
- Cultural reader: compare passages with source, reveal English, links, scroll and offline access; review all seven readings with a fluent speaker.
- Change system/light/dark themes; restart and check persistence. Check contrast and screen reader labels on every screen, large text and keyboard navigation.
- Backup/restore on a spare device (not the only copy), validate original records, challenge sources, favourites, revision, bookmarks, and recovery after an interrupted restore. Older apps may not understand the new practice source names.
- Test empty audio state; when authentic recordings become available, verify bundled playback, attribution, stop and navigation. No speech assessment or listening games yet.
- Test online tutor with a valid key, no connection, invalid key and offline fallback. Native Gemma inference still requires a model/runtime/platform integration; offline retrieval remains usable.
- Measure startup, history load, frame timing and memory on representative low-end hardware. Batch query and index reuse are code-level improvements only.

The release remains a development build. Full linguistic review and production acceptance are outstanding.
