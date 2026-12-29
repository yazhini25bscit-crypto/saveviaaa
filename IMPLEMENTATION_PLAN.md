# Savevia — Implementation Plan

- **App Name:** Savevia (`com.savevia.savevia`)
- **Category:** Government Services
- **Technology:** Flutter + Dart (Material 3, Light + Dark themes)
- **Platform:** Android APK (primary) & Web preview
- **Languages:** English (`en`), Tamil (`ta`), Hindi (`hi`)
- **Working Folder:** `Source-Code/`

## Goal & Outcome

Citizens need simpler access to accurate details about government services and scheme bookmarks. Savevia provides a focused, offline-first digital guide with organized information, document requirements, clear real-world examples, searchable content, and an actionable checklist and activity feed.

## Screens & Bottom Navigation

1. **Directory (`directory_screen.dart`)** — Searchable catalog of government schemes with category filters and instant bookmarking.
2. **Bookmarks (`bookmarks_screen.dart`)** — Organized bookmarks grouped by preparation stage (*Saved*, *Gathering Docs*, *Ready*, *Submitted*) with personal notes.
3. **Checklist & Activity (`activity_screen.dart`)** — Actionable next steps across bookmarked schemes and chronological activity history.
4. **Examples (`examples_screen.dart`)** — Clear citizen walkthrough examples showing eligibility, sample documents, and expected outcomes.
5. **Scheme Guide (`scheme_detail_sheet.dart`)** — Full guide with overview, eligibility, document checklist, next-step guidance, and citizen examples.

## File Structure (`Source-Code/lib/`)

- `lib/main.dart` — App entry point
- `lib/app.dart` — `SaveviaApp` Material 3 shell, localization (`en`, `ta`, `hi`), bottom navigation
- `lib/core/theme/app_theme.dart` — Civic teal Material 3 light & dark themes
- `lib/l10n/app_strings.dart` — Tri-lingual strings (English, Tamil, Hindi)
- `lib/models/scheme.dart` — Data models for schemes, documents, examples, next steps, bookmarks, and activity
- `lib/data/schemes_seed.dart` — Offline-first curated government scheme guide dataset
- `lib/state/savevia_store.dart` — State container for search, bookmarks, checklists, activity, and language selection
- `lib/screens/` — Feature screens (`directory_screen.dart`, `bookmarks_screen.dart`, `activity_screen.dart`, `examples_screen.dart`, `scheme_detail_sheet.dart`)
- `lib/widgets/scheme_card.dart` — Reusable scheme summary card

## Milestones

| Milestone | Scope | Verification |
| :--- | :--- | :--- |
| **M1 — Project Setup & Tri-lingual Shell** | Flutter skeleton in `Source-Code/`, M3 Light/Dark themes, `en`/`ta`/`hi` switcher, 4-tab bottom nav | `flutter analyze`, `flutter test` |
| **M2 — Searchable Directory & Scheme Cards** | Instant search across titles, requirements, examples, tags + category filters | `flutter analyze`, `flutter test` |
| **M3 — Bookmarks & Preparation Stages** | Stage folders (*Saved*, *Gathering Docs*, *Ready*, *Submitted*), personal notes, local persistence | `flutter analyze`, `flutter test` |
| **M4 — Actionable Checklist & Activity Feed** | Interactive document + next-step checklists, readiness %, pending action queue, activity timeline | `flutter analyze`, `flutter test` |
| **M5 — Clear Citizen Examples & Custom Bookmarks** | Dedicated clear examples walkthroughs + add custom scheme bookmark flow | `flutter analyze`, `flutter test` |
| **M6 — Release APK & Final Polish** | End-to-end tests, Android release APK/AAB build in `apk/`, screenshots in `assets/screenshots/` | `flutter analyze`, `flutter test`, `flutter build apk --release` |
