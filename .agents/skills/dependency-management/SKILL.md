---
name: dependency-management
description: >
  Manage Flutter packages in pubspec.yaml. Covers adding, upgrading, auditing,
  dev_dependencies vs dependencies, version constraints, dependency_overrides, and package
  sprawl. Use when adding packages or reviewing stale dependency guidance.
---

# Dependency Management

## Purpose

Keep dependencies useful, current, and minimal. Every package adds maintenance and security
risk, so prefer existing project packages and small local code for trivial helpers.

## Workflow

1. Read the existing `pubspec.yaml`.
2. Check whether an equivalent package is already present.
3. If adding a package, prefer `flutter pub add` so pub resolves a compatible version.
4. For version-sensitive advice, verify the current pub.dev version before editing docs.
5. Run `flutter pub get` after changing dependencies.
6. Run analyzer/tests if the change can affect code generation or imports.

## Dependency Types

```yaml
dependencies:
  flutter:
    sdk: flutter
  # Runtime packages compiled into the app.
  dio: ^5.0.0

dev_dependencies:
  flutter_test:
    sdk: flutter
  # Build/test/lint tools. Not app runtime.
  build_runner: ^2.0.0
  mocktail: ^1.0.5
  flutter_lints: ^6.0.0
```

As of the latest pub.dev check during this skill update:

- `workmanager`: `^0.9.0+3`
- `very_good_analysis`: `^10.3.0`
- `mocktail`: `^1.0.5`
- `riverpod`: `^3.3.2`

Do not treat these as permanent. Re-check pub.dev when updating actual project dependencies.

## Version Constraints

- Use caret constraints such as `^1.2.3` for normal packages.
- Never use `any`.
- Avoid exact pins unless a real compatibility issue requires it.
- Keep `dependency_overrides` temporary and documented.

## Before Adding A Package

Ask:

- Is it actively maintained?
- Does the current app already include something equivalent?
- Is it official, Flutter Favorite, or widely used?
- Is the feature worth the extra dependency?
- Does it work on all target platforms for this app?

## Anti-Patterns

- Putting build/test/lint tools in `dependencies`.
- Adding packages for tiny helpers such as color parsing or one date formatter.
- Upgrading major versions casually during an unrelated feature.
- Leaving `dependency_overrides` without a comment and cleanup plan.
- Editing generated lockfiles without running `flutter pub get`.

## Checklist For AI

- [ ] Did you inspect the current `pubspec.yaml` first?
- [ ] Did you avoid adding a package if existing code can handle it cleanly?
- [ ] Are dev tools in `dev_dependencies`?
- [ ] Are versions compatible and not set to `any`?
- [ ] Did you mention if current versions were verified from pub.dev?
