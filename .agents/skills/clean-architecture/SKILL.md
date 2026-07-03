---
name: clean-architecture
description: >
  Apply Clean Architecture principles to Flutter — strict layer separation (domain, data, presentation), 
  the dependency rule, and inversion of control. Use when designing scalable Flutter apps, defining feature boundaries, or preventing architectural violations.
---

# Clean Architecture (Flutter)

## Purpose
Enforce strict separation of concerns using Clean Architecture. Based on the community consensus (ResoCoder, Andrea Bizzotto, VeryGoodVentures), this prevents tight coupling between UI, Business Logic, and Data sources.

## Core Rules

### 1. The Dependency Rule
Dependencies must point **INWARD** toward the Domain layer.
- `presentation` -> depends on -> `domain`
- `data` -> depends on -> `domain`
- `domain` -> depends on -> **NOTHING** (Pure Dart).

### 2. Layer Definitions (Feature-First)
Inside each feature (e.g., `lib/features/auth/`), structure as follows:

#### Domain Layer (`domain/`)
The absolute core. Must not contain Flutter framework imports (`package:flutter/material.dart` ❌).
- **Entities:** Pure Dart classes (using `freezed` or plain classes) representing the business objects.
- **Repository Interfaces:** Abstract classes defining the contract for data access.
- **Use Cases:** (Optional but recommended) Classes encapsulating a single business action.

#### Data Layer (`data/`)
The implementation details.
- **Models / DTOs:** Classes extending Entities or separate classes with `fromJson`/`toJson` logic (using `json_serializable`).
- **Repositories (Impl):** Concrete implementations of the interfaces defined in Domain.
- **Data Sources:** Remote (API via Dio) and Local (Isar/SharedPrefs) handlers.

#### Presentation Layer (`presentation/`)
The UI and State.
- **Widgets / Screens:** Pure UI. No business logic.
- **State Controllers (Notifiers):** Riverpod `Notifier` or BLoC classes managing state.

### 3. Error Handling (The `Either` Pattern)
Do not throw exceptions directly to the UI. Use functional error handling (e.g., `fpdart`'s `Either`) at the repository boundary.

```dart
// domain/repositories/auth_repository.dart
abstract class AuthRepository {
  Future<Either<Failure, UserEntity>> login(String email, String password);
}
```

### 4. Dependency Injection (Inversion of Control)
Never instantiate Repositories directly in the UI. 
- The UI asks for a Use Case or Controller.
- The Controller asks for a Repository Interface.
- The DI container (Riverpod Provider) provides the concrete Data layer Repository.

### Architecture Violation Checklist (For AI)
- [ ] Does the `domain/` folder import `dart:ui` or `package:flutter`? (❌ FAIL)
- [ ] Does a Widget instantiate `Dio()` or an API client directly? (❌ FAIL)
- [ ] Does the `presentation/` layer import files from `data/` directly? (❌ FAIL - Must use Domain interfaces)
