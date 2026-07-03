---
name: unit-testing
description: >
  Write robust unit tests in Flutter/Dart. Covers testing pure logic, use cases, models, 
  and state notifiers using the test package. Use when verifying business rules or repository logic.
---

# Unit Testing Best Practices

## Purpose
Enforce community-standard testing practices (e.g., from Flutter official wiki and community repos). Unit tests must be fast, focused, and test exactly one class or function at a time.

## 1. Test Taxonomy & Scope
- **Unit Tests (`test/`)** should only test pure Dart logic (`domain` and `data` layers).
- **Rule of Thumb:** If it needs a `BuildContext` or `WidgetTester`, it belongs in a Widget Test, not a Unit Test.

## 2. Mocking with `mocktail`
Do not use `mockito` with code generation (unless specifically requested). `mocktail` is the standard for null-safe, generation-free mocking in Flutter.

```dart
import 'package:mocktail/mocktail.dart';

class MockAuthRepository extends Mock implements AuthRepository {}

void main() {
  late MockAuthRepository mockRepo;
  late LoginUseCase useCase;

  setUp(() {
    mockRepo = MockAuthRepository();
    useCase = LoginUseCase(mockRepo);
  });

  test('should return User when login is successful', () async {
    // Arrange
    when(() => mockRepo.login('test@test.com', 'password'))
        .thenAnswer((_) async => Right(User(id: '1')));
    
    // Act
    final result = await useCase.execute('test@test.com', 'password');
    
    // Assert
    expect(result.isRight(), true);
    verify(() => mockRepo.login('test@test.com', 'password')).called(1);
  });
}
```

## 3. Testing Riverpod Notifiers
When testing Riverpod 3.0 Notifiers, use a `ProviderContainer`.

```dart
test('CartController adds item', () async {
  final container = ProviderContainer(
    overrides: [
      cartRepositoryProvider.overrideWithValue(mockRepo),
    ],
  );
  addTearDown(container.dispose);

  final controller = container.read(cartControllerProvider.notifier);
  await controller.addItem(item);

  expect(container.read(cartControllerProvider).value, contains(item));
});
```

## Checklist for AI
- [ ] Is `mocktail` used for mocking dependencies?
- [ ] Are Arrange, Act, and Assert phases clearly separated?
- [ ] Are Riverpod notifiers tested inside a scoped `ProviderContainer`?
- [ ] Does the test run instantly (no `Future.delayed` for wall-clock time)?
