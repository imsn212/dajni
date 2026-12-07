---
name: feature-first-architecture
description: >
  Organize Flutter code by business feature instead of global file type. Use when adding
  a major feature, refactoring scattered code, or creating a new module. In this repository,
  apply feature-first through the existing lib/pages/<feature> structure unless the user
  explicitly asks for a lib/features clean-architecture migration.
---

# Feature-First Architecture

## Purpose

Feature-first means code lives near the business area it belongs to. It does not always mean
`lib/features/<feature>/data/domain/presentation`. In this app, the current feature-first
shape is `lib/pages/<feature>/...`.

## Preferred Shape In This Repo

Use the local convention first:

```text
lib/pages/<feature>/
  controllers/
  models/
  services/
  ui/
  widgets/
  utils/
```

Examples already present:

- `lib/pages/ads/controllers/models/services/ui`
- `lib/pages/borsa/borsa_alaf/controllers/models/services/ui`
- `lib/pages/weather/models/services/utils/widgets`
- `lib/pages/cycleshome/leave_management/data/logic/pdf/ui`

When adding to an existing area, mirror that area's exact names. For example, if a feature
uses `logic/` instead of `controllers/`, continue with `logic/`.

## Clean Feature Layers

Use full clean layers only when the surrounding project already uses them or the user asks
for a migration:

```text
lib/features/auth/
  data/
    datasources/
    models/
    repositories/
  domain/
    entities/
    repositories/
    usecases/
  presentation/
    pages/
    widgets/
    providers/
```

Do not mix this structure into one small part of the current repo without a migration plan.

## Boundary Rules

- Feature UI belongs inside that feature, not in a global widgets folder.
- Feature models belong inside that feature unless they are persisted globally in Isar.
- Feature services own API/local business operations for that feature.
- Cross-feature shared code should move to `lib/utils/` or a clearly named shared area only
  after two or more real features use it.
- Avoid direct feature-to-feature imports for business logic. Pass data through routes,
  controllers/providers, or shared services.

## Migration Guidance

If the user asks to migrate architecture:

1. Pick one feature, preferably isolated and low-risk.
2. Move files inside that feature only.
3. Keep public imports stable where possible.
4. Run analyzer/tests.
5. Repeat feature by feature.

Never migrate the whole app in one sweep unless explicitly requested.

## Anti-Patterns

- Creating `lib/features/` while the app still mostly uses `lib/pages/`.
- Splitting a simple feature into `data/domain/presentation` with no real domain logic.
- Creating giant `common`, `helpers`, or `shared` folders with unrelated code.
- Moving files only for aesthetics without improving ownership or maintainability.
- Adding empty folders from a template.

## Checklist For AI

- [ ] Did you inspect the feature's existing folder names first?
- [ ] Did you keep new code inside `lib/pages/<feature>/` for this repo?
- [ ] Did you avoid clean-architecture migration unless requested?
- [ ] Are shared files shared because at least two real features need them?
- [ ] Are imports kept stable and easy to understand?
