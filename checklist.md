# Gĩkũyũ — Phase 6 UI acceptance checklist

Scope: cumulative Phases 1–5, including the original 100 Proverbs (Thimo) page. This is a manual device acceptance checklist, not a record of tests already passed. Preserve the existing single-user, no-login design, offline assets, progress and personal Gemini key. The selected model remains `gemini-3.5-flash-lite`.

Record device, OS, Flutter version, build/commit and date before testing. Tick a box only after observing the expected result. For failures, record the screen, steps, expected/actual result, screenshot and relevant logs (redact API keys). Test on a disposable profile for destructive operations; do not clear the main user's data.

## 1. Build and test prerequisites

Run from the Flutter project root after applying the patch:

```sh
python3 tools/build_lessons.py --check
python3 tools/verify_grammar_bundle.py
python3 tools/build_study_content.py --check
python3 tools/verify_study_content.py
python3 tools/verify_learning_integration.py
flutter pub get
flutter analyze
flutter test
flutter run
```

- [ ] All five Python checks pass; Flutter analysis and all tests pass.
- [ ] Existing installation upgrades without clearing local data; fresh installation opens without login or registration.
- [ ] Test with network available and in airplane mode, on a narrow phone and at least one larger screen; test Android and iOS where supported/available.

## 2. Global UI and navigation

- [ ] Home, Lessons, Practice, Progress and AI Tutor tabs open, show the correct active state and preserve relevant state when switched.
- [ ] Back navigation returns to the expected screen without duplicate screens or unexpected exits.
- [ ] Existing cream/terracotta/green visual identity, typography and spacing remain consistent.
- [ ] Titles, cards, labels, buttons and icons are legible; there is no clipped text, overflow, overlap or blank content.
- [ ] Safe areas, keyboard insets, scrolling and larger system text sizes work on supported devices.
- [ ] Gĩkũyũ letters (ĩ, ũ, Ĩ, Ũ), apostrophes and IPA symbols render correctly offline.
- [ ] Loading, empty and error states are understandable; interactive elements have usable touch targets and accessible labels.
- [ ] Opening screens or preparing tutor drafts does not trigger unsolicited Gemini requests.

## 3. Home

- [ ] Fresh profile shows actual zero learning activity and the first unfinished topic rather than fabricated progress.
- [ ] Continue learning opens the most recently studied unfinished lesson and restores the correct slide.
- [ ] Completion count agrees with Lessons and Progress (156 leaf topics; 184 total path nodes).
- [ ] Daily word/phrase displays Gĩkũyũ, English meaning and a working offline source link.
- [ ] Incomplete practice can be resumed; displayed answered count matches persisted session data.
- [ ] Due revision count and weak-topic recommendations reflect actual answers and update after revision.
- [ ] Proverbs and Mũrutani entry points open their intended screens.

## 4. Lessons and offline grammar reference (Phases 1–2)

- [ ] All nine curriculum stages, chapter introductions and parent/leaf topics are navigable; no topic silently marks itself learned on opening.
- [ ] All 1,309 source slides remain accessible, with no missing deck, blank slide or inaccessible split identifier.
- [ ] Section 1.1.1 shows all three original contrasts: tua/kua, mbũtũ/mbũkũ, mata/maka, with correct English meanings.
- [ ] Structured examples, vocabulary comparisons, noun classes, numeral stems and word/morphological breakdowns are readable and correctly aligned.
- [ ] Complete source is expandable beneath structured cards; reference identifiers match the displayed original passage.
- [ ] Wide tables and interlinear examples scroll horizontally and vertically as needed, preserving row/column alignment and glosses.
- [ ] Swipe, Back/Next, slide index and direct slide navigation update the actual page indicator; final slide completes rather than wraps unexpectedly.
- [ ] Resume a partially read lesson after leaving it and after restarting the app.
- [ ] Explicitly mark a topic learned; confirm completion persists and counts refresh across screens.
- [ ] Inline knowledge checks show correct/incorrect feedback and explanations without network access.
- [ ] Search the offline grammar for `mbũtũ`, an English term and a section identifier; results open the correct slide; empty search results are clear.
- [ ] Glossary, front matter and all seven Stage 9 narratives (Appendices A–G) open offline; original Gĩkũyũ, glosses and translations are readable.
- [ ] Practice from a lesson selects the corresponding available topic; unavailable questions are handled clearly.
- [ ] Ask about a slide opens the existing tutor with an editable, correctly referenced draft; no API call occurs until Send.

