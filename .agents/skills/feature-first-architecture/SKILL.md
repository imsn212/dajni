---
name: feature-first-architecture
description: >
  Organize Flutter code by business feature, not by file type. Each feature owns its data,
  domain, and presentation layers independently. Use when structuring a new project, adding
  a new feature, or migrating a type-first codebase to a scalable architecture.
---

# Feature-First Architecture

## Purpose

Feature-First (also called Vertical Slice Architecture) organizes code by **what it does**
rather than **what type of file it is**. Every feature is a self-contained module with its own
data, domain, and presentation layers. This dramatically reduces cognitive load, improves team
scalability, and makes features safe to add, modify, or delete without touching unrelated code.

## When to Activate

- Designing the structure of a new Flutter project
- Adding a new major feature to an existing app
- Migrating from a type-first structure (`/models`, `/screens`, `/services`)
- When multiple developers are working on different features simultaneously
- When a feature needs to be extracted into a separate package

## When NOT to Activate

- Very small apps with 1–3 screens (flat structure is acceptable)
- When you're only adding a small widget to an existing screen

---

## The Mental Model

```
TYPE-FIRST (avoid)               FEATURE-FIRST (recommended)
─────────────────               ──────────────────────────
lib/                            lib/
├── models/                     ├── features/
│   ├── user.dart               │   ├── auth/
│   ├── product.dart            │   │   ├── data/
│   └── order.dart              │   │   ├── domain/
├── screens/                    │   │   └── presentation/
│   ├── login_screen.dart       │   ├── products/
│   ├── home_screen.dart        │   │   ├── data/
│   └── profile_screen.dart     │   │   ├── domain/
├── services/                   │   │   └── presentation/
│   ├── auth_service.dart       │   └── orders/
│   └── api_service.dart        │       ├── data/
└── widgets/                    │       ├── domain/
    └── ...                     │       └── presentation/
                                ├── core/
                                └── shared/
```

---

## Layers Inside Each Feature

### Domain Layer (innermost — no dependencies)

Pure Dart. No Flutter. No JSON. No external packages.

```
auth/domain/
├── entities/
│   └── user.dart              # Core business object
├── repositories/
│   └── auth_repository.dart   # Abstract interface
└── usecases/
    ├── login_usecase.dart
    ├── logout_usecase.dart
    └── get_current_user_usecase.dart
```

```dart
// auth/domain/entities/user.dart
// ✅ Pure Dart — no imports from Flutter or JSON packages
class User {
  const User({
    required this.id,
    required this.email,
    required this.displayName,
  });

  final String id;
  final String email;
  final String displayName;
}
```

```dart
// auth/domain/repositories/auth_repository.dart
// ✅ Abstract interface — domain defines the contract
abstract class AuthRepository {
  Future<User> login({required String email, required String password});
  Future<void> logout();
  Stream<User?> get authStateChanges;
}
```

### Data Layer (implements domain contracts)

```
auth/data/
├── datasources/
│   ├── auth_local_datasource.dart    # SharedPreferences, Isar, etc.
│   └── auth_remote_datasource.dart   # Firebase Auth, REST API, etc.
├── models/
│   └── user_model.dart               # JSON-serializable version of User
└── repositories/
    └── auth_repository_impl.dart     # Implements AuthRepository
```

```dart
// auth/data/models/user_model.dart
// ✅ Data model — handles JSON serialization
class UserModel extends User {
  const UserModel({
    required super.id,
    required super.email,
    required super.displayName,
    this.photoUrl,
  });

  final String? photoUrl;

  factory UserModel.fromJson(Map<String, dynamic> json) => UserModel(
    id: json['id'] as String,
    email: json['email'] as String,
    displayName: json['displayName'] as String,
    photoUrl: json['photoUrl'] as String?,
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'email': email,
    'displayName': displayName,
    'photoUrl': photoUrl,
  };
}
```

### Presentation Layer (UI + state)

