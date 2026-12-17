# v1.6.0+8 — review build verification

- Eight Python verification scripts passed: study content, learning integration, v120, v130, v140, grammar bundle, v150 and v160.
- v160 compared 227 original asset, source and screenshot files to the v1.5.1 archive byte-for-byte; all match.
- Exactly 50 new draft candidates, IDs 101–150, with source spelling, distinct punctuation/diacritic-normalised strings, meanings, suggested usage, examples and source locators. Manual semantic/variant duplication checks and native-speaker orthographic and contextual validation remain necessary.
- Promotion dry-run rejected the pending candidate pack. It has no approved rights or linguistic attestations. Flutter asset configuration omits the private review folder; `.gitignore` prevents inadvertent addition of it to Git. The runtime deck still contains 100 proverbs.
- About & sources navigation and GitHub URL present; original grammar credits and distinct proverb research references present. Clipboard links and layout require device testing.
- Audio manifest remains empty, and the existing Home entry visibility gate passes static verification. No real audio, no new audio entry.
- Updated historical version assertions, with previous checks maintained. No dependency changes. Added Dart tests for conditional contextual notes and sharing; not executed because Flutter/Dart are unavailable. No APK, runtime or device screenshot acceptance. No push to GitHub.
- Original 100 proverb provenance and cultural usage remain outstanding, as this iteration is limited to 50 new candidates. This build must not be described as 150 verified published proverbs. Do not publish private pack or use pending entries in release until the rights and linguistic review is completed.
