---
name: spacing-system
description: >
  Implement a consistent 4dp/8dp grid spacing system in Flutter. Covers consistent padding,
  SizedBox patterns, edge insets, and avoiding magic numbers for margins. Use when laying
  out UI elements to ensure visual harmony.
---

# Spacing System

## Purpose

Arbitrary, hardcoded spacing (`height: 11`, `padding: EdgeInsets.all(15)`) creates a messy,
unprofessional UI. A strict spacing system based on a mathematical grid (usually 4dp or 8dp)
creates rhythm, vertical cadence, and visual harmony. This skill enforces the 8-point grid
system across the Flutter application.

## When to Activate

- Defining padding or margins for any widget
- Spacing out elements in a `Column` or `Row`
- Reviewing UI code for visual consistency
- Refactoring messy layouts

## When NOT to Activate

- Creating 1-pixel borders or dividers (which use `1.0` or `0.5`)
- When matching a strict, non-standard design spec (though you should question the spec)

---

## 1. The 8-Point Grid (and 4-point half-steps)

All spacing, padding, and margins must be multiples of 8 (or 4 for tight spaces).

**The Scale:**
- `4` (Extra Small — tight gaps inside components)
- `8` (Small — standard gap between related items)
- `12` (Small-Medium — alternative half-step)
- `16` (Medium — standard padding for containers/screens)
- `24` (Large — separation between distinct sections)
- `32` (Extra Large — major section breaks)
- `48` (Huge — massive whitespace, empty states)
- `64` (Giant)

**Never use:** `5, 10, 15, 20` (these are decimal-based, not grid-based).

---

## 2. Applying the System in Flutter

### Using Constants (Recommended)

Define a core spacing class to enforce the grid and avoid magic numbers.

```dart
// core/theme/app_spacing.dart
class AppSpacing {
  static const double xs = 4.0;
  static const double sm = 8.0;
  static const double md = 16.0;
  static const double lg = 24.0;
  static const double xl = 32.0;
  static const double xxl = 48.0;
}

// core/theme/app_insets.dart
class AppInsets {
  static const EdgeInsets allSm = EdgeInsets.all(AppSpacing.sm);
  static const EdgeInsets allMd = EdgeInsets.all(AppSpacing.md);
  
  static const EdgeInsets screen = EdgeInsets.symmetric(
    horizontal: AppSpacing.md,
    vertical: AppSpacing.lg,
  );
}
```

### Spacing in Columns and Rows

Prefer `SizedBox` with constant height/width or the `Gap` package over wrapping everything in `Padding`.

```dart
// ✅ Using SizedBox with grid constants
Column(
  crossAxisAlignment: CrossAxisAlignment.start,
  children: [
    Text('Title'),
    const SizedBox(height: AppSpacing.sm), // 8.0
    Text('Subtitle'),
    const SizedBox(height: AppSpacing.lg), // 24.0
    Button(),
  ],
)
```

**Alternative: The `gap` package** (highly recommended for modern Flutter)
```yaml
dependencies:
  gap: ^3.0.0
```
```dart
// ✅ Using Gap (automatically knows whether it's in a Row or Column)
Column(
  children: [
    Text('Title'),
    const Gap(AppSpacing.sm), // Replaces SizedBox(height: ...)
    Text('Subtitle'),
  ],
)
```

---

## 3. List Separators

Always use `ListView.separated` instead of adding padding to individual items.

```dart
// ✅ Consistent list spacing
ListView.separated(
  padding: AppInsets.screen, // Outer padding
  itemCount: items.length,
  separatorBuilder: (context, index) => const SizedBox(height: AppSpacing.md), // 16.0
  itemBuilder: (context, index) => ItemCard(item: items[index]),
)

// ❌ Anti-pattern: Padding on the item itself
ListView.builder(
  itemCount: items.length,
  itemBuilder: (context, index) => Padding(
    padding: const EdgeInsets.only(bottom: 16), // Leaves trailing padding at the end!
    child: ItemCard(item: items[index]),
  ),
)
```

---

## 4. Padding vs Margin

Flutter's `Container` supports both `padding` (inside) and `margin` (outside).
**Rule of thumb:** Prefer `Padding` widget or `padding` property. Control external spacing using `SizedBox`/`Gap` in the parent layout. This makes components more reusable.

```dart
// ❌ Hard to reuse because it forces external margins
class UserCard extends StatelessWidget {
  Widget build(BuildContext context) => Container(
    margin: EdgeInsets.all(16), // Parent can't override this easily!
    child: ...,
  );
}

// ✅ Highly reusable, parent decides external spacing
class UserCard extends StatelessWidget {
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.all(16), // Internal padding is fine
    child: ...,
  );
}
```

---

## Anti-Patterns

❌ **Magic numbers:** `SizedBox(height: 17)` — breaks the grid.
❌ **Decimal-based spacing:** `EdgeInsets.all(10)` or `15` — use 8 or 16 instead.
❌ **Trailing padding in lists:** Wrapping the last item in a list with bottom padding. Use `ListView.separated` or `SliverPadding`.
❌ **Inconsistent screen edges:** Screen A has 16px horizontal padding, Screen B has 20px. Use a shared `AppInsets.screen` constant.

---

## Implementation Checklist

- [ ] All padding and spacing values are multiples of 8 (or 4).
- [ ] No magic numbers used for `height` or `width` spacing; constants used instead.
- [ ] `ListView.separated` used for lists to manage inner spacing cleanly.
- [ ] Shared components do not have hardcoded outer margins.
- [ ] Screen edge padding is consistent across the entire app.

---

## References

- [Material Design Layout & Spacing](https://m3.material.io/foundations/layout/understanding-layout)
- [The 8-Point Grid System](https://spec.fm/specifics/8-pt-grid)
- [gap package](https://pub.dev/packages/gap)