```
auth/presentation/
├── pages/
│   ├── login_page.dart
│   └── register_page.dart
├── widgets/
│   ├── login_form.dart
│   └── auth_error_banner.dart
└── providers/               # or bloc/ for BLoC projects
    ├── auth_provider.dart
    └── login_form_provider.dart
```

---

## Dependency Rule (Critical)

```
Presentation ──depends on──► Domain ◄──depends on── Data
                              ▲
                              │
                      (never the reverse)
```

```dart
// ✅ Presentation imports domain (via use case or provider)
import 'package:myapp/features/auth/domain/usecases/login_usecase.dart';

// ❌ Domain must NEVER import presentation or data
// In auth/domain/entities/user.dart:
import 'package:myapp/features/auth/data/models/user_model.dart'; // FORBIDDEN
```

---

## Cross-Feature Communication

Features should NOT directly import each other. Instead:

**Option 1 — Shared domain entity via `shared/` or `core/`:**
```dart
// core/entities/user_summary.dart — minimal cross-feature user representation
class UserSummary { final String id; final String name; }
```

**Option 2 — Event bus or global provider:**
```dart
// A global Riverpod provider that features can watch
@riverpod
User? currentUser(Ref ref) => ref.watch(authProvider).valueOrNull?.user;
```

**Option 3 — Route parameters via GoRouter:**
```dart
// Pass data through navigation — features stay decoupled
context.go('/product/${product.id}');
```

---

## Feature Registration Pattern

Each feature registers its providers and routes in one place:

```dart
// features/auth/auth_feature.dart — feature entry point
class AuthFeature {
  static List<RouteBase> get routes => [
    GoRoute(path: '/login', builder: (_, __) => const LoginPage()),
    GoRoute(path: '/register', builder: (_, __) => const RegisterPage()),
  ];

  // Override providers for testing
  static List<Override> testOverrides(AuthRepository mockRepo) => [
    authRepositoryProvider.overrideWithValue(mockRepo),
  ];
}
```

---

## Migration: Type-First → Feature-First

**Step 1**: Create `features/` folder
**Step 2**: Pick the largest/most complex feature and create its folder
**Step 3**: Move related screens, models, and services into the feature's layers
**Step 4**: Fix imports (create aliases if needed)
**Step 5**: Repeat for next feature
**Step 6**: Move genuinely shared code to `core/` or `shared/`

Do this incrementally — never try to migrate the entire codebase at once.

---

## Anti-Patterns

❌ **`features/auth/auth_model.dart`** — models should be in `data/models/`, not feature root
❌ **Domain importing Flutter** — breaks the dependency rule; domain is pure Dart
❌ **Shared state between features via global variables** — use providers or route params
❌ **One giant `features/common/` with everything** — defeats the purpose of feature-first
❌ **Deep nesting beyond 4 levels** — if you go deeper, the feature needs to be split

---

## Implementation Checklist

- [ ] `features/` directory created at `lib/features/`
- [ ] Each feature has `data/`, `domain/`, `presentation/` sub-folders
- [ ] Domain layer contains zero Flutter or JSON package imports
- [ ] Data layer implements domain repository interfaces
- [ ] Presentation layer only imports domain (via use cases or providers)
- [ ] No direct imports between feature directories
- [ ] `core/` for cross-cutting concerns (theme, routing, network)
- [ ] `shared/` for reusable UI widgets used by ≥2 features
- [ ] Routes registered centrally in `core/router/`

---

## References

- [Flutter Official Architecture Guide](https://docs.flutter.dev/app-architecture)
- [Flutter Compass App Sample (Feature-First)](https://github.com/flutter/samples/tree/main/compass_app)
- [Very Good CLI Project Template](https://github.com/VeryGoodOpenSource/very_good_cli)
- [Reso Coder Clean Architecture Flutter](https://resocoder.com/flutter-clean-architecture-tdd/)
