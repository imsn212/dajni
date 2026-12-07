---
name: linting
description: >
  Configure and respect Dart/Flutter linting. Use when editing analysis_options.yaml,
  fixing analyzer warnings, generating new code, or reviewing style. Prefer the project's
  existing lint baseline before proposing stricter packages.
---

# Linting

## Purpose

Keep code consistent and catch bugs early. Do not make linting a surprise migration: inspect
the existing `analysis_options.yaml` before changing rules.

## Workflow

1. Read `analysis_options.yaml`.
2. Detect whether the project uses `flutter_lints`, `very_good_analysis`, or custom rules.
3. Generate code that already satisfies the current rules.
4. Run `flutter analyze` when practical.
5. Only tighten rules if the user asks or the change is small and clearly justified.

## Code Generation Rules

- Prefer `const` constructors and widgets when possible.
- Prefer `final` for locals and fields that do not change.
- Keep imports sorted and remove unused imports.
- Avoid `print`; use the project's logging/debug pattern.
- Do not commit changes to generated files manually unless they were regenerated.
- Keep generated files excluded from analyzer where appropriate:

```yaml
analyzer:
  exclude:
    - "**/*.g.dart"
    - "**/*.freezed.dart"
    - "**/*.mocks.dart"
```

## Handling Strict Lints

If a lint must be suppressed, suppress it locally and explain why in the smallest possible
scope.

```dart
// ignore: avoid_dynamic_calls
final value = dynamicPayload['value'];
```

## Checklist For AI

- [ ] Did you inspect the current lint configuration first?
- [ ] Does new code avoid analyzer warnings?
- [ ] Are imports clean and unused code removed?
- [ ] Are suppressions local and justified?
- [ ] Did you avoid upgrading the lint package unless requested?
