---
name: ui-motion-craft
description: >
  Enhance UX with purposeful animation, micro-interactions, and physics-based motion. 
  Fixes static, lifeless UI by adding tap feedback, scale transitions, and smooth 
  interruptible animations.
---

# UI Motion Craft & Micro-interactions

## Purpose

Derived from the ui-skills.com motion principles (`pbakaus/animate`, `ibelick/fixing-motion-performance`),
this skill ensures that the Flutter UI is never static. An interface should react physically to user
input. Buttons should compress when tapped, modals should spring into view, and transitions should
feel fluid, not linear.

## When to Activate

- Creating custom buttons, cards, or interactive list items
- Implementing screen transitions (Modals, Dialogs, Bottom Sheets)
- When the user complains the app feels "stiff" or "unresponsive"

---

## 1. The "Press" Micro-interaction (Scale)

Default Flutter buttons (ElevatedButton) use a ripple effect. This is standard Material, but to achieve a premium "iOS/Modern Web" feel, elements should physically react (shrink) when pressed.

```dart
// ✅ Premium Scale Button
class BouncingButton extends StatefulWidget {
  final Widget child;
  final VoidCallback onTap;
  
  // ... constructor
}

class _BouncingButtonState extends State<BouncingButton> with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 100),
      reverseDuration: const Duration(milliseconds: 150),
    );
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => _controller.forward(),
      onTapUp: (_) {
        _controller.reverse();
        widget.onTap();
      },
      onTapCancel: () => _controller.reverse(),
      child: ScaleTransition(
        scale: Tween<double>(begin: 1.0, end: 0.95).animate(
          CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic),
        ),
        child: widget.child,
      ),
    );
  }
}
```

---

## 2. Spring Physics (Interruptible Motion)

Linear animations are robotic. Always use curves, preferably Spring physics, for natural motion.

```dart
// ❌ Robotic, stiff
AnimatedContainer(
  duration: Duration(milliseconds: 300),
  curve: Curves.linear, // NEVER USE LINEAR FOR UI
)

// ✅ Natural, fluid
AnimatedContainer(
  duration: Duration(milliseconds: 400),
  curve: Curves.easeOutQuart, // Or Curves.fastOutSlowIn
)
```
*For true physics, use `SpringSimulation` with an `AnimationController`.*

---

## 3. Staggered Entrance Animations

When a list of items loads, they shouldn't just instantly appear. They should slide and fade in, slightly staggered.

```dart
// Using flutter_staggered_animations or writing it manually
// For a manual approach on a ListView item:
TweenAnimationBuilder<double>(
  tween: Tween(begin: 0.0, end: 1.0),
  duration: const Duration(milliseconds: 500),
  curve: Curves.easeOutQuint,
  builder: (context, value, child) {
    return Transform.translate(
      offset: Offset(0, 50 * (1 - value)), // Slides up
      child: Opacity(
        opacity: value, // Fades in
        child: child,
      ),
    );
  },
)
```

---

## 4. State Transition (AnimatedSwitcher)

When an icon changes or a widget swaps, never do it instantly. Cross-fade it.

```dart
// ✅ Smooth swap
AnimatedSwitcher(
  duration: const Duration(milliseconds: 300),
  transitionBuilder: (child, animation) {
    return FadeTransition(
      opacity: animation,
      child: ScaleTransition(scale: animation, child: child),
    );
  },
  child: isFavorite 
      ? Icon(Icons.favorite, key: ValueKey(1), color: Colors.red)
      : Icon(Icons.favorite_border, key: ValueKey(2)),
)
```

---

## Implementation Checklist

- [ ] Interactive elements (Cards, Buttons) have press feedback (Scale or Highlight).
- [ ] No animation uses `Curves.linear`. (Use `easeOutCubic` or similar).
- [ ] Widgets swapping state use `AnimatedSwitcher` to avoid visual jarring.
- [ ] Lists loading for the first time use subtle staggered entrance animations.
