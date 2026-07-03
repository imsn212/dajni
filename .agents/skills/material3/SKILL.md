---
name: material3
description: >
  Apply Material Design 3 (M3) principles to Flutter apps. Covers ThemeData setup,
  ColorScheme.fromSeed, dynamic color, and M3 specific components. Use when designing
  the app's core theme or modernizing an older M2 app.
---

# Material 3 Design System

## Purpose

Material 3 (M3) is the official design language for Flutter. It moves away from hardcoded primary
and accent colors toward a dynamic, tonal palette system. It features updated typography, softer
shapes, elevation via surface tints rather than just shadows, and adaptive layouts. Adhering to
M3 guarantees accessible contrast ratios and a modern look.

## When to Activate

- Initializing the `ThemeData` for a new app
- Migrating an older app to modern UI standards
- Fixing contrast or accessibility issues related to colors
- Choosing which built-in Flutter widget to use (e.g., `NavigationBar` vs `BottomNavigationBar`)

## When NOT to Activate

- When building an iOS-specific app using strictly Cupertino widgets
- When implementing a highly custom design system that intentionally ignores Material guidelines

---

## 1. The Core Theme Setup

M3 should always be explicitly enabled (though it is default in modern Flutter).
Use `ColorScheme.fromSeed` to automatically generate a cohesive, accessible palette.

```dart
// core/theme/app_theme.dart

class AppTheme {
  // Define your brand's core color
  static const _seedColor = Color(0xFF6750A4);

  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(
        seedColor: _seedColor,
        brightness: Brightness.light,
      ),
      // M3 components automatically pick up these colors
    );
  }

  static ThemeData get darkTheme {
    return ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(
        seedColor: _seedColor,
        brightness: Brightness.dark,
      ),
    );
  }
}
```

---

## 2. Dynamic Color (Android 12+)

To allow the app to adapt to the user's system wallpaper (Monet), use the `dynamic_color` package.

```yaml
dependencies:
  dynamic_color: ^1.7.0
```

```dart
// In main.dart or root widget
Widget build(BuildContext context) {
  return DynamicColorBuilder(
    builder: (lightDynamic, darkDynamic) {
      return MaterialApp(
        theme: ThemeData(
          useMaterial3: true,
          colorScheme: lightDynamic ?? AppTheme.lightTheme.colorScheme,
        ),
        darkTheme: ThemeData(
          useMaterial3: true,
          colorScheme: darkDynamic ?? AppTheme.darkTheme.colorScheme,
        ),
        home: const Home(),
      );
    },
  );
}
```

---

## 3. M3 Color Roles (Never hardcode colors)

M3 uses specific semantic roles. You must use these instead of `Colors.red` or custom hex codes.

| Role | Usage | Text/Icon on top of this uses |
|------|-------|-------------------------------|
| `primary` | Prominent buttons, active states | `onPrimary` |
| `secondary` | Less prominent elements, filters | `onSecondary` |
| `tertiary` | Contrasting accents | `onTertiary` |
| `error` | Validation errors | `onError` |
| `surface` | Background of the app | `onSurface` |
| `surfaceContainer` | Background of cards/dialogs | `onSurface` |
| `outline` | Borders and dividers | N/A |

**Usage in Code:**
```dart
// ✅ Correct M3 usage
Container(
  color: Theme.of(context).colorScheme.surfaceContainer,
  child: Text(
    'Hello',
    style: TextStyle(color: Theme.of(context).colorScheme.onSurface),
  ),
)

// ❌ Anti-pattern (breaks dark mode, ignores theme)
Container(
  color: Colors.white,
  child: Text('Hello', style: TextStyle(color: Colors.black)),
)
```

---

## 4. M3 Component Equivalents

Always prefer the M3 versions of widgets.

| M2 Component (Avoid) | M3 Component (Prefer) | Notes |
|----------------------|-----------------------|-------|
| `RaisedButton` | `FilledButton` | High emphasis |
| `OutlineButton` | `OutlinedButton` | Medium emphasis |
| `FlatButton` | `TextButton` | Low emphasis |
| `BottomNavigationBar` | `NavigationBar` | Taller, pill-shaped indicators |
| `AppBar` (shadowed) | `AppBar` (scrolled under) | Uses surface tint instead of shadow |
| `Card` (high elevation) | `Card` (tonal/outlined) | Elevation is now primarily color-based |
| `FloatingActionButton` | `FloatingActionButton` | Now square with rounded corners (squircle) |

---

## 5. Elevation & Surface Tints

M3 reduces reliance on drop shadows. Instead, it uses "Surface Tints" (mixing the primary color into the surface color) to indicate elevation.

```dart
// Elevation 0-5. Notice how the color shifts slightly rather than casting a huge shadow.
Card(
  elevation: 1, // Subtle tint
  child: Padding(...),
)
```

---

## Anti-Patterns

❌ **Using `Colors.x` constants** — Always use `Theme.of(context).colorScheme`.
❌ **Hardcoding dark mode colors** — Let `ColorScheme.fromSeed(brightness: Brightness.dark)` handle it.
❌ **Mixing M2 and M3 components** — e.g., using `BottomNavigationBar` in a `useMaterial3: true` app looks inconsistent.
❌ **Overusing `elevation` for emphasis** — Use `FilledButton.tonal` or `Card.filled` instead of adding huge shadows.

---

## Implementation Checklist

- [ ] `useMaterial3: true` is set in `ThemeData`.
- [ ] `ColorScheme.fromSeed` is used to generate the palette.
- [ ] `dynamic_color` is implemented if Android 12+ support is desired.
- [ ] All colors are accessed via `Theme.of(context).colorScheme`.
- [ ] Text uses `onPrimary`, `onSurface`, etc., matching its background.
- [ ] M3 components (`NavigationBar`, `FilledButton`) replace legacy equivalents.

---

## References

- [Material 3 for Flutter](https://m3.material.io/develop/flutter)
- [Flutter Material 3 Demo](https://flutter.github.io/samples/web/material_3_demo/)
- [Dynamic Color Package](https://pub.dev/packages/dynamic_color)
