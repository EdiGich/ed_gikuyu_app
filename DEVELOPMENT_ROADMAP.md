# Development roadmap

| Pass | Version | Status |
|---|---|---|
| 1 | 1.1.0 educational presentation | Implemented; data checks passed; detailed linguistic/UI review pending |
| 2 | 1.1.0 UI and feedback | Implemented; device review pending |
| 3 | 1.1.0 test and release | Static checks performed; device acceptance pending; screenshots not marked resolved |
| 4 | 1.2.0 learning journey | Implemented; device review pending |
| 5 | 1.2.0 games and rewards | Implemented; data pools checked; runtime testing pending |
| 6 | 1.3.0 offline knowledge engine | Implemented source-linked index, exact offline lookup and constrained lexical practice; static checks passed |
| 7 | 1.3.0 dictionary and expanded learning features | Implemented library, saved review, bookmarks, daily words/proverbs and seven readings; audio awaits verified recordings |
| 8 | 1.3.0 integration and release | Source package and independent asset checks complete; Flutter compile/test, device acceptance and live Gemini pending |

The app must remain offline-first. A sourced grammar example is not necessarily a native-speaker-validated teaching sentence. Keep original references and attribution in developer data, validate learning content with a Gĩkũyũ speaker, and avoid inventing grammatical rules. The current mixed source layouts still need review for table alignment and contextual references; comprehensive pedagogical rewriting and improved ordinary practice distractors are follow-up work. Listening games require verified audio.

For v1.3.0, the existing 729 teaching cards index into 707 distinct records (129 lexical, 578 worked examples). The new practice selector improves eligible lexical distractors and conservatively omits one known ambiguous lexical question from new sessions. Remaining sentence/grammar items are unchanged. All original assets remain available internally. See `TEST_REPORT_v1.3.0.md`.

## Extended phases (v1.4.0+5)
The eight original passes were addressed in v1.1–1.3, with runtime acceptance pending. Phases 5 and 6 are interpreted as follow-up reliability and guided learning rather than a repeat of passes 5–6.

| Phase | Scope | Status |
|---|---|---|
| 5 | Full learning backup/restore, key handling, favourite persistence | Source implementation; static checks and device testing pending as described in report |
| 6 | Guided due-vocabulary review, constrained grammar-game selection, usability | Source implementation; static checks and device testing pending as described in report |

Outstanding: Flutter analyzer/compiler, device backup/restore and screenshots, live Gemini, native audio and offline generative inference, native-speaker review, source table layouts, and production release.

## Extended phases (v1.5.0+6)

| Phase | Scope | Status |
|---|---|---|
| 7 | Daily challenges, mistakes, advanced grammar games, cultural reader | Source implemented; independent data checks pass |
| 8 | Appearance, accessibility and performance improvements, acceptance preparation | Source implemented in part; full runtime, contrast and performance acceptance pending |
| Audio | Local reviewed-recording player and manifest | Player implemented; zero recordings supplied |
| Native AI | On-device generative model | Not implemented; requires model, platform integration and runtime testing |

No claim of production readiness. Native speaker review, contextual content/table QA, device testing and screenshot verification remain outstanding.

## v1.6.0+8 — Thimo review and credits
About & sources implemented. Fifty new candidates prepared, held outside bundled assets pending linguistic and reuse approval. No expansion of the original 100 in this review build. Existing provenance review and native audio/device acceptance remain outstanding.
