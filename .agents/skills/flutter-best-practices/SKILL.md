---
name: flutter-best-practices
description: >
  Apply modern Flutter and Dart best practices including null safety, Dart 3.x features
  (records, sealed classes, pattern matching), linting, const correctness, and idiomatic
  Flutter conventions. Use when writing new Flutter/Dart code or reviewing existing code.
---

# Flutter Best Practices

## Purpose

Enforce consistent, modern, idiomatic Flutter and Dart code. This skill captures the conventions
that separate production-quality Flutter code from amateur implementations — covering language
features, widget patterns, performance habits, and tooling.

## When to Activate

- Writing any new Flutter widget or Dart class
- Reviewing existing code for quality issues
- Onboarding to a codebase to understand conventions
- Before submitting a PR or merging a feature

## When NOT to Activate

- Working in a non-Flutter Dart package (use pure Dart conventions instead)
- Quick hotfixes where convention adherence is secondary to correctness

---

## Rules & Best Practices

### Dart 3.x — Use Modern Language Features

**Records** for lightweight data grouping (no need for a class):
```dart
// ✅ Use records for simple groupings
(String name, int age) getUserInfo() => ('Alice', 30);
final (:name, :age) = getUserInfo();

// ❌ Don't create a class just to return two values
class UserInfo { final String name; final int age; ... }
```

**Sealed classes** for exhaustive state modeling:
```dart
// ✅ Sealed class — compiler enforces all cases handled
sealed class AuthState {}
class Authenticated extends AuthState { final User user; ... }
class Unauthenticated extends AuthState {}
class AuthLoading extends AuthState {}

// In UI — compiler warns if you miss a case:
switch (state) {
  case Authenticated(:final user) => Text(user.name),
  case Unauthenticated() => LoginButton(),
  case AuthLoading() => CircularProgressIndicator(),
}
```

**Pattern matching** over cascaded `if` chains:
```dart
// ✅ Pattern match
final message = switch (statusCode) {
  200 => 'OK',
  404 => 'Not Found',
  500 => 'Server Error',
  _ => 'Unknown',
};

// ❌ Avoid
String message;
if (statusCode == 200) message = 'OK';
else if (statusCode == 404) message = 'Not Found';
...
```

### Null Safety — Strict Mode

```dart
// ✅ Use required for non-nullable constructor params
class UserCard extends StatelessWidget {
  const UserCard({super.key, required this.user});
  final User user;
}

// ✅ Null-aware operators over null checks
final name = user?.name ?? 'Guest';

// ❌ Never use ! unless you have absolute proof it's non-null
final name = user!.name; // crash risk
```

### Widget Patterns

**Always use `const` constructors:**
```dart
// ✅ Prevents unnecessary rebuilds
const Padding(
  padding: EdgeInsets.all(16),
  child: Text('Hello'),
)

// ❌ Creates new object on every build
Padding(
  padding: EdgeInsets.all(16),
  child: Text('Hello'),
)
```

**Prefer `StatelessWidget`:**
```dart
// ✅ Start with StatelessWidget, add state only when needed
class GreetingCard extends StatelessWidget {
  const GreetingCard({super.key, required this.name});
  final String name;

  @override
  Widget build(BuildContext context) {
    return Text('Hello, $name');
  }
}
```

**Use `super.key` shorthand (Dart 2.17+):**
```dart
// ✅ Modern
class MyWidget extends StatelessWidget {
  const MyWidget({super.key});
}

// ❌ Verbose
class MyWidget extends StatelessWidget {
  const MyWidget({Key? key}) : super(key: key);
}
```

**Extract widgets, don't nest:**
```dart
// ✅ Extracted, reusable, testable
class ProductCard extends StatelessWidget { ... }
class PriceTag extends StatelessWidget { ... }

// ❌ One massive build() method with 200 lines
@override
Widget build(BuildContext context) {
  return Column(children: [
    Container(child: Row(children: [Text(...), Column(children: [...])])),
    ...
  ]);
}
```

### Naming Conventions

| Element | Convention | Example |
|---------|-----------|---------|
| Files | `snake_case.dart` | `user_profile_page.dart` |
| Classes | `PascalCase` | `UserProfilePage` |
| Variables | `camelCase` | `userName` |
| Private | `_camelCase` | `_isLoading` |
| Constants | `kName` or `SCREAMING` | `kDefaultTimeout` |
| Booleans | `isX`, `hasX`, `canX` | `isLoading`, `hasError` |
| Streams | `xStream` | `userStream` |
| Controllers | `xController` | `scrollController` |

