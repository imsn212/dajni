---
name: dependency-injection
description: >
  Implement dependency injection in Flutter using Riverpod providers as the DI container.
  Covers provider-based DI, ProviderScope overrides for testing, interface-implementation
  separation, and avoiding service locator anti-patterns. Use when wiring dependencies
  or setting up testable architectures.
---

# Dependency Injection

## Purpose

Dependency Injection (DI) decouples components from their concrete dependencies, making code
testable, swappable, and maintainable. In Flutter with Riverpod, providers ARE the DI container —
no external framework needed. This skill teaches how to wire dependencies correctly so that
every class receives what it needs without knowing where it comes from.

## When to Activate

- Creating a new repository, service, or use case
- Setting up unit or widget tests that need mocked dependencies
- Replacing a concrete implementation (e.g., switching from REST to Firebase)
- Debugging a "hard to test" component that creates its own dependencies internally

## When NOT to Activate

- Simple stateless utilities with no external dependencies
- Pure functions that take all inputs as parameters (already fully injectable)

---

## Core Principle

> "A class should receive its dependencies — never create them."

```dart
// ❌ Hard-coded dependency — impossible to test, impossible to swap
class UserRepository {
  final _api = ApiClient(); // created internally — tightly coupled
  final _db = IsarDatabase(); // created internally
}

// ✅ Injected dependencies — testable, swappable
class UserRepository {
  const UserRepository({
    required ApiClient api,
    required IsarDatabase db,
  }) : _api = api, _db = db;

  final ApiClient _api;
  final IsarDatabase _db;
}
```

---

## Pattern 1 — Riverpod as DI Container (Recommended)

Every dependency is a provider. Providers compose by reading other providers.

```dart
// Step 1: Define infrastructure providers
@riverpod
Dio dio(Ref ref) {
  final dio = Dio(BaseOptions(baseUrl: 'https://api.example.com'));
  dio.interceptors.add(AuthInterceptor(ref));
  return dio;
}

@riverpod
IsarDatabase isarDatabase(Ref ref) {
  // Initialized synchronously or via FutureProvider
  throw UnimplementedError('Must be initialized before app starts');
}

// Step 2: Define data source providers
@riverpod
UserRemoteDataSource userRemoteDataSource(Ref ref) {
  return UserRemoteDataSource(dio: ref.watch(dioProvider));
}

@riverpod
UserLocalDataSource userLocalDataSource(Ref ref) {
  return UserLocalDataSource(db: ref.watch(isarDatabaseProvider));
}

// Step 3: Define repository providers (program to interface)
@riverpod
UserRepository userRepository(Ref ref) {
  return UserRepositoryImpl(
    remote: ref.watch(userRemoteDataSourceProvider),
    local: ref.watch(userLocalDataSourceProvider),
  );
}

// Step 4: Define use case providers
@riverpod
GetUserUseCase getUserUseCase(Ref ref) {
  return GetUserUseCase(repository: ref.watch(userRepositoryProvider));
}

// Step 5: Notifier reads use cases — never creates them
@riverpod
class UserProfileNotifier extends _$UserProfileNotifier {
  @override
  Future<User> build(String userId) async {
    return ref.watch(getUserUseCaseProvider).execute(userId);
  }
}
```

---

## Pattern 2 — Interface + Implementation Separation

```dart
// domain/repositories/user_repository.dart
abstract class UserRepository {
  Future<User> getUser(String id);
  Future<void> updateUser(User user);
  Stream<User> watchUser(String id);
}

// data/repositories/user_repository_impl.dart
class UserRepositoryImpl implements UserRepository {
  const UserRepositoryImpl({
    required this.remote,
    required this.local,
  });

  final UserRemoteDataSource remote;
  final UserLocalDataSource local;

  @override
  Future<User> getUser(String id) async {
    try {
      final model = await remote.fetchUser(id);
      await local.cacheUser(model);
      return model.toEntity();
    } catch (_) {
      final cached = await local.getUser(id);
      return cached?.toEntity() ?? (throw CacheException());
    }
  }
}

// Provider wires the interface to the implementation
@riverpod
UserRepository userRepository(Ref ref) => UserRepositoryImpl(
  remote: ref.watch(userRemoteDataSourceProvider),
  local: ref.watch(userLocalDataSourceProvider),
);
```

