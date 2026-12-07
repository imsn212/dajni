---
name: flutter-project-analyzer
description: >
  ALWAYS activate first on any Flutter project. Analyzes pubspec.yaml, lib folder structure,
  state management, packages, naming conventions, tests, and UI maturity. For this repository,
  detect and preserve the existing lib/pages/<feature> structure before recommending changes.
---

# Flutter Project Analyzer

## Purpose

Build a quick project profile before editing Flutter code. The goal is to follow the project
that exists, not force generic architecture onto it.

## When To Activate

- Starting work on a Flutter project.
- Adding a feature or refactoring.
- Deciding which skills should guide the change.
- Before recommending architecture, packages, or folder moves.

## Analysis Protocol

### 1. Read pubspec.yaml

Detect:

- App name and Dart SDK constraint.
- State management: Riverpod, BLoC, Provider, GetX, setState.
- Navigation: GoRouter, AutoRoute, Navigator 1.0.
- Networking: Dio, http, Firebase.
- Local data: Isar, SQLite, Hive, Drift, SharedPreferences.
- UI: Material 3, google_fonts, SVG/image/cache packages, animation packages.
- Testing: mocktail/mockito, integration_test, golden tools.
- Code generation: build_runner, freezed, json_serializable, riverpod_generator, Isar generator.

### 2. Analyze lib Structure

Classify the project:

```text
DAJNI PAGES-FIRST:
  lib/pages/<feature>/controllers/models/services/ui/widgets/utils

CLEAN FEATURE-FIRST:
  lib/features/<feature>/data/domain/presentation

TYPE-FIRST:
  lib/models + lib/screens + lib/services + lib/widgets

FLAT:
  many files directly under lib/

MIXED:
  more than one of the above
```

For this repository, `DAJNI PAGES-FIRST` is the preferred detected pattern. Recommend continuing
it unless the user explicitly asks for migration.

### 3. Inspect Nearby Conventions

Before writing files, inspect the nearest feature:

- Does it use `ui/` or direct page files?
- Does it use `widgets/`, `views/`, or both?
- Does it use `controllers/`, `logic/`, or providers?
- Does it place local database code in `database/` or global `lib/isar_database/`?

Mirror the local convention.

### 4. Naming And Scale

Check:

- File names are `snake_case.dart`.
- Class names are `PascalCase`.
- Variables and methods are `camelCase`.
- Generated files are present and not manually edited.
- Count Dart files under `lib/` to estimate risk:
  - under 20: small
  - 20 to 80: medium
  - over 80: large, use stricter boundaries

### 5. UI And Arabic Readiness

Check:

- ThemeData and Material 3 usage.
- Hardcoded colors and text styles.
- Google Fonts or app font strategy.
- RTL/Arabic support: `flutter_localizations`, `Directionality`, directional padding.
- Large widgets that should be split.

### 6. Code Quality

Check:

- `analysis_options.yaml` exists and which lint baseline it uses.
- Tests under `test/` and `integration_test/`.
- Generated code workflow.
- Obvious anti-patterns: business logic inside widgets, API calls in UI, huge utility files.

## Project Profile Output

Return a concise profile:

```markdown
## Flutter Project Profile

App: ...
Scale: ...
Architecture: Dajni Pages-First / Clean Feature-First / Type-First / Mixed
Recommended structure: keep current / add feature-local folders / migration needed only if requested

State management: ...
Navigation: ...
Data: ...
Backend: ...
UI maturity: ...
Arabic/RTL readiness: ...
Tests: ...

Relevant skills:
- flutter-project-structure
- [state/database/ui/testing skills based on findings]
```

## Checklist For AI

- [ ] Did you read `pubspec.yaml` and inspect `lib/` before deciding?
- [ ] Did you detect whether this repo uses `lib/pages/<feature>`?
- [ ] Did you preserve nearby folder naming conventions?
- [ ] Did you avoid recommending `lib/features` migration unless requested?
- [ ] Did you route to only the skills relevant to the actual change?
