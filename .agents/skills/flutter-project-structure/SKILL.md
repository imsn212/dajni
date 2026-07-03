---
name: flutter-project-structure
description: >
  Define and enforce a scalable Flutter project folder structure. Use when starting a new project,
  reorganizing an existing one, or deciding where to place new files. Covers file naming,
  barrel exports, core utilities organization, and separation of concerns.
---

# Flutter Project Structure

## Purpose

A consistent, predictable folder structure is the foundation of a maintainable Flutter codebase.
This skill defines the canonical project layout, file naming rules, and organizational conventions
that allow teams to navigate any feature quickly and add new code in the right place every time.

## When to Activate

- Starting a new Flutter project
- Refactoring a flat or type-first structure into feature-first
- Deciding where to place a new file (screen, widget, model, service)
- Onboarding a new developer who needs to understand the project layout

## When NOT to Activate

- Tiny prototypes or demo apps with ≤5 screens (flat structure is fine)
- Established projects where changing structure would cause massive disruption without benefit

---

## The Canonical Structure

```
lib/
├── core/                          # Shared across all features
│   ├── constants/
│   │   ├── app_constants.dart     # Timeout, pagination sizes, etc.
│   │   └── asset_paths.dart       # 'assets/images/logo.png'
│   ├── errors/
│   │   ├── app_exception.dart     # Base exception class
│   │   └── failure.dart           # Failure sealed class
│   ├── extensions/
│   │   ├── context_extensions.dart  # context.colors, context.textTheme
│   │   ├── string_extensions.dart
│   │   └── date_extensions.dart
│   ├── network/
│   │   ├── api_client.dart        # Dio instance + interceptors
│   │   └── endpoints.dart         # All API endpoints as constants
│   ├── router/
│   │   ├── app_router.dart        # GoRouter configuration
│   │   └── routes.dart            # Route name constants
│   ├── theme/
│   │   ├── app_theme.dart         # ThemeData light + dark
│   │   ├── app_colors.dart        # Semantic color tokens
│   │   ├── app_text_styles.dart   # TextTheme definitions
│   │   └── app_spacing.dart       # Spacing constants (4dp grid)
│   └── utils/
│       ├── validators.dart        # Form validation functions
│       └── formatters.dart        # Date, currency, number formatters
│
├── features/                      # One folder per business feature
│   ├── auth/
│   │   ├── data/
│   │   │   ├── datasources/
│   │   │   │   ├── auth_local_datasource.dart
│   │   │   │   └── auth_remote_datasource.dart
│   │   │   ├── models/
│   │   │   │   └── user_model.dart          # JSON serializable
│   │   │   └── repositories/
│   │   │       └── auth_repository_impl.dart
│   │   ├── domain/
│   │   │   ├── entities/
│   │   │   │   └── user.dart                # Pure Dart, no JSON
│   │   │   ├── repositories/
│   │   │   │   └── auth_repository.dart     # Abstract interface
│   │   │   └── usecases/
│   │   │       ├── login_usecase.dart
│   │   │       └── logout_usecase.dart
│   │   └── presentation/
│   │       ├── pages/
│   │       │   ├── login_page.dart
│   │       │   └── register_page.dart
│   │       ├── widgets/
│   │       │   ├── login_form.dart
│   │       │   └── social_auth_buttons.dart
│   │       └── providers/                   # or bloc/ or viewmodels/
│   │           └── auth_provider.dart
│   │
│   ├── home/
│   │   ├── data/
│   │   ├── domain/
│   │   └── presentation/
│   │
│   └── profile/
│       ├── data/
│       ├── domain/
│       └── presentation/
│
├── shared/                        # Shared UI components (not feature-specific)
│   ├── widgets/
│   │   ├── app_button.dart
│   │   ├── app_text_field.dart
│   │   ├── loading_indicator.dart
│   │   └── error_view.dart
│   └── models/
│       └── pagination.dart        # Shared data models
│
└── main.dart                      # App entry point — minimal, just bootstrapping
```