---

## Pattern 3 — ProviderScope Overrides for Testing

```dart
// In production main.dart:
void main() {
  runApp(
    ProviderScope(
      overrides: [
        // Override providers that need runtime values
        isarDatabaseProvider.overrideWithValue(await IsarDatabase.open()),
      ],
      child: const MyApp(),
    ),
  );
}

// In tests — swap real implementations with mocks:
testWidgets('shows user profile', (tester) async {
  final mockRepo = MockUserRepository();
  when(() => mockRepo.getUser('123')).thenAnswer(
    (_) async => const User(id: '123', name: 'Test User', email: 'test@test.com'),
  );

  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        userRepositoryProvider.overrideWithValue(mockRepo),
      ],
      child: const UserProfilePage(userId: '123'),
    ),
  );

  await tester.pumpAndSettle();
  expect(find.text('Test User'), findsOneWidget);
});

// Unit test a notifier with mocked dependencies:
test('loads user profile successfully', () async {
  final container = ProviderContainer(
    overrides: [
      userRepositoryProvider.overrideWithValue(mockRepo),
    ],
  );
  addTearDown(container.dispose);

  final state = await container.read(userProfileNotifierProvider('123').future);
  expect(state.name, 'Test User');
});
```

---

## Pattern 4 — Lazy Initialization for Heavy Resources

```dart
// ✅ Heavy resources initialized once, before app runs
void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final isar = await Isar.open([UserSchema, ProductSchema]);
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  runApp(
    ProviderScope(
      overrides: [
        isarProvider.overrideWithValue(isar),
      ],
      child: const MyApp(),
    ),
  );
}

// Provider is synchronous once initialized
@riverpod
Isar isar(Ref ref) => throw UnimplementedError('Override in main()');
```

---

## Anti-Patterns

❌ **Service locator pattern (GetIt without providers)** — global state, hard to test, hides dependencies
❌ **Singleton classes** — untestable, no lifecycle control, hidden coupling
❌ **Creating dependencies inside `build()` methods** — recreated every frame
❌ **`ref.read` to get a provider and never watch it** — in notifiers, always prefer `ref.watch` for reactivity
❌ **Concrete dependencies in domain layer** — domain interfaces only; concrete classes in data layer
❌ **Circular dependencies between providers** — restructure or extract shared logic

---

## GetIt vs Riverpod: When to Use Each

| Scenario | Choice |
|----------|--------|
| New project | Riverpod (built-in DI + state management) |
| Existing project already using GetIt | Keep GetIt, consider migrating |
| Need scoped dependencies per feature | Riverpod `ProviderScope` |
| Non-Flutter Dart library | `package:injectable` with GetIt |
| Testing priority | Riverpod (easier overrides) |

---

## Implementation Checklist

- [ ] All dependencies injected via constructor or provider — never created internally
- [ ] Repository interfaces defined in domain layer
- [ ] Repository implementations defined in data layer
- [ ] All infrastructure providers defined (Dio, Isar, Firebase, etc.)
- [ ] `ProviderScope` at app root with production overrides
- [ ] Test overrides use `ProviderScope(overrides: [...])` with mock implementations
- [ ] No `GetIt.instance.get<X>()` inside widget `build()` methods
- [ ] Heavy resources (DB, Firebase) initialized before `runApp()`

---

## Recommended Packages

- `flutter_riverpod: ^3.0.0` - DI container + state management
- `riverpod_annotation: ^3.0.0` - Code generation annotations
- `mocktail: ^1.0.5` - Mocking library for tests
- `get_it: ^8.0.0` - Alternative service locator (if not using Riverpod)
- `injectable: ^2.0.0` - Code generation for GetIt

---

## References

- [Riverpod - Dependency Injection](https://riverpod.dev/docs/concepts/providers)
- [Riverpod - Testing](https://riverpod.dev/docs/essentials/testing)
- [Flutter Architecture - Data Layer](https://docs.flutter.dev/app-architecture/design-patterns/repository)
