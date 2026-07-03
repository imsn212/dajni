---
name: state-management
description: >
  Select and implement the correct state management approach for a Flutter project. Covers Riverpod 3.0 
  best practices, avoiding anti-patterns, and managing async state. Use when designing state architecture or adding features.
---

# State Management (Riverpod Best Practices)

## Purpose
Enforce the latest Riverpod (v2.x / v3.0) standards based on official maintainer guidelines (Remi Rousselet / Andrea B). 
Do not use legacy approaches like `StateNotifier` unless maintaining old code.

## 1. Use the Code Generator (`riverpod_generator`)
Modern Riverpod dictates using the code generator for type safety and avoiding boilerplate.

```dart
// ✅ Modern approach
@riverpod
class CartController extends _$CartController {
  @override
  FutureOr<List<CartItem>> build() async {
    return ref.watch(cartRepositoryProvider).fetchItems();
  }

  Future<void> addItem(CartItem item) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() => 
      ref.read(cartRepositoryProvider).addItem(item)
    );
  }
}
```

## 2. Controller Pattern
Use a "Controller" per feature/action instead of exposing raw providers. 
- A Controller extends `Notifier` or `AsyncNotifier`.
- It exposes mutating methods (`addItem`, `login`).
- It manages complex state natively.

## 3. Handling Async States Natively
Never create manual `isLoading` or `error` booleans. Use `AsyncValue`.

```dart
// ❌ Anti-pattern
class AuthState {
  final bool isLoading;
  final String? error;
}

// ✅ Correct Pattern
final authState = ref.watch(authControllerProvider);
return authState.when(
  data: (user) => HomeScreen(),
  loading: () => CircularProgressIndicator(),
  error: (err, stack) => Text('Error: $err'),
);
```

## 4. Keep BuildContext Out of Providers
**CRITICAL RULE:** Never pass `BuildContext` into a provider, controller, or repository.
- Providers must be independent of the UI tree for testability.
- If you need navigation or dialogs on success/error, handle that in the Widget using `ref.listen`.

```dart
// ✅ Correct Navigation Handling
ref.listen<AsyncValue<User>>(authControllerProvider, (prev, next) {
  next.whenData((user) => context.go('/home'));
  next.whenError((err, _) => showSnackbar(context, err.toString()));
});
```

## 5. Scope Providers Wisely
Use `ProviderScope(overrides: [...])` to provide specific dependencies for tests or nested scopes (like a ListView item).
