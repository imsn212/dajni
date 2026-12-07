---
name: widget-testing
description: >
  Write Flutter widget tests for pages and reusable widgets. Covers WidgetTester, keys,
  pumping MaterialApp/ProviderScope, Arabic/RTL text, navigation, form input, and avoiding
  flaky waits.
---

# Widget Testing Best Practices

## Purpose

Verify that UI renders and responds correctly without launching a full device. Keep tests
small, deterministic, and close to the widget being tested.

## Test Harness

Pump the smallest useful widget. Wrap it with the dependencies it actually needs.

```dart
await tester.pumpWidget(
  const MaterialApp(
    home: Directionality(
      textDirection: TextDirection.rtl,
      child: MyWidget(),
    ),
  ),
);
```

Use `ProviderScope` when Riverpod providers are involved, and override dependencies instead
of touching real services/databases.

```dart
await tester.pumpWidget(
  ProviderScope(
    overrides: [
      adControllerProvider.overrideWithValue(fakeController),
    ],
    child: const MaterialApp(home: AdsPage()),
  ),
);
```

## Finders

- Use `find.byKey` for critical buttons, fields, list items, and navigation targets.
- Use `find.text` for user-visible copy that is part of the behavior being tested.
- Avoid fragile finders based on widget tree depth.

```dart
await tester.tap(find.byKey(const Key('submit_ad_button')));
await tester.pumpAndSettle();
```

## Arabic And RTL

For Arabic-heavy screens, test at least one RTL render path:

- Wrap with `Directionality(textDirection: TextDirection.rtl)`.
- Verify rows do not overflow.
- Prefer semantic labels/keys over English-only text finders.

## Async And Animations

- Use `pumpAndSettle()` after finite animations/navigation.
- Do not use `pumpAndSettle()` while infinite loaders are visible.
- Never use `Future.delayed` as a wait strategy in tests.
- Use fake repositories/services instead of real network calls.

## Checklist For AI

- [ ] Is the test focused on one widget/page behavior?
- [ ] Are external services mocked or faked?
- [ ] Are important interactive elements keyed?
- [ ] Is RTL covered for Arabic-facing UI when relevant?
- [ ] Are waits deterministic and free of `Future.delayed`?
