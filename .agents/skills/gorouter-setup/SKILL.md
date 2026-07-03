---
name: gorouter-setup
description: >
  Initialize and configure GoRouter for a Flutter app. Covers declarative routing, path
  parameters, query parameters, nested navigation (ShellRoute), and deep linking. Use
  when setting up the app's navigation architecture.
---

# GoRouter Setup & Architecture

## Purpose

Flutter's default `Navigator 1.0` (push/pop) breaks easily on the web, makes deep linking a nightmare,
and couples UI directly to routing logic. `GoRouter` is the official, declarative routing solution
for modern Flutter apps. This skill covers how to set up a robust, scalable router configuration.

## When to Activate

- Initializing a new Flutter project
- Migrating an old app from `Navigator.push()` to declarative routing
- Implementing Deep Links or Web URLs
- Creating an app with persistent bottom navigation (tabs)

## When NOT to Activate

- Simple single-screen prototypes
- Apps already heavily invested in another declarative router (like AutoRoute or Beamer), unless specifically migrating

---

## 1. Core Setup (Riverpod Integration)

Define the router as a Riverpod provider. This allows the router to read auth state for redirects.

```yaml
dependencies:
  go_router: ^13.2.0
```

```dart
// core/router/app_router.dart
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

@riverpod
GoRouter appRouter(Ref ref) {
  return GoRouter(
    initialLocation: '/',
    // Enable debug logging for route transitions
    debugLogDiagnostics: true,
    routes: [
      GoRoute(
        path: '/',
        name: 'home',
        builder: (context, state) => const HomePage(),
      ),
      GoRoute(
        path: '/settings',
        name: 'settings',
        builder: (context, state) => const SettingsPage(),
      ),
    ],
    // Handle 404 errors (Unknown routes)
    errorBuilder: (context, state) => ErrorPage(error: state.error.toString()),
  );
}

// In main.dart
class MyApp extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(appRouterProvider);
    return MaterialApp.router(
      routerConfig: router, // Attach GoRouter here
      theme: AppTheme.lightTheme,
    );
  }
}
```

---

## 2. Navigation Actions (Go vs Push)

There is a critical difference between `.go()` and `.push()`.

- `context.go('/product/123')`: **Replaces** the navigation stack to match the URL precisely. (Best for Web, Deep Links, and main section transitions).
- `context.push('/settings')`: **Adds** the screen to the top of the current stack. (Best for drill-down views where you want a back button to return exactly where you were).

```dart
// Recommended way to navigate (use names instead of hardcoded paths)
context.goNamed('product_details', pathParameters: {'id': '123'});

// Pop the current screen
if (context.canPop()) {
  context.pop();
}
```

---

## 3. Passing Data (Parameters)

Avoid passing complex objects (like a full `Product` model) through the router. Pass the ID, and let the destination screen fetch the object.

```dart
// 1. Route Definition
GoRoute(
  path: '/product/:id', // :id is a path parameter
  name: 'product_details',
  builder: (context, state) {
    final id = state.pathParameters['id']!;
    // Query parameters are also available
    final fromSearch = state.uri.queryParameters['fromSearch'] == 'true';
    
    return ProductDetailsPage(productId: id);
  },
)

// 2. Navigation
context.goNamed(
  'product_details', 
  pathParameters: {'id': '456'},
  queryParameters: {'fromSearch': 'true'},
);
```

---

## 4. Persistent Bottom Navigation (StatefulShellRoute)

If you have a BottomNavigationBar, you don't want it to disappear when changing tabs, and you want each tab to maintain its own navigation stack. Use `StatefulShellRoute`.

```dart
StatefulShellRoute.indexedStack(
  builder: (context, state, navigationShell) {
    // This is the "Scaffold" that holds the BottomNavigationBar
    return MainScaffold(navigationShell: navigationShell);
  },
  branches: [
    // Branch 1: Home Tab
    StatefulShellBranch(
      routes: [
        GoRoute(
          path: '/home',
          builder: (context, state) => const HomeTab(),
          routes: [
            // Nested route: pushes ON TOP of the Home tab, keeping the bottom bar
            GoRoute(
              path: 'details',
              builder: (context, state) => const HomeDetailsScreen(),
            ),
          ],
        ),
      ],
    ),
    // Branch 2: Profile Tab
    StatefulShellBranch(
      routes: [
        GoRoute(
          path: '/profile',
          builder: (context, state) => const ProfileTab(),
        ),
      ],
    ),
  ],
)
```

**Implementation in the UI:**
```dart
// main_scaffold.dart
class MainScaffold extends StatelessWidget {
  const MainScaffold({required this.navigationShell});
  final StatefulNavigationShell navigationShell;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: navigationShell, // The current tab's view
      bottomNavigationBar: NavigationBar(
        selectedIndex: navigationShell.currentIndex,
        onDestinationSelected: (index) {
          navigationShell.goBranch(
            index,
            // If tapping the active tab, return to its root
            initialLocation: index == navigationShell.currentIndex,
          );
        },
        destinations: const [
          NavigationDestination(icon: Icon(Icons.home), label: 'Home'),
          NavigationDestination(icon: Icon(Icons.person), label: 'Profile'),
        ],
      ),
    );
  }
}
```

---

## Anti-Patterns

❌ **Using `Navigator.push()` mixed with GoRouter** — Pick one and stick with it. Mixing them breaks web URLs and deep linking.
❌ **Passing large objects via `extra`** — `context.go('/path', extra: myHugeObject)`. The `extra` object is lost if the user refreshes the page on Web, or if they enter via a deep link. Pass IDs in the URL instead.
❌ **Hardcoding strings in `context.go('/long/path/here')`** — Use `context.goNamed('route_name')`. It prevents typos and makes changing URLs later much easier.

---

## Implementation Checklist

- [ ] Router is defined as a global provider (or singleton) and injected into `MaterialApp.router`.
- [ ] Route paths are clear and hierarchical (`/products`, `/products/:id`).
- [ ] Data is passed via `pathParameters` or `queryParameters`, not `extra`.
- [ ] Navigation actions use `goNamed` or `pushNamed` instead of hardcoded paths.
- [ ] Apps with bottom tabs use `StatefulShellRoute` to preserve state.
- [ ] `errorBuilder` is defined to catch dead links.

---

## References

- [GoRouter Documentation](https://pub.dev/packages/go_router)
- [Flutter Routing Guide](https://docs.flutter.dev/ui/navigation)
- [Stateful Nested Navigation](https://pub.dev/documentation/go_router/latest/go_router/StatefulShellRoute-class.html)
