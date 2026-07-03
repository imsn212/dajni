---
name: design-system
description: >
  Build a reusable component library and design system in Flutter using ThemeExtension
  and shared widgets. Use when standardizing UI components (buttons, inputs, cards) across
  a large application to ensure consistency and single-source-of-truth updates.
---

# Design System Implementation

## Purpose

A design system guarantees visual consistency across a codebase. Instead of every developer
building their own button or text field with slightly different padding, the team relies on a
centralized library of "Tokens" (colors, spacing, typography) and "Components" (AppButton,
AppTextField). This accelerates development and makes global design changes trivial.

## When to Activate

- Setting up the `shared/widgets/` directory for a new project
- Refactoring multiple slightly different buttons/cards into a single reusable component
- Implementing a custom design language that deviates from standard Material 3
- Defining custom colors or metrics via `ThemeExtension`

## When NOT to Activate

- For feature-specific widgets that won't be reused anywhere else (keep those in the feature folder)

---

## 1. Design Tokens (ThemeExtension)

Design tokens are the smallest atomic units (colors, shadows, border radii).
While M3 provides a great baseline, you often need custom tokens. Use `ThemeExtension`.

```dart
// core/theme/app_metrics.dart
class AppMetrics extends ThemeExtension<AppMetrics> {
  const AppMetrics({
    this.radiusSmall = 8.0,
    this.radiusMedium = 16.0,
    this.radiusLarge = 24.0,
    this.borderWidth = 1.0,
  });

  final double radiusSmall;
  final double radiusMedium;
  final double radiusLarge;
  final double borderWidth;

  @override
  ThemeExtension<AppMetrics> copyWith({...}) { ... }

  @override
  ThemeExtension<AppMetrics> lerp(ThemeExtension<AppMetrics>? other, double t) { ... }
}

// Usage in widget:
final metrics = Theme.of(context).extension<AppMetrics>()!;
Container(
  decoration: BoxDecoration(
    borderRadius: BorderRadius.circular(metrics.radiusMedium),
  ),
);
```

---

## 2. Component Abstraction

Wrap Material widgets to enforce your app's specific design rules and defaults.
Never expose every single property of the underlying widget.

```dart
// ❌ Bad Design System Component (Exposes too much, no consistency)
class AppButton extends StatelessWidget {
  const AppButton({this.color, this.padding, this.borderRadius, ...}); // Too flexible!
}

// ✅ Good Design System Component (Enforces consistency via Variants)
enum AppButtonVariant { primary, secondary, outline, text }

class AppButton extends StatelessWidget {
  const AppButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.variant = AppButtonVariant.primary,
    this.isLoading = false,
    this.icon,
  });

  final String label;
  final VoidCallback? onPressed;
  final AppButtonVariant variant;
  final bool isLoading;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    // Implementation abstracts away the Material widgets
    // It maps AppButtonVariant to FilledButton, OutlinedButton, etc.
    // It handles the isLoading state consistently.
    
    if (isLoading) {
      return const _LoadingButton();
    }
    
    return switch (variant) {
      AppButtonVariant.primary => FilledButton.icon(
          onPressed: onPressed,
          icon: icon != null ? Icon(icon) : const SizedBox.shrink(),
          label: Text(label),
        ),
      AppButtonVariant.secondary => FilledButton.tonalIcon(...),
      AppButtonVariant.outline => OutlinedButton.icon(...),
      AppButtonVariant.text => TextButton.icon(...),
    };
  }
}
```

---

## 3. Data Display Components

Create standardized wrappers for common display patterns.

**The AppCard:**
```dart
// shared/widgets/app_card.dart
class AppCard extends StatelessWidget {
  const AppCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16.0),
    this.onTap,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      color: Theme.of(context).colorScheme.surfaceContainerLow,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(
          color: Theme.of(context).colorScheme.outlineVariant,
        ),
      ),
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: padding,
          child: child,
        ),
      ),
    );
  }
}
```

---

## 4. Documentation is Crucial

A design system is useless if developers don't know the components exist.
Always document shared components with DartDoc.

```dart
/// A standardized primary action button.
/// 
/// Automatically handles the [isLoading] state by showing a spinner and
/// disabling interactions.
/// 
/// Example:
/// ```dart
/// AppButton(
///   label: 'Submit',
///   onPressed: () => submitData(),
///   isLoading: _isSubmitting,
/// )
/// ```
class AppButton extends StatelessWidget { ... }
```

---

## Anti-Patterns

❌ **Building custom components from scratch using `GestureDetector`** — You lose accessibility, hover states, and ripples. Always wrap existing Material widgets (`FilledButton`, `Card`) instead of rebuilding them with `Container` + `GestureDetector`.
❌ **Passing raw `TextStyle` to components** — Components should derive their text styles from `Theme.of(context).textTheme`.
❌ **Too many variants** — If your `AppButtonVariant` has 15 options, your design system is broken. Push back on design inconsistencies.
❌ **Putting business logic in shared components** — `AppButton` should not know about `AuthService`.

---

## Implementation Checklist

- [ ] Custom design tokens (metrics, specific brand colors) defined in `ThemeExtension`.
- [ ] Core interactive components (`AppButton`, `AppTextField`) abstract away Material defaults.
- [ ] Components enforce design constraints using `enum` variants (Primary, Secondary).
- [ ] Shared components are placed in `lib/shared/widgets/`.
- [ ] Shared components contain ZERO business logic or feature-specific state.
- [ ] All shared components are documented with DartDoc examples.

---

## References

- [Flutter ThemeExtension](https://api.flutter.dev/flutter/material/ThemeExtension-class.html)
- [Material 3 Design System](https://m3.material.io/)
