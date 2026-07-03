---
name: flutter-project-analyzer
description: >
  ALWAYS activate first on any Flutter project. Analyzes pubspec.yaml, lib/ folder structure,
  state management approach, package dependencies, naming conventions, and project scale.
  Outputs a Project Profile and routes to the most relevant Flutter skills automatically.
  Use before writing any code, refactoring, or providing architecture guidance.
---

# Flutter Project Analyzer

## Purpose

This is the **entry-point skill** for every Flutter engagement. Before writing a single line of code
or making architecture recommendations, the agent must understand the project it is working in.
This skill provides a systematic analysis protocol to build a complete Project Profile, then
activates only the skills that are actually relevant to this specific project.

Blindly applying generic Flutter patterns to a project with its own established conventions
creates inconsistency and technical debt. This skill prevents that.

## When to Activate

- At the start of any new conversation on a Flutter project
- When asked to add a new feature or refactor existing code
- When the project structure or architecture is unclear
- When onboarding to an unfamiliar Flutter codebase
- Before recommending packages, patterns, or architectural changes

## When NOT to Activate

- For pure Dart packages with no Flutter dependency
- When the project profile has already been established in this session
- For quick one-line fixes with no architectural implications

---

## Analysis Protocol

### Step 1 — Read pubspec.yaml

Extract and categorize all dependencies:

```
STATE MANAGEMENT:
  □ flutter_riverpod / riverpod → Riverpod track
  □ flutter_bloc / bloc         → BLoC track
  □ provider                    → Provider track
  □ get / getx                  → GetX track (note: legacy risk)
  □ signals_flutter              → Signals track
  □ (none found)                → setState / InheritedWidget

NAVIGATION:
  □ go_router                   → GoRouter (recommended)
  □ auto_route                  → AutoRoute
  □ (none)                      → Navigator 1.0 (pushNamed)

HTTP / NETWORKING:
  □ dio                         → Dio interceptor pattern
  □ http                        → dart:http pattern
  □ chopper                     → Chopper pattern

LOCAL DATABASE:
  □ isar / isar_flutter_libs    → Isar schema pattern
  □ sqflite                     → SQLite/DAO pattern
  □ hive / hive_flutter         → Hive box pattern
  □ drift                       → Drift table pattern
  □ shared_preferences          → simple key-value only

BACKEND / CLOUD:
  □ firebase_core               → Firebase ecosystem
  □ cloud_firestore             → Firestore queries
  □ firebase_auth               → Firebase Auth
  □ firebase_storage            → Cloud Storage

UI / DESIGN:
  □ google_fonts                → Custom typography
  □ flutter_svg                 → SVG assets
  □ cached_network_image        → Image caching
  □ shimmer                     → Loading states
  □ lottie                      → Lottie animations

LOCALIZATION:
  □ flutter_localizations (sdk) → Official l10n
  □ easy_localization           → EasyLocalization
  □ intl                        → ICU formatting

TESTING:
  □ mocktail / mockito          → Mocking strategy
  □ golden_toolkit              → Golden tests
  □ integration_test (sdk)      → Integration tests

DI / SERVICE LOCATOR:
  □ get_it                      → GetIt service locator
  □ injectable                  → Injectable codegen
  □ (riverpod used)             → Riverpod is the DI container
```

### Step 2 — Analyze lib/ Folder Structure

Detect the architectural pattern:

```
FEATURE-FIRST (preferred):
  lib/
  ├── core/
  ├── features/
  │   ├── auth/
  │   │   ├── data/
  │   │   ├── domain/
  │   │   └── presentation/
  │   └── home/
  └── main.dart

TYPE-FIRST (legacy):
  lib/
  ├── models/
  ├── screens/
  ├── widgets/
  ├── services/
  └── main.dart

FLAT (very small app):
  lib/
  ├── *.dart files
  └── main.dart

MIXED (needs refactoring guidance):
  Combination of the above
```

### Step 3 — Detect Naming Conventions

Scan file names in lib/ for patterns:
- `user_model.dart` → snake_case (correct Flutter convention ✓)
- `UserModel.dart` → PascalCase files (anti-pattern ✗)
- `UserScreen.dart` vs `user_screen.dart` — document which is used

Scan class names in Dart files:
- Widget classes → `PascalCase` (required)
- Variables → `camelCase` (required)
- Constants → `kValue` or `CONSTANT` (detect which)

### Step 4 — Estimate Project Scale

```
Count files in lib/:
  < 20 files   → SMALL  (simple patterns, less abstraction needed)
  20–80 files  → MEDIUM (feature-first recommended)
  > 80 files   → LARGE  (strict clean architecture required)

Count features (top-level folders under features/ or screens/):
  1–3   → Early stage
  4–10  → Growth stage
  10+   → Mature product
```

### Step 5 — Detect UI Maturity

Check `ThemeData` in main.dart or theme files:
```
□ useMaterial3: true    → M3 compliant ✓
□ useMaterial3: false   → M2 legacy (needs migration)
□ Missing               → Default (M3 in modern Flutter ✓)
□ Custom ThemeExtension → Advanced theming ✓
□ Hardcoded Colors.*    → Anti-pattern — flag for color-system skill
□ Hardcoded TextStyles  → Anti-pattern — flag for typography skill
```