## 5. Practice (Phase 3)

- [ ] Setup exposes offline curriculum, AI-generated, mixed, saved AI and spaced revision modes, with clear availability descriptions.
- [ ] Topic selection and session lengths 5, 10, 20 and 30 work; offline bank contains 794 questions across all nine stages.
- [ ] Complete a five-question session through questions 4 and 5: no three-question loop. Repeat for 10, 20 and 30 with a sufficiently large question pool.
- [ ] Progress uses the actual number of questions; a short topic pool reduces session length with a clear notice rather than repeating questions.
- [ ] Options are distinct and readable; one answer is recorded per question; rapid tapping does not double-submit or skip questions.
- [ ] Feedback identifies the selected and correct answer, explanation and source; Next advances only after answering.
- [ ] Last question opens results with the correct score and answer review; no automatic loop to the first question.
- [ ] Leave mid-session and restart; the current question, answers and result state restore correctly.
- [ ] Review source opens the correct grammar slide; returning preserves the session.
- [ ] Explain my mistake prepares a tutor draft with the question, chosen answer, expected answer and source; no automatic API request.
- [ ] AI generation with a personal key yields usable questions; invalid/insufficient responses show a clear fallback and do not break offline practice.
- [ ] Saved generated questions remain usable offline; missing key, offline network or quota failure is handled gracefully.
- [ ] Incorrect answers become due for revision; correct revisions update scheduling and clear the corresponding outstanding mistake.
- [ ] Empty saved-question or revision pools display helpful empty states rather than crashing.

## 6. AI Tutor / Mũrutani (Phase 4)

- [ ] Teaching, Conversation, Translation, Correction and Assessment modes select correctly and display suitable guidance.
- [ ] Auto, Gemini and Offline reference modes are clear and behave as labelled.
- [ ] Personal Gemini key can be entered, saved, masked, tested and cleared in Settings; restart preserves a saved key. Never include a real key in screenshots or logs.
- [ ] Model stays `gemini-3.5-flash-lite`; no paid-model fallback or login requirement appears.
- [ ] Composer accepts English, Kiswahili and Gĩkũyũ; special-character shortcuts, cursor placement and keyboard dismissal work.
- [ ] Ask `What is the difference between tua and kua?`; verify readable explanation, accurate meanings, source reference to 1.1.1 and usable examples.
- [ ] Ask about noun classes 1 and 2; verify relevant structured sections, readable morphology and no empty/repeated headings or exposed raw JSON.
- [ ] Test translation and correction; inspect the Gĩkũyũ, English/Kiswahili translations and explanations of mistakes.
- [ ] Conversation follow-up uses recent relevant context; Assessment asks one question without prematurely revealing the answer.
- [ ] Validated citations open the intended offline source; cited-topic practice opens a relevant local session when available.
- [ ] Save note and Copy work; a saved note is readable in Progress. Recent tutor history remains readable after restart and offline.
- [ ] Clearing history requires appropriate user intent and does not clear saved notes, lesson progress or practice records.
- [ ] Opening a prepared draft while unsent input exists asks before replacement; edit/use/send actions work without duplicate tutor tabs.
- [ ] One deliberate submitted tutor question produces one generation request; controls prevent accidental duplicate submission. No API call for formatting, navigation or local retrieval.
- [ ] Offline reference works without a key; Auto falls back to labelled local source passages, not a fabricated AI reply.
- [ ] Gemini mode shows actionable connection/key/quota/model/invalid-response errors; test with mocked errors or naturally occurring failures rather than deliberately exhausting quota.
- [ ] Offline Packs does not advertise working local Gemma inference; no large model download is required for offline lessons or practice.