### MediaQuery — Avoid Rebuild Anti-pattern

```dart
// ✅ Only subscribes to size changes
final size = MediaQuery.sizeOf(context);

// ✅ Only subscribes to orientation changes
final orientation = MediaQuery.orientationOf(context);

// ❌ Re-renders on ANY MediaQuery change (keyboard, accessibility, etc.)
final size = MediaQuery.of(context).size;
```

### Theme — Always Use It

```dart
// ✅ Theme-aware, respects dark mode and dynamic color
final colorScheme = Theme.of(context).colorScheme;
final textTheme = Theme.of(context).textTheme;
Text('Title', style: textTheme.headlineMedium)
Container(color: colorScheme.surface)

// ❌ Hardcoded — breaks dark mode, inaccessible
Text('Title', style: TextStyle(fontSize: 24, color: Color(0xFF333333)))
Container(color: Colors.white)
```

### Async/Await — Safe Patterns

```dart
// ✅ Always handle errors
Future<void> loadData() async {
  try {
    final data = await repository.fetchData();
    // handle data
  } on NetworkException catch (e) {
    // handle specific error
  } catch (e, stack) {
    log('Unexpected error', error: e, stackTrace: stack);
  }
}

// ✅ Check mounted after await in StatefulWidget
Future<void> submit() async {
  final result = await service.submit();
  if (!mounted) return; // widget may have been disposed
  setState(() => _data = result);
}
```

---

## Anti-Patterns

❌ **`var` everywhere** — use explicit types or let inference work with clear initialization
❌ **`print()` in production** — use `dart:developer`'s `log()` or a logging package
❌ **Catching `Exception` and ignoring it** — always log or handle
❌ **Long `build()` methods** — extract into sub-widgets
❌ **`setState` in `initState`** — unnecessary, widget hasn't built yet
❌ **`context` after async gap without `mounted` check** — crash risk
❌ **Mutable `List`/`Map` as widget fields** — causes subtle bugs; use immutable or copy
❌ **Overriding `operator ==` without `hashCode`** — breaks Set/Map behavior

---

## Implementation Checklist

- [ ] All files named in `snake_case.dart`
- [ ] All public APIs have DartDoc comments
- [ ] All widgets have `const` constructors where possible
- [ ] No hardcoded colors or text styles
- [ ] `MediaQuery.sizeOf()` used instead of `MediaQuery.of().size`
- [ ] `if (!mounted) return` after every async gap in StatefulWidget
- [ ] All streams and controllers disposed in `dispose()`
- [ ] `super.key` shorthand used in all widgets
- [ ] Dart 3.x features (sealed, records, patterns) used where appropriate
- [ ] `analysis_options.yaml` present with linting enabled

---

## Common Mistakes

1. **Calling `setState` inside `build()`** — infinite loop crash
2. **Using `context` in an async callback without `mounted` check** — crash after navigation
3. **Not awaiting `Future`s in `initState`** — use `WidgetsBinding.instance.addPostFrameCallback` or separate async method
4. **Creating objects inside `build()`** — recreated every frame, defeats `const` optimization
5. **Ignoring analyzer warnings** — they exist for a reason; treat as errors

---

## Recommended Flutter APIs

- `MediaQuery.sizeOf(context)` — size without full rebuild
- `Theme.of(context).colorScheme` — semantic colors
- `Theme.of(context).textTheme` — type scale
- `WidgetsBinding.instance.addPostFrameCallback` — post-build callbacks
- `dart:developer log()` — production-safe logging

---

## Recommended Packages

- `flutter_lints: ^5.0.0` — official linting rules
- `very_good_analysis: ^10.3.0` - strict linting (alternative; verify pub.dev before changing project dependencies)
- `riverpod_lint: ^2.0.0` — Riverpod-specific lints

---

## References

- [Dart Language Tour](https://dart.dev/language)
- [Effective Dart](https://dart.dev/effective-dart)
- [Flutter Performance Best Practices](https://docs.flutter.dev/perf/best-practices)
- [Flutter Widget Catalog](https://docs.flutter.dev/ui/widgets)