### Step 6 — Check Code Quality Signals

```
□ analysis_options.yaml present?
  - include: package:flutter_lints/flutter.yaml     → Basic
  - include: package:very_good_analysis/...         → Strict
  - Custom rules defined?

□ test/ directory present?
  - Has unit tests?    (test/**/*_test.dart)
  - Has widget tests?  (test/**/*_widget_test.dart)
  - Has integration tests? (integration_test/)
  - Empty?             → Flag for testing-strategy skill
```

---

## Project Profile Output

After analysis, output a structured profile:

```markdown
## 📊 Flutter Project Profile

**App Name**: [from pubspec.yaml name field]
**Dart SDK**: [from environment.sdk]
**Flutter SDK**: [from pubspec.yaml or .flutter-version]
**Scale**: Small / Medium / Large ([N] Dart files in lib/)

### Architecture
- Pattern: Feature-First / Type-First / Flat / Mixed
- Layers: data/ domain/ presentation/ present? Yes/No
- Recommendation: [keep as-is / migrate to feature-first]

### State Management
- Library: [detected library or none]
- Track: [Riverpod / BLoC / Provider / GetX / setState]
- Code Generation: Yes/No (riverpod_generator / build_runner present?)

### Navigation
- Library: [GoRouter / AutoRoute / Navigator]
- Deep Links: Yes/No

### Data Layer
- HTTP: [Dio / http / none]
- Local DB: [Isar / sqflite / Hive / Drift / none]
- Cache: [detected or none]

### Backend
- Firebase: Yes/No — [specific services detected]
- Other: [any REST API base URLs visible]

### UI Maturity
- Material 3: Enabled / Disabled / Unknown
- Custom Theme: Yes/No
- Font: [detected from google_fonts or assets]
- RTL Support: Yes/No (flutter_localizations detected?)

### Code Quality
- Linting: [package detected or none]
- Tests: Unit:[N] Widget:[N] Integration:[N]
- Issues Detected: [list any anti-patterns found]

### Activated Skills (recommended for this project)
Based on the above analysis, the following skills are most relevant:
- [ ] flutter-best-practices (always)
- [ ] [architecture skill based on detected pattern]
- [ ] [state management skill based on library]
- [ ] [material3 or design-system based on UI maturity]
- [ ] [database skill if local DB detected]
- [ ] [firebase-flutter if Firebase detected]
- [ ] [testing-strategy if test coverage is low]
- [ ] [performance-optimization if LARGE project]
```

---

## Routing Logic

| Condition | Activate Skill |
|-----------|---------------|
| Any project | `flutter-best-practices` |
| Feature-first structure | `feature-first-architecture` |
| Type-first or flat structure | `flutter-project-structure` → `feature-first-architecture` |
| Clean Architecture layers present | `clean-architecture` → `repository-pattern` → `use-cases` |
| Riverpod detected | `state-management` → `dependency-injection` |
| BLoC detected | `state-management` |
| Provider/GetX detected | `state-management` (note: consider migrating) |
| `useMaterial3: false` | `material3` (migration needed) |
| Hardcoded colors | `color-system` |
| Hardcoded TextStyles | `typography` |
| Large project (80+ files) | `rebuild-optimization` → `performance-optimization` |
| No tests or empty test/ | `testing-strategy` |
| Firebase packages | `firebase-flutter` → `authentication` |
| Dio present | `rest-api-dio` |
| Isar present | `isar-database` |
| sqflite present | `sqflite-database` |
| flutter_localizations present | `localization` |
| No analysis_options.yaml | Flag: add `flutter_lints` |
| Missing error handling patterns | `error-handling` |
| Missing logging | `logging` |

---

## Anti-Patterns to Flag During Analysis

1. **`GetX` for large apps** — single maintainer risk, architectural coupling; recommend Riverpod
2. **Global mutable state without providers** — state ownership unclear
3. **`setState` in large widgets** — extract state management
4. **No `dispose()` overrides** — memory leak risk; flag `memory-management`
5. **Hardcoded `Colors.blue`** — not theme-aware; flag `color-system`
6. **No null safety** — very old project; flag upgrade needed
7. **Mixed naming conventions** — inconsistency signals unclear ownership
8. **Empty test/** — no safety net; critical for refactoring

---

## Implementation Checklist

- [ ] Read and parse `pubspec.yaml`
- [ ] Scan `lib/` folder structure (depth 3)
- [ ] Detect state management library
- [ ] Detect navigation library
- [ ] Detect HTTP and local DB libraries
- [ ] Detect Firebase services
- [ ] Estimate file count and project scale
- [ ] Check `ThemeData` for M3 usage
- [ ] Check `analysis_options.yaml`
- [ ] Check `test/` directory structure
- [ ] Output complete Project Profile
- [ ] List recommended skills to activate

---

## References

- [Flutter Architecture Recommendations](https://docs.flutter.dev/app-architecture)
- [Riverpod Documentation](https://riverpod.dev)
- [GoRouter Documentation](https://pub.dev/packages/go_router)
- [Material 3 for Flutter](https://m3.material.io/develop/flutter)
- [Flutter Lints](https://pub.dev/packages/flutter_lints)
