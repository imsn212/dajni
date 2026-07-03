---
name: ui-polish
description: >
  Apply micro-interactions, press feedback, hover states, and attention to detail to make
  interfaces feel premium and responsive. Use as a final pass before shipping a feature.
---

# UI Polish & "Feel"

## Purpose

The difference between a good app and a great app is in the "feel". UI Polish focuses on the
micro-interactions — what happens when the user taps, scrolls, or hovers. A polished app
provides immediate, satisfying feedback for every action. This skill ensures the app feels
alive and responsive, avoiding the static "dead" feel of basic implementations.

## When to Activate

- Finalizing a feature before release (the 90% -> 100% phase)
- When interactive elements (buttons, cards) feel unresponsive
- Implementing custom widgets that need standard press/hover states
- When the UI feels "clunky" or "stiff"

## When NOT to Activate

- During initial rapid prototyping or structural layout phases

---

## 1. Interaction Feedback (Ripple & Highlight)

Every interactive element MUST provide immediate visual feedback when touched or clicked.

**Flutter Strategy:**
- Use `InkWell` or `Material` widgets for ripple effects.
- Never use `GestureDetector` for buttons without adding visual feedback manually.

```dart
// ❌ Feels dead (no feedback on tap)
GestureDetector(
  onTap: () => print('Tapped'),
  child: Container(
    padding: EdgeInsets.all(16),
    color: Colors.blue,
    child: Text('Tap me'),
  ),
)

// ✅ Feels alive (ripple effect)
Material(
  color: Colors.blue,
  child: InkWell(
    onTap: () => print('Tapped'),
    child: Padding(
      padding: EdgeInsets.all(16),
      child: Text('Tap me'),
    ),
  ),
)
```

## 2. Hover States (Desktop/Web)

If the app targets web or desktop, elements must react to the mouse cursor.

**Flutter Strategy:**
- M3 buttons handle this automatically.
- For custom elements, use `FocusableActionDetector` or manual `MouseRegion`.

```dart
// ✅ Custom hover effect
class HoverCard extends StatefulWidget { ... }

class _HoverCardState extends State<HoverCard> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      cursor: SystemMouseCursors.click, // Important for web!
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        elevation: _isHovered ? 8 : 1, // Rise up on hover
        transform: Matrix4.translationValues(0, _isHovered ? -4 : 0, 0),
        child: const Card(child: Padding(padding: EdgeInsets.all(16))),
      ),
    );
  }
}
```

## 3. Keyboard Focus (Accessibility & Desktop)

Users navigating with keyboards need to see what element is focused.

**Flutter Strategy:**
- Ensure `Focus` wrappers or built-in Material widgets highlight on focus.
- Tweak the `focusColor` in `ThemeData` if it's not visible enough.

## 4. Overscroll Physics

Different platforms expect different scroll behaviors.

**Flutter Strategy:**
- iOS expects a bouncy effect (`BouncingScrollPhysics`).
- Android expects a glowing/stretching effect (`ClampingScrollPhysics`).
- Flutter handles this by default via `AlwaysScrollableScrollPhysics` delegating to the platform, but ensure you don't override it improperly.

```dart
// ✅ Allow platform default
ListView(
  // Automatically bounces on iOS, stretches on Android
  children: [...],
)

// ⚠️ Force iOS bounce everywhere (sometimes desired for premium feel)
ListView(
  physics: const BouncingScrollPhysics(parent: AlwaysScrollableScrollPhysics()),
  children: [...],
)
```

## 5. Subtle Haptics

Haptic feedback (tiny vibrations) drastically improves the perceived quality of interactions.

**Flutter Strategy:**
- Use `HapticFeedback` from `package:flutter/services.dart`.
- Do not overuse; apply only to significant actions (success, error, toggle).

```dart
import 'package:flutter/services.dart';

// ✅ Light haptic on switch toggle
Switch(
  value: _isActive,
  onChanged: (val) {
    HapticFeedback.lightImpact();
    setState(() => _isActive = val);
  },
)

// ✅ Heavy haptic on success/error
void _showError() {
  HapticFeedback.heavyImpact();
  // show snackbar
}
```

## 6. Meaningful Transitions

State changes should be animated, not instantaneous.

**Flutter Strategy:**
- Use `AnimatedSwitcher` when swapping widgets.
- Use `AnimatedContainer` for size/color changes.

```dart
// ❌ Harsh cut
Widget build(BuildContext context) {
  return isLoading ? CircularProgressIndicator() : DataView();
}

// ✅ Smooth fade transition
Widget build(BuildContext context) {
  return AnimatedSwitcher(
    duration: const Duration(milliseconds: 300),
    child: isLoading 
      ? const CircularProgressIndicator(key: ValueKey('loading')) 
      : const DataView(key: ValueKey('data')),
  );
}
```

---

## Anti-Patterns

❌ **`GestureDetector` for primary buttons** — lacks visual press feedback.
❌ **Instant layout jumps** — when data loads, the UI snaps violently. Use `AnimatedSize` or `AnimatedSwitcher`.
❌ **Missing mouse cursors** — clickable custom elements on web/desktop must show the pointing hand (`SystemMouseCursors.click`).
❌ **Overusing Haptics** — every tap shouldn't vibrate; only state changes or important actions.

---

## Implementation Checklist

- [ ] All clickable elements provide visual feedback (Ripple/Highlight).
- [ ] Web/Desktop targets have hover states and pointer cursors.
- [ ] State changes (loading -> data) are smoothly animated.
- [ ] Significant actions trigger subtle haptic feedback.
- [ ] Keyboard focus states are clearly visible.
- [ ] Scroll views use appropriate platform physics.

---

## Recommended APIs

- `InkWell` / `InkResponse`
- `AnimatedContainer` / `AnimatedSwitcher`
- `HapticFeedback`
- `MouseRegion`
- `SystemMouseCursors`
