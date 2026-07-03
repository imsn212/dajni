---
name: code-generation
description: >
  Manage build_runner and code generation in Flutter. Covers freezed, json_serializable,
  riverpod_generator, optimizing build times, and resolving generation conflicts. Use
  when writing models or providers that require boilerplate generation.
---

# Code Generation (build_runner)

## Purpose

Dart does not support runtime reflection (for performance reasons), which means JSON parsing,
immutable state classes, and dependency injection graphs require manual boilerplate. Code
generation writes this boilerplate for you safely and quickly. This skill covers how to use
`build_runner` efficiently without crippling your workflow.

## When to Activate

- Creating a new Data Model (`UserModel`) that needs JSON parsing (`json_serializable`)
- Creating immutable state objects or unions (`freezed`)
- Creating Riverpod providers using annotations (`@riverpod`)
- Creating database schemas (`isar`, `floor`)

## When NOT to Activate

- Writing simple domain entities that don't need JSON mapping
- When the generated code is throwing syntax errors (fix your Dart code first, then run the generator)

---

## 1. Setup

Code generation requires `build_runner` as a development dependency.

```yaml
dev_dependencies:
  build_runner: ^2.4.8
  # Add generators as needed:
  freezed: ^2.4.1
  json_serializable: ^6.7.1
  riverpod_generator: ^2.3.9
```

---

## 2. Running the Generator

**One-time build:**
Generates the files once and stops. Use this in CI/CD or before committing.
```bash
dart run build_runner build --delete-conflicting-outputs
```
*(Note: Always use `--delete-conflicting-outputs` to prevent errors from stale, previously generated files).*

**Watch mode (Development):**
Keeps a background process running and automatically regenerates files when you save.
```bash
dart run build_runner watch --delete-conflicting-outputs
```

---

## 3. Writing Code for Generators (The "part" directive)

Code generators create a secondary file that must be linked to your primary file using `part`.

```dart
// user_model.dart
import 'package:freezed_annotation/freezed_annotation.dart';

// 1. Declare the parts BEFORE running the generator.
// You will see a red error line here. This is normal. Ignore it.
part 'user_model.freezed.dart';
part 'user_model.g.dart'; // .g.dart is for JSON/Riverpod

@freezed
class UserModel with _$UserModel {
  const factory UserModel({
    required String id,
    required String name,
  }) = _UserModel;

  factory UserModel.fromJson(Map<String, dynamic> json) => _$UserModelFromJson(json);
}
// 2. Now run: dart run build_runner build
// The red errors will disappear.
```

---

## 4. Optimizing Build Times (`build.yaml`)

As your project grows, `build_runner` can become incredibly slow (taking minutes to run) because it parses every file in the `lib/` directory.

Optimize this by telling the builder exactly where to look using a `build.yaml` file in the project root.

```yaml
# build.yaml
targets:
  $default:
    builders:
      # Tell freezed to only run on files in data/models
      freezed:
        generate_for:
          - lib/**/data/models/*.dart
          
      # Tell json_serializable to only run on models
      source_gen|combining_builder:
        generate_for:
          - lib/**/data/models/*.dart
          
      # Tell Riverpod to only run on provider files
      riverpod_generator:
        generate_for:
          - lib/**/presentation/providers/*.dart
```

---

## 5. Troubleshooting Generator Errors

**"Conflicting outputs" Error:**
You renamed a variable or class, and the old generated file is clashing with the new one.
*Fix:* Run with `--delete-conflicting-outputs`.

**"AssetNotFound" or Silent Failure:**
You forgot to add the `part 'file_name.g.dart';` directive, or you misspelled it. The generator only runs if the `part` directive exists and perfectly matches the file name.

**Syntax Error in Generated Code:**
The generator blindly followed your annotations. If the generated code has errors, it means your annotations or field types in the primary file are incorrect (e.g., trying to parse a complex nested object without writing a custom JsonConverter). Fix your source file and run again.

---

## Anti-Patterns

❌ **Committing generated files?** — **YES**, you *should* commit generated files (`*.g.dart`, `*.freezed.dart`) to Git. If you don't, anyone pulling the repo (including your CI/CD server) must run `build_runner` before the code even compiles.
❌ **Modifying generated files** — Never manually edit a `.g.dart` file. Your changes will be overwritten the next time the generator runs.
❌ **Running `build` without `--delete-conflicting-outputs`** — It leads to phantom errors that waste hours of debugging time.

---

## Implementation Checklist

- [ ] `build_runner` is installed in `dev_dependencies`.
- [ ] Source files contain the exact `part 'filename.g.dart';` directive before running the builder.
- [ ] `dart run build_runner watch --delete-conflicting-outputs` is used during active development.
- [ ] `build.yaml` is configured to restrict generators to specific directories in large projects.
- [ ] Generated files are excluded from analysis in `analysis_options.yaml`.

---

## References

- [Freezed Package](https://pub.dev/packages/freezed)
- [JSON Serializable](https://pub.dev/packages/json_serializable)
- [Riverpod Generator](https://riverpod.dev/docs/concepts/about_code_generation)
