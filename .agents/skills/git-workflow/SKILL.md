---
name: git-workflow
description: >
  Apply best practices for Git in Flutter projects. Covers commit message conventions
  (Conventional Commits), branch naming, handling pubspec.lock, and ignoring generated
  files. Use when making commits, creating branches, or setting up .gitignore.
---

# Git Workflow & Conventions

## Purpose

A chaotic Git history makes it impossible to track down when a bug was introduced, auto-generate
changelogs, or understand the intent behind a change. This skill enforces a structured Git workflow
using Conventional Commits, standard branch naming, and proper `.gitignore` management for Flutter.

## When to Activate

- Creating a new branch for a feature or bugfix
- Writing a commit message
- Resolving merge conflicts in `pubspec.lock` or iOS/Android native files
- Setting up the `.gitignore` file for a new project

## When NOT to Activate

- When making purely experimental, uncommitted local changes

---

## 1. Branch Naming

Branch names should describe the *intent* of the work and link to an issue tracker if applicable.

**Format:** `type/ticket-id-short-description`

| Type | Description | Example |
|------|-------------|---------|
| `feature/` | New features or screens | `feature/AUTH-12-google-login` |
| `fix/` | Bug fixes | `fix/CART-45-null-crash` |
| `refactor/` | Code structure changes | `refactor/extract-ui-components` |
| `chore/` | Tooling, config, CI changes | `chore/update-flutter-sdk` |
| `docs/` | README or documentation | `docs/api-readme` |

---

## 2. Conventional Commits

Every commit message must follow the Conventional Commits specification. This allows automated tools to generate release notes.

**Format:**
```
type(scope): short summary

[optional body explaining WHY this change was made]

[optional footer / issue reference]
```

**Types:**
- `feat`: A new feature (Correlates with MINOR in Semantic Versioning).
- `fix`: A bug fix (Correlates with PATCH in Semantic Versioning).
- `docs`: Documentation only changes.
- `style`: Formatting, missing semi-colons (no code logic changes).
- `refactor`: A code change that neither fixes a bug nor adds a feature.
- `test`: Adding missing tests or correcting existing tests.
- `chore`: Changes to the build process or auxiliary tools and libraries.

**Examples:**
```text
// ✅ Good Commits
feat(auth): implement Google Sign In
fix(cart): prevent crash on null product image
refactor(ui): extract AppButton into shared widgets
chore: bump dio version to 5.4.0

// ❌ Bad Commits
fixed bug
wip
updated stuff
asdfasdf
```

---

## 3. Handling Flutter Specific Files

### `.gitignore`
Always use the standard Flutter `.gitignore`. Ensure these rules are followed:

**Do NOT commit:**
- `/build/` (Generated binaries)
- `.dart_tool/` (Local SDK tools)
- `macos/Flutter/ephemeral/` (Generated macOS bridging files)
- `.env` or files containing API keys/secrets

**DO commit:**
- `pubspec.lock` (Ensures the whole team uses the exact same package versions).
- Generated Dart code (`*.g.dart`, `*.freezed.dart`). If you don't, CI/CD has to run the generator which slows down builds and can cause discrepancies.
- `ios/Podfile.lock` (Ensures the team uses the same native iOS dependencies).

---

## 4. Resolving Conflicts in Generated Files

Merge conflicts in `pubspec.lock` or `*.g.dart` files are common and annoying to fix manually.

**Do NOT fix them manually.**

1. Accept either side (Current or Incoming).
2. For `pubspec.lock`: Run `flutter pub get`. It will regenerate a correct, merged lockfile.
3. For `*.g.dart`: Run `dart run build_runner build --delete-conflicting-outputs`. It will regenerate the files based on the merged Dart source code.

---

## 5. Pull Requests (PRs)

When opening a PR, adhere to the "Single Responsibility" rule. A PR should do ONE thing.

- Do not mix a massive refactoring of the Auth layer with a small UI fix on the Settings screen. Open two PRs.
- Keep PRs small (under 400 lines of code changes if possible). Huge PRs get rubber-stamped, allowing bugs to slip through.

---

## Anti-Patterns

❌ **Commit message: "fix"** — Useless for anyone reading the history a month later. Use `fix(scope): what was fixed`.
❌ **Committing `.env` files** — Never commit secrets. Use `--dart-define` or a `.env` file that is explicitly listed in `.gitignore`.
❌ **Not committing `pubspec.lock`** — This causes the "It works on my machine" problem. Developer A gets version `1.0.1` and Developer B gets `1.0.5` because they ran `pub get` on different days. Commit the lockfile.
❌ **Massive "WIP" commits** — Break work into logical, atomic commits. If you must use WIP (Work In Progress), squash the commits before merging.

---

## Implementation Checklist

- [ ] Branch is named using `type/description` convention.
- [ ] Commit messages follow the `type(scope): summary` Conventional Commits format.
- [ ] `pubspec.lock` and `Podfile.lock` are tracked in Git.
- [ ] Secrets and local build folders are excluded via `.gitignore`.
- [ ] PRs are scoped to a single feature or fix.

---

## References

- [Conventional Commits](https://www.conventionalcommits.org/en/v1.0.0/)
- [Flutter Official .gitignore](https://github.com/flutter/flutter/blob/master/.gitignore)
