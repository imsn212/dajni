---
name: flutter-project-structure
description: >
  Define and enforce the Flutter project folder structure. Use when starting a new feature,
  deciding where to place files, or refactoring folders. Prefer the existing Dajni-style
  pages/<feature> layout when working in this repository; use clean feature layers only
  when the project already uses them or the user asks for a migration.
---

# Flutter Project Structure

## Purpose

Keep the codebase predictable. Folder structure is not a trophy; it should match the
project's current shape unless there is a clear reason to migrate.

In this repository, the preferred style is the existing `lib/pages/<feature>/` pattern,
especially the shape used by `lib/pages/ads`:

```text
lib/
  main.dart
  pages/
    ads/
      controllers/
      models/
      services/
      ui/
      inline_ads_banner.dart
    borsa/
      borsa_alaf/
        controllers/
        models/
        services/
        ui/
    weather/
      models/
      services/
      utils/
      widgets/
      weather_details_page.dart
  isar_database/
  utils/
```

## When To Activate

- Adding a new page or feature.
- Moving files around.
- Deciding whether a class belongs in `controllers`, `models`, `services`, `ui`, `widgets`, `utils`, or database folders.
- Reviewing a feature whose files are scattered across unrelated locations.

## Repository-First Rule

Before creating folders, inspect nearby features and copy their convention.

For this app:

| File kind | Preferred location |
|---|---|
| Page/screen widgets for a feature | `lib/pages/<feature>/ui/` or directly under `lib/pages/<feature>/` if that feature already does it |
| Reusable feature widgets | `lib/pages/<feature>/widgets/` |
| Controllers/state holders | `lib/pages/<feature>/controllers/` or existing `logic/` folder |
| Feature models | `lib/pages/<feature>/models/` |
| API/local business services | `lib/pages/<feature>/services/` |
| Feature helpers | `lib/pages/<feature>/utils/` |
| PDF/report generation | `lib/pages/<feature>/pdf/` |
| Feature local database helpers | `lib/pages/<feature>/database/` |
| Global Isar collections/repositories | `lib/isar_database/<domain>/` |
| App-wide helper data | `lib/utils/` |

Do not introduce `lib/features/`, `domain/`, or `presentation/` into this repo unless the
user explicitly asks for a migration or the surrounding feature already uses that style.

## New Feature Template For This Repo

Use this as the default when adding a medium or large feature:

```text
lib/pages/<feature_name>/
  controllers/
    <feature_name>_controller.dart
  models/
    <feature_name>_model.dart
  services/
    <feature_name>_service.dart
  ui/
    <feature_name>_page.dart
  widgets/
    <specific_widget>.dart
  utils/
    <specific_helper>.dart
```

For a small one-screen feature, it is acceptable to start with:

```text
lib/pages/<feature_name>/
  <feature_name>_page.dart
  widgets/
```

Grow folders only when there is real code to put in them.

## Naming Rules

| Type | Pattern | Example |
|---|---|---|
| Page | `{name}_page.dart` | `ads_page.dart` |
| Widget | `{specific_name}.dart` or `{name}_widget.dart` | `ad_card.dart` |
| Controller | `{name}_controller.dart` | `ad_controller.dart` |
| Model | `{name}_model.dart` | `ad_model.dart` |
| Service | `{name}_service.dart` | `ad_service.dart` |
| Calculator | `{domain}_calculator.dart` | `ventilation_calculator.dart` |
| Generated Isar file | `{model}.g.dart` | `cycle.g.dart` |

Use `snake_case.dart` for file names and `PascalCase` for Dart class names.

## Placement Heuristics

- If the code is only used by one page feature, keep it inside that feature.
- If the code is used by two or more feature areas, move it to `lib/utils/` or a clearly named shared folder only after duplication is real.
- If the code stores persistent poultry-cycle data, prefer `lib/isar_database/cycles/`.
- If the code is UI-only, do not put it in `services` or `controllers`.
- If a `build()` method becomes large, extract feature-local widgets before creating global shared widgets.

## Anti-Patterns

- Creating `lib/features/` in this repo while the rest of the app uses `lib/pages/`.
- Moving one feature to Clean Architecture while adjacent features keep the pages/controllers/models/services shape.
- Adding empty folders just because a template says so.
- Creating vague files such as `helpers.dart`, `utils.dart`, or `common.dart`.
- Putting API calls or database writes directly inside page widgets.
- Putting feature-specific widgets in app-wide folders.

## Checklist For AI

- [ ] Did you inspect the nearest existing feature before adding files?
- [ ] Does the new code follow the `lib/pages/<feature>/controllers/models/services/ui/widgets` convention where appropriate?
- [ ] Did you avoid introducing `features/domain/presentation` unless explicitly requested?
- [ ] Are file names `snake_case.dart`?
- [ ] Is shared code only shared after two or more real users exist?
- [ ] Are database models/repositories placed consistently with existing Isar folders?
