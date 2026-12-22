# Gĩkũyũ app — v1.6.0+8 review build

Offline-first Flutter learning app with a local grammar knowledge base, structured lessons, practice and games, Thimo proverbs, cultural readings, and Mũrutani tutor. No account required.

## Run on your development machine
This archive contains the Dart/Flutter source, data assets, generated Drift code and tests. The original archive does not contain Android/iOS platform directories. Prefer merging the source into your existing Flutter project with its existing package ID/signing configuration. If starting from this source-only archive, generate platform scaffolding first:

```sh
flutter create . --org dev.edwin --platforms android,ios
flutter pub get
flutter analyze
flutter test
flutter run
```

Back up the current project and device data before updating. Regenerate Drift only if needed using `dart run build_runner build --delete-conflicting-outputs`. Do not change the package ID or signing key when updating an existing installation. Use Flutter 3.38.4 or newer with Dart 3.10.3 or newer and add your own Gemini API key in Settings for cloud tutor functionality. The default configured Gemini model is inherited and a live request has not been tested in this environment.

## Features
- **Home:** continue lessons, resume practice, due revision, daily word/proverb, language library, games, daily challenges, mistake practice, pronunciation pack (hidden until recordings are available) and cultural readings.
- **Lessons:** nine stages, 184 path nodes, 1,309 canonical slides. Journey bubbles or conventional topics; clean learner-facing content; bookmark cards.
- **Language library:** 129 distinct lexical records and 578 distinct worked examples, Gĩkũyũ/English search, saved vocabulary, spaced recall review and bookmarks. Guided vocabulary review is available from Home or the library Review tab, with up to 10 due cards, English-first or Gĩkũyũ-first recall and individual saved scheduling. The search is accent-tolerant for discovery; exact lookup preserves ĩ/ũ. Recorded meanings are not a comprehensive dictionary or native-speaker certification.
- **Practice:** 794 source-backed question records, offline revision, optional cloud-generated practice. New local vocabulary questions can use related distractors; one known ambiguous matched question is excluded from new sessions. Existing session identities and review schedules remain intact. Daily challenge saves one five-question session per local calendar day; recent outstanding canonical mistakes are prioritised. Mistake practice revisits the most recent wrong answers and omits questions subsequently answered correctly.
- **Games:** Bubble Pop, word matching, spelling, sentence builder, grammar challenge, noun classes and prefixes; XP, achievements and streaks stored on-device.
- **Thimo:** 100 existing proverbs, green-bordered cards, previous/next, favourites, copy/share and daily selection. A private developer review pack contains 50 proposed new traditional sayings with independently drafted meanings and usage notes; not bundled or displayed until linguistic and reuse review is complete. Settings → About & sources credits the project and materials.
- **Readings:** seven recorded narrative/procedural texts from the grammar's appendices A–G, with 217 bilingual example excerpts and optional English reveal. Excerpts are not reconstructed full narratives.
- **Mũrutani:** optional Gemini online; offline exact vocabulary lookup plus grammar retrieval. Offline native Gemma inference is not implemented. No unverified synthetic pronunciation or audio is supplied. A local reviewed-recording player is wired to an empty manifest; see AUDIO_PACK_GUIDE.md.
- **Appearance:** device, light or dark theme saved locally; improved wrap, tap controls and reduced-motion support. Full contrast and accessibility acceptance remains pending.

## Data and persistence
The original grammar is preserved as developer source and evidence; it is not the primary learning interface. `assets/lessons/lessons.json` and `study_content.json` are unchanged from v1.2.0, and `kikuyu_grammar.md` was reconstructed with the original SHA-256 verified. The shared knowledge index is built at runtime from source-validated teaching cards; it does not generate unverified translations. Credit: *A Basic Sketch Grammar of Gĩkũyũ*, Robert Englebretson (ed.), with Wambũi Mũringo Wa-Ngatho (language consultant), 2015, CC BY-NC 3.0 Unported. Project repository: https://github.com/EdiGich/ed_gikuyu_app. Preserve source attribution and review licensing before commercial distribution. See [NOTICE.md](NOTICE.md) for every content source and its licence.

Practice history is stored in SQLite (Drift). Reading position, lesson progress, proverb favourites, game rewards, tutor history and `personal_library_v1.json` use local files. The full learning backup in Progress → Learning backup & restore now includes all six SQLite tables and six local JSON stores. Export a private JSON file, or copy it as text. For restoration, choose the saved file with the system file chooser (no storage permission is requested) or paste the full v1.4-format JSON, confirm replacement (not merge), and fully close and reopen the app. A pre-restore local copy is retained and can be shared from the same screen. The backup is unencrypted and includes retained chat and notes; keep it private. API keys, downloaded model files and device appearance settings are not included. New challenge/mistake session sources require the updated app when restoring a backup containing them. No database schema change or new dependency was introduced. Backups larger than 20 MB are not supported by this flow.

## Verification
Run `python tools/verify_study_content.py`, `python tools/verify_learning_integration.py`, `python tools/verify_v120.py`, `python tools/verify_v130.py`, and `python tools/verify_v140.py`, `python tools/verify_grammar_bundle.py`, and `python tools/verify_v150.py`. These are independent Python asset/contract checks, not Flutter runtime tests. See `TEST_REPORT_v1.5.0.md`, `CHANGELOG.md` and `DEVELOPMENT_ROADMAP.md`. Original issue screenshots remain in the pending verification folder until actual device acceptance. No production APK or device screenshot is supplied.

For a release check on a configured machine, run `bash tools/release_check.sh` (add `--apk` for a debug APK build). This does not replace actual device acceptance.

## Private Thimo review pack
See `proverb_review/README.md` in this private development archive. The 50 proposed entries are not approved for release and are excluded from Flutter assets and ignored by Git. Do not publish them until clearance. `python tools/verify_v160.py` checks the draft pack and the release gate. The new About & sources page is accessible from Progress and AI Tutor Settings; links can be copied to a browser.
