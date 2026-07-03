---
name: widget-testing
description: >
  Write widget tests in Flutter to verify UI behavior. Covers WidgetTester, finders, 
  simulating user interaction (taps, text input), and preventing flakiness.
---

# Widget Testing Best Practices

## Purpose
Ensure UI components render correctly and handle user interactions without launching a full emulator. Based on the Flutter team's "Reducing Test Flakiness" guidelines.

## 1. Isolation
Test widgets in isolation. Do not pump the entire `MyApp` unless writing an Integration Test. Pump the specific Widget wrapped in a `MaterialApp` or `ProviderScope`.

```dart
testWidgets('Counter increments', (WidgetTester tester) async {
  // Arrange
  await tester.pumpWidget(
    ProviderScope(
      child: MaterialApp(
        home: CounterScreen(),
      ),
    ),
  );

  // Act
  await tester.tap(find.byIcon(Icons.add));
  await tester.pumpAndSettle(); // Wait for animations to finish

  // Assert
  expect(find.text('1'), findsOneWidget);
});
```

## 2. Reliable Finders (Keys)
Do not rely exclusively on `find.text()` which breaks if translations change. Use `ValueKey` or `Key` for critical interactive elements.

```dart
// In UI: ElevatedButton(key: const Key('login_button'), ...)

// In Test:
await tester.tap(find.byKey(const Key('login_button')));
```

## 3. Preventing Flakiness
- **Never use `Future.delayed`** in widget tests to wait for things. Use `tester.pumpAndSettle()` or `tester.pump(const Duration(seconds: 1))`.
- If an animation is infinite (like a `CircularProgressIndicator`), `pumpAndSettle()` will time out. In that case, use `tester.pump()` a few times manually.

## Checklist for AI
- [ ] Are interactive elements targeted using `find.byKey` where possible?
- [ ] Is `tester.pumpAndSettle()` used after taps to allow animations to complete?
- [ ] Is the widget tested in isolation (wrapped in `MaterialApp`) rather than booting the whole app?
- [ ] Are infinite animations handled carefully without calling `pumpAndSettle()`?
