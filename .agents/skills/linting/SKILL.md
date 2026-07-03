---
name: linting
description: >
  Configure and enforce strict linting rules using very_good_analysis. Covers analysis_options.yaml 
  setup, fixing warnings, and treating lints as errors. Use when initializing a project or during code review.
---

# Strict Linting (Very Good Analysis)

## Purpose
Enforce the highest standard of Dart/Flutter code quality. The community standard for pedantic linting is `very_good_analysis` by Very Good Ventures, which enables >85% of available lint rules.

## 1. Setup & Configuration
Always prefer `very_good_analysis` over the default `flutter_lints`.

```yaml
# pubspec.yaml
dev_dependencies:
  very_good_analysis: ^6.0.0 # Or latest version
```

```yaml
# analysis_options.yaml
include: package:very_good_analysis/analysis_options.yaml

analyzer:
  exclude:
    - "**/*.g.dart"
    - "**/*.freezed.dart"
    - "**/*.mocks.dart"
```

## 2. Core Enforced Rules (AI Must Follow)
When generating code, you MUST adhere to these strict rules:
- **`prefer_const_constructors`**: Always use `const` for widgets and classes when possible.
- **`prefer_final_fields` / `prefer_final_locals`**: Variables that don't change must be `final`.
- **`public_member_api_docs`**: (If enabled) All public classes and methods must have dartdoc comments `///`.
- **`sort_constructors_first`**: Constructors must be the first method in a class.

## 3. Handling Exceptions
If a rule absolutely must be violated for a specific technical reason, suppress it locally rather than globally.

```dart
// ignore: cascade_invocations
final object = MyObject();
object.doSomething();
```

## Checklist for AI
- [ ] Is the code `const` correct?
- [ ] Are all variables `final` where applicable?
- [ ] Are constructors placed at the top of the class?
- [ ] Are generated files (`.g.dart`, `.freezed.dart`) excluded from analysis?
