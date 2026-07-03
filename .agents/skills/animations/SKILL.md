---
name: animations
description: >
  Implement smooth, 60fps+ animations in Flutter. Covers implicit animations (AnimatedContainer),
  explicit animations (AnimationController), Hero transitions, and physics-based motion.
  Use when adding movement, transitions, or state changes to the UI.
---

# Animations & Motion

## Purpose

Animations in Flutter should feel natural, responsive, and performant (always 60fps or 120fps on pro devices).
A rigid, snapping UI feels broken. However, over-animating or using the wrong animation technique
causes battery drain and frame drops. This skill guides the selection of the correct animation
pattern for the job.

## When to Activate

- Implementing state transitions (e.g., loading to success)
- Building custom interactive widgets (like a toggle switch or expandable card)
- Navigating between screens (page transitions)
- When a user interaction feels abrupt or janky

## When NOT to Activate

- Complex vector graphics animations (use Lottie or Rive instead of Flutter code)
- When the device is in "Reduce Motion" mode (respect accessibility settings)

---

## 1. Implicit Animations (The Default Choice)

For 80% of UI needs, use Implicit Animations. You just change a value, and Flutter animates the transition.
No `AnimationController` needed.

```dart
// ✅ Simple AnimatedContainer
class _MyWidgetState extends State<MyWidget> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => setState(() => _expanded = !_expanded),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOutCubic, // Always use a curve!
        height: _expanded ? 200 : 60,
        color: _expanded ? Colors.blue : Colors.grey,
        child: const Text('Tap to expand'),
      ),
    );
  }
}
```

**Common Implicit Widgets:**
- `AnimatedContainer` (size, color, border, shadow)
- `AnimatedOpacity` (fade in/out)
- `AnimatedPadding` / `AnimatedPositioned`
- `AnimatedAlign`

---

## 2. AnimatedSwitcher (Widget Swapping)

When the entire widget tree changes (e.g., showing a loading spinner, then showing a list), use `AnimatedSwitcher`.

```dart
// ✅ Smooth cross-fade between states
AnimatedSwitcher(
  duration: const Duration(milliseconds: 300),
  // Optional: Custom transition (default is fade)
  transitionBuilder: (child, animation) => FadeTransition(
    opacity: animation,
    child: ScaleTransition(scale: animation, child: child),
  ),
  // IMPORTANT: The key must change for the animation to trigger
  child: isLoading 
    ? const CircularProgressIndicator(key: ValueKey('loading'))
    : DataList(key: ValueKey('data'), data: myData),
)
```

---

## 3. Explicit Animations (AnimationController)

Use when you need to *control* the animation: pause, reverse, repeat, or animate multiple properties simultaneously.

```dart
// ✅ Explicit Animation
class _SpinningIconState extends State<SpinningIcon> with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(); // Control: repeat forever
  }

  @override
  void dispose() {
    _controller.dispose(); // CRITICAL: Always dispose controllers
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // RotationTransition handles the rebuilding automatically
    return RotationTransition(
      turns: _controller,
      child: const Icon(Icons.sync),
    );
  }
}
```

---

## 4. TweenAnimationBuilder (The Middle Ground)

When you need a custom property animated but don't want the boilerplate of an `AnimationController`.

```dart
// ✅ Animate a double value without a controller
TweenAnimationBuilder<double>(
  tween: Tween<double>(begin: 0, end: targetValue),
  duration: const Duration(milliseconds: 500),
  builder: (context, value, child) {
    return Transform.scale(
      scale: value,
      child: child, // Pass the static child here to avoid rebuilding it!
    );
  },
  child: const ExpensiveWidget(), // This won't rebuild every frame
)
```

---

## 5. Hero Animations (Screen Transitions)

Animate a widget seamlessly from one screen to another.

```dart
// Screen A
Hero(
  tag: 'product-image-${product.id}', // Must be unique and match Screen B
  child: Image.network(product.imageUrl),
)

// Screen B
Hero(
  tag: 'product-image-${product.id}',
  child: Image.network(product.imageUrl),
)
```

---

## 6. Physics-Based Animation (Springs)

Material Design 3 heavily relies on spring physics rather than strict durations.

```dart
// ✅ Spring-based physics simulation
final springSimulation = SpringSimulation(
  const SpringDescription(mass: 1, stiffness: 100, damping: 10),
  0, // start
  1, // end
  0, // velocity
);
_controller.animateWith(springSimulation);
```

---

## Anti-Patterns

❌ **Calling `setState` in `addListener`** — Using `_controller.addListener(() => setState(() {}))` rebuilds the *entire* widget every frame. Use `AnimatedBuilder` or specific transitions (`FadeTransition`, `RotationTransition`) instead.
❌ **Linear Animations** — Never use `Curves.linear` for UI movement. It feels robotic. Use `Curves.easeOut`, `Curves.easeInOut`, or spring curves.
❌ **Long Durations** — UI animations should be fast. 200ms - 400ms is the sweet spot. Anything over 500ms feels sluggish unless it's a massive layout change.
❌ **Forgetting `dispose()`** — `AnimationController` must be disposed, otherwise memory leaks occur.
❌ **Not using `child` parameter** — In `AnimatedBuilder` or `TweenAnimationBuilder`, put the static part of your UI in the `child` parameter so it doesn't rebuild 60 times a second.

---

## Implementation Checklist

- [ ] Implicit animations (`AnimatedX` widgets) are used as the first choice.
- [ ] Explicit animations (`AnimationController`) are properly disposed.
- [ ] `AnimatedSwitcher` widgets use unique `ValueKey`s on their children.
- [ ] Curves are applied to all implicit animations (no default linear motion).
- [ ] `AnimatedBuilder` uses the `child` parameter for static sub-trees to optimize frame rates.
- [ ] Durations are kept short and punchy (200-400ms).

---

## Recommended Packages

- `flutter_animate: ^4.0.0` — Incredible package for chaining animations easily (`Text("Hello").animate().fade().slide()`).
- `lottie: ^3.1.0` — For complex, designer-created vector animations.

---

## References

- [Flutter Animation Decision Tree](https://docs.flutter.dev/ui/animations)
- [Implicit Animations](https://docs.flutter.dev/ui/animations/implicit)
- [Material Motion Guidelines](https://m3.material.io/styles/motion/overview)
