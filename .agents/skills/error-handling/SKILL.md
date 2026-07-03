---
name: error-handling
description: >
  Implement robust, global error handling in Flutter. Covers mapping raw exceptions to
  domain Failures, using fpdart Either types, global error catchers (FlutterError,
  PlatformDispatcher), and user-friendly error UI.
---

# Error Handling Architecture

## Purpose

Uncaught exceptions crash apps. Poorly handled exceptions result in technical jargon shown to the user
(e.g., "SocketException: OS Error 101"). This skill defines a standardized pipeline for catching
raw exceptions at the boundary (data layer), mapping them to safe Domain Failures, and presenting
them cleanly to the user.

## When to Activate

- Writing a new Repository or API client
- Implementing a Use Case that can fail
- Catching app-wide crashes for analytics (Firebase Crashlytics)
- When a user reports an "Unknown Error" or app freeze

## When NOT to Activate

- Throwing assertions for developer errors (`assert(length > 0)`) which are meant to crash during debug.

---

## 1. The Error Boundary (Data Layer)

Raw exceptions (`DioException`, `FirebaseException`, `SocketException`) must NEVER leave the data layer. Catch them and convert them to `Failure` subclasses.

```dart
// core/errors/failure.dart
sealed class Failure {
  const Failure(this.message);
  final String message;
}
class NetworkFailure extends Failure {
  const NetworkFailure([super.message = 'No internet connection.']);
}
class ServerFailure extends Failure {
  const ServerFailure([super.message = 'Server error occurred.']);
}
```

```dart
// data/repositories/user_repository_impl.dart
@override
Future<Either<Failure, User>> getUser(String id) async {
  try {
    final user = await remoteDataSource.fetchUser(id);
    return Right(user);
  } on SocketException {
    return Left(const NetworkFailure()); // Safely mapped
  } on DioException catch (e) {
    if (e.response?.statusCode == 404) return Left(const Failure('User not found.'));
    return Left(const ServerFailure());
  } catch (e, stack) {
    // Log unexpected errors to Crashlytics, but return a safe failure
    crashlytics.recordError(e, stack);
    return Left(const Failure('An unexpected error occurred.'));
  }
}
```

---

## 2. Functional Error Handling (Either Type)

Using `try/catch` in the UI layer is messy and often forgotten. Using the `Either` type forces the developer to handle the error.

```dart
// Requires: fpdart package

// features/profile/presentation/providers/profile_provider.dart
Future<void> loadProfile() async {
  state = const AsyncLoading();
  
  // result is Either<Failure, User>
  final result = await ref.read(getUserUseCaseProvider).execute();
  
  result.fold(
    (failure) {
      // Must handle the Left (Error) side
      state = AsyncError(failure.message, StackTrace.current);
    },
    (user) {
      // Must handle the Right (Success) side
      state = AsyncData(user);
    },
  );
}
```

---

## 3. Global Crash Catching (main.dart)

Even with good `try/catch` blocks, bugs happen. Catch unhandled UI and asynchronous errors at the root to prevent silent crashes.

```dart
// main.dart
import 'dart:ui';
import 'package:flutter/foundation.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // 1. Catch Flutter UI Framework errors (e.g., RenderFlex overflows in production)
  FlutterError.onError = (FlutterErrorDetails details) {
    FlutterError.presentError(details); // Log to console
    if (kReleaseMode) {
      FirebaseCrashlytics.instance.recordFlutterFatalError(details);
    }
  };

  // 2. Catch asynchronous errors (e.g., Future throwing outside a try/catch)
  PlatformDispatcher.instance.onError = (error, stack) {
    if (kReleaseMode) {
      FirebaseCrashlytics.instance.recordError(error, stack, fatal: true);
    }
    return true; // Return true to prevent app crash if possible
  };

  runApp(const MyApp());
}
```

---

## 4. User-Friendly Error UI

When an error occurs, the UI must display a helpful message and offer a recovery action (Retry).

```dart
// shared/widgets/error_view.dart
class ErrorView extends StatelessWidget {
  const ErrorView({
    super.key,
    required this.message,
    this.onRetry,
  });

  final String message;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.error_outline, color: Theme.of(context).colorScheme.error, size: 48),
          const SizedBox(height: 16),
          Text(message, textAlign: TextAlign.center),
          if (onRetry != null) ...[
            const SizedBox(height: 16),
            FilledButton.tonal(
              onPressed: onRetry,
              child: const Text('Try Again'),
            ),
          ]
        ],
      ),
    );
  }
}
```

---

## Anti-Patterns

❌ **Exposing `Exception` directly to UI** — The UI shouldn't know what a `FormatException` or `DioException` is. It should only deal with `Failure` strings.
❌ **`catch (e) { print(e); }`** — Swallowing errors silently is the worst kind of bug. Always map it to a Failure or rethrow it.
❌ **Generic "Something went wrong"** — Be as specific as safely possible. "No internet connection" is infinitely better than "Error 400".
❌ **Not providing a Retry button** — If a network request fails, the user is stuck unless they close and reopen the app. Always provide a retry mechanism.

---

## Implementation Checklist

- [ ] All Repositories catch framework/API exceptions and return `Either<Failure, T>`.
- [ ] `Failure` classes are defined in a core errors directory.
- [ ] UI Notifiers/BLoCs use `.fold()` to explicitly handle both Success and Error states.
- [ ] `FlutterError.onError` and `PlatformDispatcher.instance.onError` are configured in `main.dart`.
- [ ] Global error catchers report to an analytics service (like Crashlytics) in release mode.
- [ ] Error UI components include a descriptive message and a retry mechanism.

---

## References

- [Handling Errors in Flutter](https://docs.flutter.dev/testing/errors)
- [fpdart (Either type)](https://pub.dev/packages/fpdart)
- [Firebase Crashlytics Flutter](https://firebase.flutter.dev/docs/crashlytics/overview/)
