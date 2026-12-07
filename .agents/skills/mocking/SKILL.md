---
name: mocking
description: >
  Use mocktail to mock dependencies in Flutter tests. Covers creating mocks, stubbing
  methods (when/thenAnswer), verifying interactions (verify.called), and handling fallback
  values. Use when testing classes that depend on external services.
---

# Mocking (Mocktail)

## Purpose

Unit tests must run in isolation. If a `LoginUseCase` calls a `FirebaseAuthRepository` that hits the
actual network, it is not a unit test—it's an integration test. It will be slow, flaky, and require
internet. Mocking allows you to replace real dependencies with fake ones that you control, ensuring
your tests are fast and deterministic.

## When to Activate

- Writing unit tests for Use Cases, Notifiers, or BLoCs
- Writing widget tests for screens that fetch data
- When a class depends on an external service (API, Database, SharedPreferences, Location)

## When NOT to Activate

- Testing pure functions or domain entities (just pass real instances)
- Integration testing (where you *want* to hit the real database)

---

## 1. Setup

We use `mocktail` instead of `mockito` because it does not require code generation (no `build_runner`).

```yaml
dev_dependencies:
  mocktail: ^1.0.5
```

---

## 2. Creating Mocks

To mock a class, extend `Mock` and implement the target class.

```dart
import 'package:mocktail/mocktail.dart';

// The real interface
abstract class AuthRepository {
  Future<User> login(String email, String password);
  void logout();
}

// 1. Create the Mock
class MockAuthRepository extends Mock implements AuthRepository {}
```

---

## 3. Stubbing (Controlling behavior)

Before you execute your test, you must tell the mock how to behave when its methods are called.

```dart
void main() {
  late MockAuthRepository mockRepo;
  late LoginUseCase sut; // System Under Test

  setUp(() {
    mockRepo = MockAuthRepository();
    sut = LoginUseCase(mockRepo);
  });

  test('successful login returns User', () async {
    final tUser = User(id: '1', name: 'Test');

    // 2. Stub the method (Arrange)
    // "WHEN login is called with ANY string, THEN return a Future containing tUser"
    when(() => mockRepo.login(any(), any()))
        .thenAnswer((_) async => tUser);

    // 3. Execute (Act)
    final result = await sut.execute('test@test.com', 'password123');

    // 4. Assert
    expect(result, equals(tUser));
  });
}
```

### Stubbing Variations:

- **Async methods (Futures):** `thenAnswer((_) async => value)`
- **Sync methods:** `thenReturn(value)`
- **Throwing errors:** `thenThrow(Exception('Failed'))`
- **Streams:** `thenAnswer((_) => Stream.value(value))`

---

## 4. Verifying Interactions

Sometimes you don't care about the return value; you just want to ensure a method was actually called (e.g., `logout()`).

```dart
test('logout calls repository.logout', () async {
  // Arrange: Stub void methods to do nothing
  when(() => mockRepo.logout()).thenReturn(null);

  // Act
  await sut.logout();

  // Assert: Verify the method was called exactly once
  verify(() => mockRepo.logout()).called(1);
  
  // Verify it was NOT called with specific arguments
  verifyNever(() => mockRepo.login(any(), any()));
});
```

---

## 5. Fallback Values (Handling custom types)

If you use `any()` with a custom class parameter, mocktail will throw a `StateError` because it doesn't know how to create a dummy instance of your custom class. You must register a fallback value.

```dart
// The custom class
class Settings { ... }

// The repository
abstract class SettingsRepo {
  void save(Settings settings);
}

class MockSettingsRepo extends Mock implements SettingsRepo {}

class FakeSettings extends Fake implements Settings {} // 1. Create a Fake

void main() {
  setUpAll(() {
    // 2. Register the fallback BEFORE tests run
    registerFallbackValue(FakeSettings());
  });

  test('saves settings', () {
    final repo = MockSettingsRepo();
    when(() => repo.save(any())).thenReturn(null); // Now any() works!
    
    // ... test logic
  });
}
```

---

## Anti-Patterns

❌ **Mocking Data Models/Entities** — Do not mock simple data classes (`User`, `Product`). Just create a real instance: `final user = User(id: '1', name: 'Test');`. Mocking data classes creates brittle tests.
❌ **Over-verifying** — Don't verify every single internal method call. Only verify the *observable outcome* or critical side-effects (like deleting data).
❌ **Not stubbing a called method** — If the system under test calls a method on a mock that hasn't been stubbed with `when()`, mocktail will throw a `MissingStubError`.
❌ **Using mockito code generation unnecessarily** — Prefer `mocktail` for modern Dart null-safety testing to avoid running `build_runner` every time you need a new mock.

---

## Implementation Checklist

- [ ] All external dependencies (Repositories, Services) are mocked using `mocktail`.
- [ ] Simple data classes (Entities, Models) are instantiated directly, not mocked.
- [ ] `setUp` block is used to instantiate fresh mocks before *every* test.
- [ ] Methods returning Futures are stubbed with `thenAnswer`.
- [ ] Methods returning synchronous values are stubbed with `thenReturn`.
- [ ] Custom class parameters used with `any()` have a registered fallback value in `setUpAll`.

---

## References

- [Mocktail Package](https://pub.dev/packages/mocktail)
- [Unit Testing with Mocks (Flutter)](https://docs.flutter.dev/testing/unit-tests/mocking)
