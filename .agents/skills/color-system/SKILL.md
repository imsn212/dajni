---
name: color-system
description: >
  Implement a professional, semantic color system in Flutter using Material 3 ColorScheme.
  Covers surface tones, dark/light mode compatibility, contrast ratios, and avoiding
  hardcoded colors. Use when styling widgets or creating themes.
---

# Color System

## Purpose

A hardcoded, inconsistent color palette makes an app look cheap and breaks entirely when dark mode
is toggled. A semantic color system (like Material 3's `ColorScheme`) maps colors to *roles*
(e.g., primary, surface, error) rather than *values* (e.g., blue, white, red). This ensures
accessibility, consistent contrast, and seamless dark mode support.

## When to Activate

- Styling any UI widget (Containers, Text, Buttons, Icons)
- Setting up the app's `ThemeData`
- Refactoring UI code that relies on `Colors.xxx` constants
- Implementing dark mode support

## When NOT to Activate

- Defining brand colors in the central theme file (values must be defined somewhere)
- Game development in Flutter where colors are tied to specific sprites/entities

---

## 1. The Semantic Roles (M3)

Never ask "What color should this be?" Ask "What role does this play?"

### Primary, Secondary, Tertiary
- **Primary:** The main brand color. Used for the most prominent actions (FABs, primary buttons, active states).
- **Secondary:** Used for less prominent elements, filters, or alternative actions.
- **Tertiary:** Used for contrasting accents that need to stand out from primary/secondary.

### Surfaces (Backgrounds)
M3 replaces the old "elevation shadows" with "surface tints".
- **`surface`:** The absolute background of the page.
- **`surfaceContainerLowest` to `surfaceContainerHighest`:** Backgrounds for cards, dialogs, and sheets. Higher containers have more emphasis (slightly darker in light mode, lighter in dark mode).

### "On" Colors (Text & Icons)
If a container is `primary`, the text inside it MUST be `onPrimary`.
If a container is `surface`, the text MUST be `onSurface` or `onSurfaceVariant`.

```dart
// ✅ Guaranteed contrast
Container(
  color: colorScheme.primaryContainer,
  child: Icon(Icons.check, color: colorScheme.onPrimaryContainer),
)
```

---

## 2. Generating the Scheme

Use `ColorScheme.fromSeed` to generate a mathematically sound, accessible palette from a single brand color.

```dart
// ✅ The modern way to define colors
final lightScheme = ColorScheme.fromSeed(
  seedColor: const Color(0xFF006B5E), // Brand color
  brightness: Brightness.light,
);

final darkScheme = ColorScheme.fromSeed(
  seedColor: const Color(0xFF006B5E),
  brightness: Brightness.dark,
);
```

---

## 3. Custom Color Extensions (For non-M3 colors)

Sometimes the M3 semantic roles aren't enough (e.g., you need a specific "Success" green or "Warning" yellow that isn't the primary/secondary color). Do not hardcode them. Use `ThemeExtension`.

```dart
// 1. Define the extension
class CustomColors extends ThemeExtension<CustomColors> {
  const CustomColors({required this.success, required this.warning});
  final Color success;
  final Color warning;

  @override
  ThemeExtension<CustomColors> copyWith({Color? success, Color? warning}) {
    return CustomColors(
      success: success ?? this.success,
      warning: warning ?? this.warning,
    );
  }

  @override
  ThemeExtension<CustomColors> lerp(ThemeExtension<CustomColors>? other, double t) {
    if (other is! CustomColors) return this;
    return CustomColors(
      success: Color.lerp(success, other.success, t)!,
      warning: Color.lerp(warning, other.warning, t)!,
    );
  }
}

// 2. Add to ThemeData
final theme = ThemeData(
  useMaterial3: true,
  colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
  extensions: [
    CustomColors(
      success: Colors.green.shade600, // Light mode
      warning: Colors.orange.shade600,
    ),
  ],
);

// 3. Use in UI
final customColors = Theme.of(context).extension<CustomColors>()!;
Container(color: customColors.success)
```

---

## 4. Alpha / Opacity Safely

Instead of `Color.withOpacity()`, prefer the specific variant colors provided by M3 (like `primaryContainer` instead of `primary.withOpacity(0.1)`). If you must use opacity, use it via the theme.

```dart
// ✅ M3 approach to faint backgrounds
Container(color: colorScheme.primaryContainer)

// ❌ Legacy approach
Container(color: colorScheme.primary.withOpacity(0.1))
```

---

## Anti-Patterns

❌ **Hardcoded `Colors.grey[300]`** — Breaks completely in dark mode (it remains light grey). Use `colorScheme.surfaceContainerHigh` or `colorScheme.outlineVariant`.
❌ **`Colors.white` for backgrounds** — Use `colorScheme.surface`. White is blinding in dark mode.
❌ **`Colors.black` for text** — Use `colorScheme.onSurface`. Pure black (#000000) causes eye strain; `onSurface` is usually a very dark grey.
❌ **Not matching "On" colors** — Putting `onSurface` text inside a `primary` container. It might be unreadable if `primary` is dark and `onSurface` is dark.

---

## Implementation Checklist

- [ ] All colors in UI files are accessed via `Theme.of(context).colorScheme`.
- [ ] No `Colors.x` constants are used in widget `build()` methods.
- [ ] Text and icons always use the corresponding `onX` color of their background.
- [ ] Custom brand or status colors are implemented via `ThemeExtension`.
- [ ] App can switch to Dark Mode without any text becoming unreadable or invisible.

---

## References

- [Material 3 Color System](https://m3.material.io/styles/color/overview)
- [ThemeExtension API](https://api.flutter.dev/flutter/material/ThemeExtension-class.html)
