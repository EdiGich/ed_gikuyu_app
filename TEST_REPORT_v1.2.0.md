# v1.2.0 verification report

## Executed in this environment
- `python tools/verify_study_content.py` — PASS: 729 cards, 794 questions, evidence and options, all seven appendices.
- `python tools/verify_learning_integration.py` — PASS: 184 path nodes/156 leaves, 794 source identities, links and matching configured model names. The pre-existing stale model-name and UI-label assertions were updated; no live API call was made.
- `python tools/verify_v120.py` — PASS: exact source reconstruction across 1,309 slides and 11,634 lines (SHA-256), mirrored visibility filtering omits 31 empty/cover cards across bundle, all 794 question and 606 teaching-slide targets remain visible, 75 unambiguous vocabulary forms, 26 spelling candidates, 271 sentence candidates, 31 grammar questions, 11 original screenshot files.
- `python tools/verify_grammar_bundle.py` — FAIL at legacy display equality: canonical `body` already differs from the simple fence/page-marker-only transformation in 506 slides. The exact `sourceText`/line coverage and hash pass the independent v1.2.0 check. Canonical asset files were not changed.

## Not executed
`flutter analyze`, `flutter test` (including new `test/v120_learning_test.dart`), `flutter run`, Android/iOS build, live Gemini API, and device screenshots. Flutter and Dart SDK are absent. The original ZIP also lacks generated Android/iOS platform directories. No APK is supplied.

## Build and device acceptance
From project root, using an installed compatible Flutter SDK:

```sh
flutter create . --org dev.edwin --platforms android,ios
flutter pub get
flutter analyze
flutter test
flutter run
```

Use your existing platform configuration/application ID instead of generating new folders if already present in your working project. The generated Drift file is included; regenerate only if required with `dart run build_runner build --delete-conflicting-outputs`. Preserve your installed app's application ID/signing and backup user data before updating. Do not hardcode an API key; use the settings screen. Native Gemma inference is not implemented in the baseline.

On an actual device:
1. Open each of the original screenshot topics and compare corrected layout; check portrait, small display, larger font size, and landscape. Verify tables, glosses, links and last-page navigation, resume after restart, no blank slides or page/line labels.
2. Exercise all/filtered Proverbs, left/right swipes, cancel, repeated fast taps, previous, daily, share/copy, remove last favourite, and restart.
3. Complete an offline practice session and confirm feedback, source link, review and saved history; review AI disclosure.
4. Open each chapter Journey/Topics, enter a stage challenge and every game type; test right/wrong choices, sentence order, spelling diacritics, empty pools and finishing.
5. Toggle airplane mode, complete game, reopen app and confirm XP/streak/goal; verify storage errors and duplicate-save prevention. Game rewards are outside database export and unfinished games are not persisted.
6. Confirm existing learner records are intact. Test tutor with and without configured network access; model availability is not established.
7. Once all eleven issues are accepted, add corrected screenshots and rename `Version Errors - v1.1.0 - Pending Device Verification` to `Resolved Version Errors - v1.1.0`.

## Known limits
The new renderer is a display layer, not a complete authored curriculum. Wide/complex academic tables are wrapped and may need manual semantic reconstruction; prose cross-references that convey context are retained. Existing ordinary practice distractors remain unchanged; the new games use constrained source pools. No new audio recordings; game sound uses the device system click. No final runtime verification or screenshots were fabricated.
