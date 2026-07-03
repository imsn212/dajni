---
name: dependency-management
description: >
  Manage packages and dependencies in pubspec.yaml. Covers semantic versioning (caret syntax),
  dev_dependencies vs dependencies, overriding packages, and managing package sprawl. Use
  when adding, upgrading, or auditing packages in a Flutter project.
---

# Dependency Management

## Purpose

The `pubspec.yaml` file is the heart of a Flutter project. Poor dependency management leads
to "Dependency Hell"—where conflicting package versions prevent the app from compiling, or
an outdated, abandoned package breaks the app on a new OS release. This skill ensures packages
are added safely, updated responsibly, and kept to an absolute minimum.

## When to Activate

- Adding a new package to `pubspec.yaml`
- Upgrading Flutter or Dart versions
- Resolving a version conflict error during `flutter pub get`
- Auditing the project to remove unused or abandoned packages

## When NOT to Activate

- When simply importing a dart file from within your own project `lib/` directory

---

## 1. The pubspec.yaml Structure

```yaml
name: my_app
description: "A new Flutter project."
version: 1.0.0+1
environment:
  sdk: '>=3.3.0 <4.0.0' # Always specify the required Dart version

dependencies:
  flutter:
    sdk: flutter
  # Production dependencies (compiled into the app)
  flutter_riverpod: ^2.4.9
  dio: ^5.4.0

dev_dependencies:
  flutter_test:
    sdk: flutter
  # Development tools (NOT compiled into the app)
  build_runner: ^2.4.8
  mocktail: ^1.0.2
  flutter_lints: ^3.0.1
```

---

## 2. Semantic Versioning and the Caret (^)

Dart uses Semantic Versioning: `MAJOR.MINOR.PATCH` (e.g., `2.4.9`).
- **Major:** Breaking changes.
- **Minor:** New features, backwards compatible.
- **Patch:** Bug fixes.

**The Caret (`^`) Syntax (Highly Recommended):**
`^2.4.9` means "Use the highest version that starts with `2.`, up to but not including `3.0.0`".
This allows your app to automatically get bug fixes (`2.4.10`) and new features (`2.5.0`) without breaking your code.

**Other Syntaxes:**
- `2.4.9` (No caret): Strict version lock. (Not recommended, causes resolution conflicts).
- `any`: Use any version. (Absolutely forbidden, extremely dangerous).

---

## 3. Adding and Upgrading Packages

**Adding:**
Instead of manually editing `pubspec.yaml`, use the CLI. It automatically finds the latest compatible version.
```bash
flutter pub add dio
flutter pub add dev:build_runner # Adds to dev_dependencies
```

**Upgrading:**
Run this periodically to update packages within their caret constraints.
```bash
flutter pub upgrade
```

**Outdated Check:**
To see which packages have newer Major versions available (which require code changes).
```bash
flutter pub outdated
```

---

## 4. Resolving Conflicts (Dependency Overrides)

Sometimes, Package A requires `dio: ^5.0.0`, but Package B requires `dio: ^4.0.0`. `flutter pub get` will fail.

If you know that Package B actually works with Dio 5 (but the author hasn't updated the pubspec), you can force a version resolution.

```yaml
# Add this at the bottom of pubspec.yaml
dependency_overrides:
  dio: ^5.4.0
```
*Warning: Use this as a temporary fix. It may cause runtime crashes if the API actually broke.*

---

## 5. Dependency Diet (Preventing Sprawl)

Every package you add is a liability. You are trusting a stranger's code in your production app.

**Ask before adding a package:**
1. **Is it maintained?** Look at the "Published" date on pub.dev. If it hasn't been updated in 2 years, DO NOT use it.
2. **Do I really need it?** Do you need an entire `hexcolor` package just to convert `#FF0000` to a Color? No, just write a 3-line extension.
3. **Is it official or highly popular?** Prefer packages by `flutter.dev`, `firebase.dev`, or those with the "Flutter Favorite" badge.

---

## Anti-Patterns

❌ **Using `any` as a version** — Your build will break randomly when a package author pushes a breaking change.
❌ **Putting tools in `dependencies`** — `build_runner`, `mocktail`, and lints go in `dev_dependencies`. Otherwise, they bloat the final APK/IPA size.
❌ **Ignoring deprecated packages** — If pub.dev says a package is discontinued, remove it immediately. It will eventually break on a new iOS/Android version.

---

## Implementation Checklist

- [ ] All packages use the caret syntax (`^1.2.3`).
- [ ] CLI tools (`flutter pub add`) are used to ensure valid version resolution.
- [ ] Code generation and testing tools are strictly in `dev_dependencies`.
- [ ] `flutter pub outdated` is checked before major releases.
- [ ] The app does not rely on packages that haven't been updated in over 18 months.

---

## References

- [Dart Package Dependencies](https://dart.dev/tools/pub/dependencies)
- [Semantic Versioning](https://semver.org/)
- [pub.dev](https://pub.dev/)
