---
name: gorouter-auth-guards
description: >
  Implement route protection (Auth Guards) using GoRouter and Riverpod. Covers global redirects,
  handling login/logout transitions seamlessly, and protecting admin-only routes. Use
  when restricting access to certain parts of the app based on state.
---

# GoRouter Auth Guards (Redirection)

## Purpose

A user should never be able to access the `/profile` screen if they are not logged in. Conversely,
a logged-in user should not see the `/login` screen. In declarative routing, this is handled via
a central `redirect` function. This skill ensures your app routes are securely guarded based on
authentication state.

## When to Activate

- Securing premium or user-specific routes
- Implementing an onboarding flow (that should only be seen once)
- Handling Firebase Auth state changes globally

## When NOT to Activate

- Purely public apps with no login requirements

---

## 1. The Reactivity Problem

To redirect users automatically when their state changes (e.g., they log out, or their session expires), GoRouter needs to know when to re-evaluate the routes. 

When using Riverpod, if you define your router inside a provider that `watches` the auth state, the router will completely rebuild on change. This works, but a cleaner approach is using `Listenable` via a `refreshListenable`.

### Approach A: Riverpod Rebuild (Simple & Effective)

```dart
// core/router/app_router.dart

@riverpod
GoRouter appRouter(Ref ref) {
  // Watch the auth state. When it changes, this provider rebuilds, 
  // and GoRouter re-evaluates the redirect logic.
  final authState = ref.watch(authStateProvider);

  return GoRouter(
    initialLocation: '/',
    redirect: (context, state) {
      // If the auth stream hasn't emitted yet (loading), don't redirect
      if (authState.isLoading) return null;

      final isAuthenticated = authState.valueOrNull != null;
      final isGoingToLogin = state.uri.toString() == '/login';
      
      // GUARD 1: Not logged in, but trying to access a secure page
      if (!isAuthenticated && !isGoingToLogin) {
        // Send them to login. 
        // Optional: Save the attempted URL to return them there after login
        return '/login?redirect=${state.uri.toString()}';
      }

      // GUARD 2: Logged in, but trying to access the login page
      if (isAuthenticated && isGoingToLogin) {
        return '/'; // Send them home
      }

      // All good, proceed
      return null;
    },
    routes: [
      // ... your routes
    ],
  );
}
```

---

## 2. Advanced Guards: Onboarding

What if you have three states? Unauthenticated, Authenticated (needs onboarding), and Fully Authenticated.

```dart
@riverpod
GoRouter appRouter(Ref ref) {
  final authState = ref.watch(authStateProvider);
  final userProfile = ref.watch(userProfileProvider); // Watches Firestore user data

  return GoRouter(
    initialLocation: '/',
    redirect: (context, state) {
      if (authState.isLoading) return null;

      final isAuth = authState.valueOrNull != null;
      final currentPath = state.uri.toString();

      // Unauthenticated Guard
      if (!isAuth && currentPath != '/login') return '/login';
      if (isAuth && currentPath == '/login') return '/';

      // If logged in, check if profile is complete
      if (isAuth) {
        if (userProfile.isLoading) return null;
        
        final profile = userProfile.valueOrNull;
        final needsOnboarding = profile != null && !profile.onboardingComplete;
        final isGoingToOnboarding = currentPath == '/onboarding';

        // Force onboarding
        if (needsOnboarding && !isGoingToOnboarding) {
          return '/onboarding';
        }
        
        // Prevent going back to onboarding if already complete
        if (!needsOnboarding && isGoingToOnboarding) {
          return '/';
        }
      }

      return null;
    },
    // ... routes
  );
}
```

---

## 3. Returning to Previous Screen After Login

A great UX pattern: User clicks a deep link to `/settings`, gets redirected to `/login`, and after logging in, is automatically taken to `/settings`.

**1. Passing the redirect URL:**
(See GUARD 1 above: `return '/login?redirect=${state.uri.toString()}';`)

**2. Handling it in the Login Screen:**
```dart
class LoginPage extends ConsumerWidget {
  const LoginPage({this.redirectPath});
  final String? redirectPath; // Passed via route query parameter

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return ElevatedButton(
      onPressed: () async {
        await ref.read(authNotifierProvider.notifier).login(...);
        // We don't need to manually navigate here!
        // The GoRouter redirect function will automatically fire because authState changed,
        // see that isAuth == true, and stop redirecting to /login.
        
        // If we want to support the deep link return:
        if (redirectPath != null) {
           context.go(redirectPath!);
        }
      },
      child: Text('Login'),
    );
  }
}
```

---

## Anti-Patterns

❌ **Checking auth state in `initState` of every page** — Unnecessary boilerplate and causes screen flickering. Handle auth globally in the router.
❌ **Returning a widget in `errorBuilder` that acts as a login screen** — Errors are for 404s, not auth walls.
❌ **Infinite Redirect Loops** — E.g., `if (!auth) return '/login'` but you forget to check `if (state.uri == '/login')`. GoRouter will detect the loop and crash the app with an exception. Always check where the user is *currently* going.

---

## Implementation Checklist

- [ ] Global `redirect` function is implemented in `GoRouter` configuration.
- [ ] Redirect function intercepts unauthenticated users and sends them to `/login`.
- [ ] Redirect function prevents authenticated users from reaching `/login` or `/register`.
- [ ] The router correctly re-evaluates when the global authentication state changes.
- [ ] Infinite redirect loops are guarded against by checking the current `state.uri`.

---

## References

- [GoRouter Redirection Documentation](https://pub.dev/documentation/go_router/latest/go_router/GoRouter/redirect.html)
