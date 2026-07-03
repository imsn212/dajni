---
name: responsive-design
description: >
  Implement fluid, responsive layouts using LayoutBuilder, MediaQuery, and Flex widgets.
  Covers constraint-based design, breakpoints, and handling keyboard/orientation changes.
  Use when ensuring UI works across mobile phones of all sizes (from iPhone SE to Pro Max).
---

# Responsive Design

## Purpose

Flutter apps run on devices ranging from tiny 4-inch screens to massive desktop monitors.
Hardcoding pixel sizes or assuming a specific screen width guarantees UI overflow errors
(the dreaded yellow/black hazard tape). This skill teaches constraint-based layout techniques
to ensure interfaces flex, wrap, and scale gracefully.

*(Note: For adapting entirely different UI paradigms like NavigationRail vs BottomBar, see the `adaptive-ui` skill).*

## When to Activate

- Designing a layout that must work on different phone sizes
- Fixing a "RenderFlex overflowed by X pixels" error
- Building a UI that involves the keyboard appearing/disappearing
- Dealing with device rotation (portrait vs landscape)

## When NOT to Activate

- When building a strictly desktop-only or fixed-resolution kiosk app

---

## 1. Constraint-Based Layout > Screen-Based Layout

Don't ask "How wide is the screen?" Ask "How much space does this widget have?"

```dart
// ❌ Screen-based (Anti-pattern)
// Fails if this widget is placed inside a smaller side-panel or split screen.
final screenWidth = MediaQuery.sizeOf(context).width;
Container(width: screenWidth * 0.5)

// ✅ Constraint-based (Best Practice)
// Adapts perfectly no matter where it is placed in the widget tree.
LayoutBuilder(
  builder: (context, constraints) {
    return Container(width: constraints.maxWidth * 0.5);
  },
)
```

---

## 2. Flexible & Expanded (The Flex Widgets)

Use `Expanded` and `Flexible` inside `Row` and `Column` to divide available space, rather than calculating exact pixels.

```dart
// ✅ Divide space using Flex values
Row(
  children: [
    Expanded(
      flex: 2, // Takes 2/3 of available space
      child: Container(color: Colors.red),
    ),
    Expanded(
      flex: 1, // Takes 1/3 of available space
      child: Container(color: Colors.blue),
    ),
  ],
)
```

**`Expanded` vs `Flexible`:**
- `Expanded`: FORCES the child to fill the available space.
- `Flexible`: ALLOWS the child to fill the space, but if the child is smaller, it doesn't force it to expand (use `fit: FlexFit.loose`).

---

## 3. Wrap for Overflow Prevention

When you have a row of items (like chips or buttons) that might exceed screen width on smaller devices, use `Wrap` instead of `Row`.

```dart
// ❌ Will overflow on small screens
Row(
  children: [Chip('Action 1'), Chip('Action 2'), Chip('Action 3'), Chip('Action 4')],
)

// ✅ Will wrap to the next line automatically
Wrap(
  spacing: 8, // horizontal gap
  runSpacing: 8, // vertical gap between lines
  children: [Chip('Action 1'), Chip('Action 2'), Chip('Action 3'), Chip('Action 4')],
)
```

---

## 4. Breakpoints

Standardize breakpoints to make global responsive decisions.

```dart
// core/utils/breakpoints.dart
class Breakpoints {
  static const double mobile = 600;
  static const double tablet = 1200;
}

// Extension for easy usage
extension ResponsiveContext on BuildContext {
  bool get isMobile => MediaQuery.sizeOf(this).width < Breakpoints.mobile;
  bool get isTablet => MediaQuery.sizeOf(this).width >= Breakpoints.mobile && 
                       MediaQuery.sizeOf(this).width < Breakpoints.tablet;
  bool get isDesktop => MediaQuery.sizeOf(this).width >= Breakpoints.tablet;
}

// Usage in build():
if (context.isDesktop) {
  return DesktopView();
}
```

---

## 5. Safe Area

Always wrap the top-most level of your screen content (usually inside the `Scaffold` body) with a `SafeArea` to prevent notches, dynamic islands, and home indicators from covering UI.

```dart
// ✅ Prevents UI from rendering under the iPhone notch
Scaffold(
  body: SafeArea(
    child: Column(...),
  ),
)
```

---

## 6. Keyboard Handling

When the keyboard appears, the screen height shrinks. `Scaffold` handles this by default (`resizeToAvoidBottomInset: true`), but scrollable views are required to prevent overflows.

```dart
// ❌ Overflow when keyboard appears
Scaffold(
  body: Column(
    children: [
      Expanded(child: Content()),
      TextField(),
      ElevatedButton(...), // Will cause overflow when keyboard pushes TextField up
    ],
  ),
)

// ✅ Wrapped in SingleChildScrollView
Scaffold(
  body: SingleChildScrollView(
    child: Column(
      children: [
        Content(),
        TextField(),
        ElevatedButton(...),
      ],
    ),
  ),
)
```

---

## Anti-Patterns

❌ **Hardcoded absolute widths/heights** — `Container(width: 400)` will break on a 390px iPhone.
❌ **`MediaQuery.of(context).size` inside lists** — Causes massive performance issues because the entire list rebuilds if anything (even the keyboard) changes the media query. Use `MediaQuery.sizeOf(context)` or `LayoutBuilder`.
❌ **Using `FittedBox` to hide text overflow** — Shrinking text until it's microscopic is terrible UX. Use `TextOverflow.ellipsis` or let the text wrap to a new line.
❌ **Horizontal `Row` for text + icon without `Expanded`** — Long text will overflow. Wrap the `Text` in an `Expanded`.

---

## Implementation Checklist

- [ ] No fixed pixel widths for primary layout containers.
- [ ] `Wrap` is used instead of `Row` for lists of unknown/variable length (like tags).
- [ ] `LayoutBuilder` is used instead of `MediaQuery` for determining available space.
- [ ] Text fields are wrapped in scrollable views to handle keyboard appearance.
- [ ] `SafeArea` wraps the main content to avoid hardware notches/cutouts.
- [ ] Long text in rows is wrapped in `Expanded` or `Flexible` to prevent horizontal overflow.

---

## References

- [Flutter Layout Guidelines](https://docs.flutter.dev/ui/layout)
- [Understanding constraints](https://docs.flutter.dev/ui/layout/constraints)