## 7. Progress and unified integration (Phase 5)

- [ ] Fresh profile shows no invented scores, activity or streaks.
- [ ] Completed sessions, total answers, correct answers, accuracy, answers today, due revisions, retained tutor turns and saved notes match local records.
- [ ] Seven-day activity reflects recorded reading, practice and tutor events rather than invented study duration.
- [ ] Marking a lesson learned refreshes completion counts consistently across Home, Lessons and Progress.
- [ ] Wrong source-linked answer appears under the appropriate weak topic; Read lesson, Practise topic and Ask tutor open the intended destinations.
- [ ] Correct revision clears outstanding weakness while historical accuracy retains both attempts.
- [ ] Unattributed questions contribute to overall accuracy without being misassigned to unrelated topics.
- [ ] Saved tutor notes expand and remain readable offline; refresh/app resume updates the dashboard.
- [ ] Standalone topic practice and root Practice tab reconcile correctly on return.
- [ ] Existing database backup/export UI accurately describes its scope; use a disposable fixture to verify restore. Do not expect grammar ticks, reading positions or tutor history in this backup.

## 8. Thimo — 100 Proverbs (original design retained)

- [ ] Home opens the Proverbs page; Back returns correctly.
- [ ] Header reads “Thimo · Proverbs” / “Words of the elders.” and the stacked-card layout, decorative stripe and earth-tone styling remain intact.
- [ ] All 100 cards are reachable, numbered correctly and display both Gĩkũyũ and English meanings offline.
- [ ] Swipe left or Next advances exactly one card without saving a favourite; swipe right or Favourite saves the card and advances once.
- [ ] Swipe animations, drag stamps and stacked-card motion are smooth; a short/cancelled swipe returns to the current card.
- [ ] Card 100 wraps to card 1 intentionally (unlike finite Practice sessions).
- [ ] Heart toggle saves/removes the current proverb and updates the favourites count correctly; favourites persist after restart.
- [ ] All 100 / Favourites filters show the appropriate deck; no duplicate favourites, stale card or invalid index.
- [ ] Remove the current favourite while in Favourites-only mode: deck and count refresh; removing the last favourite shows the empty state and Browse all proverbs works.
- [ ] Rapid heart taps, swipes, button taps and filter switches during animation do not lose favourites, crash or skip unpredictably. These are known pre-existing state-management risk areas, not confirmed fixes.
- [ ] Copy places the complete displayed proverb and English meaning on the clipboard.
- [ ] Long proverbs and meanings remain readable with large text and small screens; no clipping or inaccessible buttons.
- [ ] No network, Gemini key or login is needed for any proverb functionality.

## 9. Final end-to-end acceptance

- [ ] Airplane-mode cold launch → Home → lesson → knowledge check → five-question practice → results → Progress → Proverbs works end to end.
- [ ] Online lesson → tutor draft → explicitly Send → source citation → offline practice → incorrect answer → revision → updated Progress works end to end.
- [ ] Restart after partial lesson, practice and saved tutor response; verify progress, session, notes, history and proverb favourites persist.
- [ ] Existing user data and personal key survive the cumulative patch without reinstallation or reset.
- [ ] No reproducible crash, overflow, broken navigation, inaccessible curriculum or practice loop remains; all critical failures are remediated and retested.

## Known scope boundaries

The PDF audit confirmed that page 18 is blank and no substantive extracted text is missing; Figures 6–7 (intonation diagrams) are not visually reproduced in the app. Native-speaker recordings, linguistic validation of AI/generated teaching material and proverb translations, richer exercise types, local AI inference and complete unified backup are outside the delivered implementation. These are not new Phase 6 UI requirements. Flutter/device and live Gemini acceptance are still pending. No code is changed by adding this checklist.

## Sign-off

Device / OS: __________  Build / commit: __________  Date: __________

Result: PASS / FAIL / BLOCKED / NOT RUN

Open defects and evidence: ________________________________________
