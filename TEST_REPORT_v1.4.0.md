# v1.4.0+5 — development verification

## Scope
The user requested phases 5 and 6 after the four prior phases covered the original eight-pass roadmap. These are interpreted as an additional reliability and guided-learning iteration. This is source implementation, not a device-verified production release.

## Executed checks
- `python tools/verify_study_content.py`: PASS, 729 teaching cards and 794 question identities, evidence and options, all seven texts.
- `python tools/verify_learning_integration.py`: PASS, 184 path nodes, 156 leaves, source links and configured model consistency (not live availability).
- `python tools/verify_v120.py`: PASS, source SHA-256 and 1,309 slide spans, 31 filtered cards, game data pools and all 11 original screenshots.
- `python tools/verify_v130.py`: PASS, 129 lexical records, 578 examples, 192 eligible related distractor questions, seven narratives and 100 proverbs.
- `python tools/verify_v140.py <v1.3.0 ZIP>`: PASS, static backup, database, startup journal, key, favourites, review and game integration contracts; relative imports; exact identity of 226 original asset, source and screenshot files.
- `python tools/verify_grammar_bundle.py`: FAIL, the pre-existing display transformation mismatch at line 32. The exact source checksum check passes. Original data not changed.

These are Python content and static contract checks, not execution of Dart or validation of the UI. `test/v140_reliability_test.dart` adds tests for placeholder rejection, favourites persistence/corrupt file protection, full backup restore/unknown store rejection/recovery copy and guided due-card queue. Flutter and Dart SDK unavailable; tests not executed. No APK or new screenshots are supplied.

## Device acceptance checklist
1. Back up the existing project and device data; use a spare emulator/device or test profile for restore tests. Keep existing package ID and signing configuration. Run `flutter pub get`, `flutter analyze`, `flutter test`, and `flutter run`.
2. In Progress → Learning backup & restore, create a full JSON backup after making a lesson tick, reading position, favourite, saved vocabulary and review, bookmark, game reward, practice answer and tutor note/chat. Share to a private local file destination and inspect that all six tables and six stores appear; no API key or model files. Test the platform share sheet and clipboard with a small backup first.
3. On a test installation, modify the records, paste the original full JSON, confirm replacement, close and restart. Verify original records reappear and the last pre-restore copy is shareable. Test a malformed JSON, unknown store, incomplete table set and interrupted restore with sufficient free storage. Existing database-only backups are not supported by the full-restore UI. Do not erase your only copy.
4. Confirm airplane-mode launch and tutor lookup with no configured key; verify saving, clearing and changing a real key refreshes cloud selection. Verify live Gemini separately with a supported project/model. Inherited model ID remains unverified.
5. Rapidly favourite/unfavourite proverbs, restart, confirm newest selection persisted. Verify original green-bordered cards, swipes, text scaling and all original screenshot fixes; only rename the pending folder after device acceptance.
6. Save multiple words, open guided review from Home/Library, switch recall direction before beginning, reveal, rate remembered/missed, reopen and confirm scheduled dates. Verify a maximum of 10 cards per session and that reviewed cards are not immediately repeated. Test grammar games and existing practice sessions. Confirm ordinary review and bookmark navigation remain intact.

## Limitations and decisions
Full backup is unencrypted, includes personal notes and retained tutor chat, and is capped at 20 MB. Export waits for known queued store writes and uses a transactional DB read, but the database and JSON files are not one cross-store atomic snapshot. Restore replaces learning records; it is not a merge or an account sync. Restore starts before providers initialize; the DB portion is transactional, while the JSON files are replaced individually with a retained journal for retry. A restart is required. If the pre-restore data is unreadable or storage is exhausted, restore may be blocked to protect existing data; recovery or manual intervention may be required. File picking is not implemented; restore uses pasted JSON. The last pre-restore recovery copy is retained in app documents and shareable after successful startup. No new dependencies or database schema changes. No audio, pronunciation grading, native offline inference, new linguistic corpus, or device testing is claimed. Screenshots remain pending; Flutter compiler/analyzer and live Gemini tests remain outstanding. Some academic source display and linguistic accuracy still require editorial/device review.
