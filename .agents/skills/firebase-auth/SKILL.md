---
name: firebase-auth
description: >
  Implement Firebase Authentication in Flutter. Covers email/password, social logins,
  authentication state streams, user sessions, and integrating Auth with Riverpod/BLoC.
  Use when building login/registration flows.
---

# Firebase Authentication

## Purpose

Firebase Auth is the standard way to handle user identity in Flutter Firebase apps. This skill
covers how to implement secure login, listen to authentication state changes globally, and
integrate the auth user with state management (Riverpod/BLoC) to drive UI navigation and
data access.

## When to Activate

- Building login, registration, or password reset screens
- Setting up a "Splash Screen" that redirects based on login status
- Protecting routes that require an authenticated user
- Linking social accounts (Google, Apple) to an app

## When NOT to Activate

- If using a custom JWT-based backend instead of Firebase

---

## 1. Setup

```yaml
dependencies:
  firebase_auth: ^5.0.0
```

---

## 2. The Auth Repository (Clean Architecture)

Never call `FirebaseAuth.instance` directly from your UI. Wrap it in a Repository.

```dart
// features/auth/domain/repositories/auth_repository.dart
abstract class AuthRepository {
  Stream<User?> get authStateChanges;
  User? get currentUser;
  Future<void> signInWithEmail(String email, String password);
  Future<void> signUpWithEmail(String email, String password);
  Future<void> signOut();
}

// features/auth/data/repositories/firebase_auth_repository.dart
class FirebaseAuthRepository implements AuthRepository {
  FirebaseAuthRepository({FirebaseAuth? auth}) 
      : _auth = auth ?? FirebaseAuth.instance;

  final FirebaseAuth _auth;

  @override
  Stream<User?> get authStateChanges => _auth.authStateChanges();

  @override
  User? get currentUser => _auth.currentUser;

  @override
  Future<void> signInWithEmail(String email, String password) async {
    try {
      await _auth.signInWithEmailAndPassword(email: email, password: password);
    } on FirebaseAuthException catch (e) {
      throw _handleAuthException(e); // Convert to domain Failure
    }
  }

  @override
  Future<void> signOut() => _auth.signOut();
}
```

---

## 3. Global Auth State (Riverpod)

To react instantly when a user logs in or out (e.g., token expires, user hits logout), listen to the `authStateChanges` stream.

```dart
// 1. Provider for the Repository
@riverpod
AuthRepository authRepository(Ref ref) => FirebaseAuthRepository();

// 2. StreamProvider to watch the auth state
@riverpod
Stream<User?> authState(Ref ref) {
  return ref.watch(authRepositoryProvider).authStateChanges;
}
```

---

## 4. Router Redirection (GoRouter Integration)

Combine GoRouter with Riverpod to automatically protect routes. If `authState` is null, redirect to Login.

```dart
@riverpod
GoRouter appRouter(Ref ref) {
  // Listen to the auth state stream
  final authState = ref.watch(authStateProvider);

  return GoRouter(
    initialLocation: '/',
    redirect: (context, state) {
      // 1. Determine states
      final isLoggedIn = authState.valueOrNull != null;
      final isLoggingIn = state.uri.toString() == '/login';
      
      // Wait for stream to emit its first value
      if (authState.isLoading) return null;

      // 2. If not logged in and not heading to login -> redirect to login
      if (!isLoggedIn && !isLoggingIn) return '/login';

      // 3. If logged in but heading to login -> redirect to home
      if (isLoggedIn && isLoggingIn) return '/';

      return null; // No redirect needed
    },
    routes: [
      GoRoute(path: '/', builder: (context, state) => const HomePage()),
      GoRoute(path: '/login', builder: (context, state) => const LoginPage()),
    ],
  );
}
```

---

## 5. Error Handling

Firebase throws `FirebaseAuthException`. You must handle specific error codes.

```dart
Failure _handleAuthException(FirebaseAuthException e) {
  switch (e.code) {
    case 'user-not-found':
    case 'wrong-password':
    case 'invalid-credential':
      return const AuthFailure('Invalid email or password.');
    case 'email-already-in-use':
      return const AuthFailure('An account already exists for that email.');
    case 'weak-password':
      return const AuthFailure('The password provided is too weak.');
    case 'network-request-failed':
      return const NetworkFailure('Network error. Please check your connection.');
    default:
      return const AuthFailure('An unknown authentication error occurred.');
  }
}
```

---

## 6. Social Logins (Google/Apple)

*Note: Requires extra native configuration (GoogleService-Info.plist, Info.plist setup).*

```dart
// Google Sign-In requires google_sign_in package
Future<void> signInWithGoogle() async {
  final GoogleSignInAccount? googleUser = await GoogleSignIn().signIn();
  if (googleUser == null) return; // User canceled

  final GoogleSignInAuthentication googleAuth = await googleUser.authentication;
  final credential = GoogleAuthProvider.credential(
    accessToken: googleAuth.accessToken,
    idToken: googleAuth.idToken,
  );

  await _auth.signInWithCredential(credential);
}
```

---

## Anti-Patterns

❌ **Calling `FirebaseAuth.instance.currentUser` to check login status on startup** — This is synchronous and might be null for a split second before initialization finishes. Always use the `authStateChanges()` stream.
❌ **Handling navigation via `Navigator.push` after login** — Use a Router redirect based on the auth stream instead. It guarantees you can never be on the Home screen while unauthenticated.
❌ **Storing passwords in Firestore** — NEVER do this. Firebase Auth handles password hashing and storage securely on Google's servers.

---

## Implementation Checklist

- [ ] `FirebaseAuth` calls are abstracted behind a Repository.
- [ ] `FirebaseAuthException` codes are handled and converted to user-friendly messages.
- [ ] App uses `authStateChanges()` stream to determine logged-in state.
- [ ] Router (e.g., GoRouter) redirects unauthenticated users away from protected routes.
- [ ] Logout function correctly clears session and triggers route redirect.

---

## References

- [FlutterFire Auth Documentation](https://firebase.flutter.dev/docs/auth/overview)
- [GoRouter Redirection](https://pub.dev/documentation/go_router/latest/go_router/GoRouter/redirect.html)
