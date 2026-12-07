# Dajni Agent Skills

This folder contains local skills for AI coding agents working on this Flutter project.

## Project Convention

For this repository, prefer the existing feature layout under `lib/pages/`.

The most important local pattern is:

```text
lib/pages/<feature>/
  controllers/
  models/
  services/
  ui/
  widgets/
  utils/
```

Use the exact folders that already exist in the nearest feature. Do not introduce a new
`lib/features/domain/presentation` architecture unless the user explicitly asks for a migration.

## Recommended Skill Order

1. `flutter-project-analyzer` - inspect the project before changing code.
2. `flutter-project-structure` - decide where files belong.
3. Feature-specific skills - database, Firebase, networking, forms, testing, UI, etc.
4. `ui-baseline-audit` or `ui-polish` - final UI quality pass.
5. `unit-testing` or `widget-testing` - verify behavior.

## Skill Groups

| Group | Skills |
|---|---|
| Project and architecture | `flutter-project-analyzer`, `flutter-project-structure`, `feature-first-architecture`, `clean-architecture`, `repository-pattern`, `use-cases` |
| UI and design | `ui-design`, `ui-impeccable`, `ui-baseline-audit`, `ui-polish`, `ui-motion-craft`, `material3`, `color-system`, `typography`, `spacing-system`, `responsive-design`, `adaptive-ui`, `animations`, `accessibility` |
| Data and backend | `dio-networking`, `isar-database`, `offline-first`, `caching`, `realtime-streams`, `firebase-*`, `firestore-data-modeling` |
| State and dependencies | `state-management`, `dependency-injection`, `dependency-management`, `code-generation`, `linting` |
| Testing and review | `unit-testing`, `widget-testing`, `mocking`, `code-review` |
| Agent workflow | `prompt-engineering`, `agent-delegation`, `git-workflow` |

## Maintenance Notes

- Keep skills concise and practical.
- Prefer examples from this repository.
- Update versions and package guidance periodically.
- Keep files encoded as clean UTF-8.