---

## File Naming Rules

| Type | Pattern | Example |
|------|---------|---------|
| Pages/Screens | `{name}_page.dart` | `login_page.dart` |
| Widgets | `{name}_widget.dart` or `{name}.dart` | `user_card.dart` |
| Models (JSON) | `{name}_model.dart` | `user_model.dart` |
| Entities (Domain) | `{name}.dart` | `user.dart` |
| Repositories (impl) | `{name}_repository_impl.dart` | `auth_repository_impl.dart` |
| Repositories (abstract) | `{name}_repository.dart` | `auth_repository.dart` |
| Use Cases | `{verb}_{noun}_usecase.dart` | `login_usecase.dart` |
| Providers | `{name}_provider.dart` | `auth_provider.dart` |
| BLoC | `{name}_bloc.dart`, `{name}_event.dart`, `{name}_state.dart` |
| Services | `{name}_service.dart` | `analytics_service.dart` |
| Extensions | `{type}_extensions.dart` | `string_extensions.dart` |

---

## Barrel Files (index.dart)

Use sparingly — only at feature boundaries:

```dart
// features/auth/auth.dart — barrel for the auth feature
export 'domain/entities/user.dart';
export 'domain/repositories/auth_repository.dart';
export 'presentation/pages/login_page.dart';
// Do NOT export internal implementation details
```

```dart
// ✅ Import feature via barrel
import 'package:myapp/features/auth/auth.dart';

// ❌ Don't barrel every folder — causes circular imports
```

---

## main.dart — Keep it Minimal

```dart
// ✅ main.dart should ONLY: initialize services + run the app
void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await _initializeServices();
  runApp(
    ProviderScope( // or BlocProvider if using BLoC
      child: const MyApp(),
    ),
  );
}

Future<void> _initializeServices() async {
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  // other initializations...
}
```

---

## core/ vs shared/ vs features/

| Location | Purpose | Rule |
|----------|---------|------|
| `core/` | Framework-level utilities, theme, routing, networking | No Flutter UI widgets. Pure config and utilities. |
| `shared/` | Reusable UI widgets used by ≥2 features | No business logic. No feature-specific state. |
| `features/` | Feature-specific code | Do not import other features directly. |

---

## Anti-Patterns

❌ **`lib/screens/` folder** — mixes all screens regardless of feature (type-first anti-pattern)
❌ **`lib/models/` folder** — models should live in their feature's `data/models/`
❌ **Importing between features** — creates tight coupling; use shared/ or core/ as the bridge
❌ **Business logic in `main.dart`** — keep main.dart to ≤30 lines
❌ **Widgets in `lib/` root** — everything except `main.dart` should be in a sub-folder
❌ **`utils.dart` mega-file** — split into specific extension/util files

---

## Implementation Checklist

- [ ] `core/` folder contains theme, routing, network, constants, utils
- [ ] Each feature has `data/`, `domain/`, `presentation/` sub-folders
- [ ] `shared/` contains only reusable, stateless UI components
- [ ] `main.dart` is ≤30 lines and contains only initialization
- [ ] All files follow `snake_case.dart` naming
- [ ] No cross-feature imports (features are isolated)
- [ ] Barrel files exist only at feature boundaries (not in every folder)

---

## Common Mistakes

1. **Putting `api_client.dart` inside a feature folder** — it's core infrastructure, belongs in `core/network/`
2. **Domain entities importing JSON packages** — domain must be pure Dart; JSON belongs in data layer
3. **Creating a `helpers/` folder** — too vague; use `utils/`, `extensions/`, or `formatters/` instead
4. **One screen per file but no widget extraction** — split into page + sub-widgets

---

## References

- [Flutter App Architecture Guide](https://docs.flutter.dev/app-architecture)
- [Very Good Ventures Flutter Structure](https://github.com/VeryGoodOpenSource/very_good_cli)
- [Flutter Team Architecture Sample](https://github.com/flutter/samples/tree/main/compass_app)
