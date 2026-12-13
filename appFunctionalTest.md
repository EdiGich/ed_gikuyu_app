# Gĩkũyũ App - Functional Test & Analysis Document

**Date**: 2025  
**App Version**: Development  
**Platform**: Flutter (Riverpod, Drift, Google Fonts, Just Audio, Dio, Flutter Secure Storage)

---

## 1. Current Architecture Overview

### Core Modules
| Module | Location | Purpose |
|--------|----------|---------|
| **Curriculum** | lib/curriculum/ | Lesson generation, DB sync, card validation |
| **Lessons** | lib/lessons/ | Grammar lesson data models, bundle provider |
| **Learning Path** | lib/grammar_path/, lib/screens/lessons_screen.dart | 9-chapter visual learning path |
| **Lesson Screen** | lib/screens/lesson_screen.dart | Source slide viewer with cards |
| **Practice** | lib/screens/practice_screen.dart, lib/services/practice_service.dart | Generated/offline/review sessions |
| **Tutor** | lib/domain/tutor_engine.dart, lib/screens/tutor_screen.dart | Gemini + local retriever AI tutor |
| **Data** | lib/data/app_database.dart | Drift SQLite with curriculum, practice, tutor tables |
| **Providers** | lib/providers.dart | Riverpod providers for DI |

---

## 2. Issues Found & Required Fixes

### 2.1 Remove PDF/Markdown Artifacts from UI Content

**Problem**: Lesson content contains PDF page markers and markdown artifacts:
- `<!-- PDF page N -->` comments in content
- `` ```text `` markdown code fences
- `List of Tables ..............................` TOC dots
- `PDF page` references in `sourceLabel` and `sourceText`
- `Markdown lines X–Y` in source labels

**Files to Fix**:
- lib/lessons/lesson_data.dart:20-24 - `sourceLabel` getter includes "PDF page" and "Markdown lines"
- lib/screens/lesson_screen.dart:63, 148, 242 - Displays `sourceLabel` in UI
- lib/services/practice_service.dart:34 - Practice questions include `slide.sourceLabel`
- lib/screens/grammar_reference_screen.dart:51 - Shows `sourceLabel` in search results
- lib/screens/tutor_screen.dart:298 - Shows citation `sourceLabel`

**Slide Data Source**: `assets/lessons/lessons.json` contains `body` and `sourceText` with PDF/markdown artifacts

**Fix Strategy**:
1. Clean `sourceLabel` in `SourceSlide` to show only human-readable reference (e.g., "Section 1.1.1 · lines 10-25")
2. Strip `<!-- PDF page N -->`, `` ```text ``, `` ``` `` from slide bodies during JSON generation or at load time
3. Remove `sourceText` field from JSON or make it internal-only
4. Update `sourceLabel` to use section numbers instead of PDF pages

---

### 2.2 Cross-Reference Navigation (Section Links)

**Problem**: Content references like "see section 3.2.5", "section 1.5.2", "section 2.1.1.3" are plain text - not clickable.

**Current State**: 
- 100+ occurrences of `section \d+(\.\d+)*` patterns in lesson bodies
- No parsing/linkification logic exists
- `sourceLabel` shows "Markdown lines" not section IDs

**Required Implementation**:
1. **Parser**: Regex to detect `section \d+(\.\d+)*` patterns in slide bodies
2. **Linkification**: Convert to tappable `GestureDetector` / `LinkableText` widgets
3. **Navigation**: Tap → find lesson by section ID → push `LessonScreen` with back-stack
4. **Back Navigation**: "Return to Section X.Y" button in app bar or bottom sheet

**Data Mapping Needed**:
- Section ID (e.g., "3.2.5") → Lesson ID (e.g., "3.2.5") → Chapter/Node in `grammar_path.json`
- Need bidirectional map: `sectionId ↔ {lessonId, slideIndex, chapterNum}`

**Files to Modify**:
- lib/lessons/lesson_data.dart - Add section ID extraction
- lib/screens/lesson_screen.dart - Linkify body text, handle navigation
- lib/providers.dart - Add navigation provider with history stack

---

### 2.3 Gemini API Key - Secure Default Integration

**Current State**: 
- Key stored via `flutter_secure_storage` (good)
- Can be set in Settings screen (good)
- `--dart-define=GEMINI_API_KEY` at build time (exists in `main.dart:10`)
- **Missing**: Default key bundled securely for first-run experience

**Required**:
1. Generate encrypted default key at build time (or fetch from secure remote config)
2. Auto-populate secure storage on first app launch if empty
3. No plaintext key in source code

**Files to Modify**:
- lib/main.dart - First-run bootstrap logic
- lib/services/secure_storage.dart - Add `initializeDefaultKey()`
- lib/providers.dart - Handle missing key gracefully

---

### 2.4 Content Cleaning Pipeline (Build-Time)

**Current**: `tools/build_lessons.py` generates `assets/lessons/lessons.json` with raw markdown/PDF artifacts.

**Required**: Pre-process slide bodies to:
- Strip `<!-- PDF page N -->` comments
- Remove `` ```text `` and `` ``` `` fences
- Remove TOC dot leaders (`\.{4,}`)
- Convert `PDF page N` → section reference
- Remove `sourceText` field or mark as internal

**File**: `tools/build_lessons.py` - Add cleaning step in `clean_lines()` or new `sanitize_body()`

---

## 3. Implementation Priority & Effort

| Task | Priority | Effort | Dependencies |
|------|----------|--------|--------------|
| 2.1 Clean PDF/markdown artifacts from UI | **Critical** | Medium | `lessons.json` regeneration |
| 2.2 Cross-reference linkification + nav | **High** | High | Section ID mapping, navigation provider |
| 2.3 Default Gemini key bootstrap | **Medium** | Low | Secure storage, first-run logic |
| 2.4 Build-time content cleaning | **Medium** | Medium | `build_lessons.py` changes, JSON regen |

---

## 4. Questions for Clarification

1. **Gemini Default Key**: Do you have a default key to bundle, or should I implement a "fetch from remote config on first launch" pattern?

2. **Navigation Scope**: Should cross-reference taps open in:
   - Same `LessonScreen` with back-stack (replace current)?
   - New `LessonScreen` pushed on stack with visible back button?
   - Modal bottom sheet with "Return" button?

3. **Section ID Format**: Use existing lesson IDs (e.g., "3.2.5") as section IDs, or create separate `sectionId` field in JSON?

4. **Back Navigation UX**: "Return to Section X.Y" button in:
   - AppBar leading?
   - Floating action button?
   - Bottom persistent sheet?

5. **Content Cleaning**: Should `sourceText` be removed entirely from JSON, or kept for debugging (marked internal)?

---

## 5. Test Verification Plan

After implementation:
```bash
# 1. Regenerate lessons
python tools/build_lessons.py kikuyu_grammar.md assets/curriculum/grammar_path.json assets/lessons/lessons.json

# 2. Run linter (should show 0 for cleaned categories)
python lint_lessons.py assets/lessons/lessons.json

# 3. Run unit/widget tests
flutter test

# 4. Manual: Open lesson with "section 3.2.5" reference → tap → navigate → return
```

---

## 6. Files Summary for Implementation

### Core Changes
- lib/lessons/lesson_data.dart - Clean `sourceLabel`, add section ID extraction
- lib/screens/lesson_screen.dart - Linkify bodies, handle section tap navigation
- lib/providers.dart - Add `sectionNavigationProvider` with history
- tools/build_lessons.py - Sanitize body text, strip artifacts
- lib/main.dart / lib/services/secure_storage.dart - Default Gemini key bootstrap

### UI Polish
- lib/screens/tutor_screen.dart - Clean citation labels
- lib/screens/grammar_reference_screen.dart - Clean search result labels
- lib/services/practice_service.dart - Clean practice question explanations

---

**Ready to proceed with implementation once clarifications are resolved.**