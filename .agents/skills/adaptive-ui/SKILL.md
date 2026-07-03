---
name: adaptive-ui
description: >
  Build interfaces that adapt their entire layout paradigm based on the platform and form factor.
  Covers canonical layouts, NavigationRail vs BottomNavigationBar, and split-screen patterns.
  Use when scaling a mobile app to tablet, desktop, or web.
---

# Adaptive UI

## Purpose

While *Responsive Design* focuses on making a screen stretch and squeeze without breaking,
*Adaptive UI* focuses on changing the fundamental layout paradigm based on the device class.
A stretched-out mobile UI looks terrible on an iPad or Desktop monitor. This skill teaches
how to implement Material 3 Canonical Layouts for true multi-platform support.

## When to Activate

- Designing an app that targets Tablet (iPad), Web, or Desktop in addition to Mobile
- Converting a mobile-only app to support large screens
- Deciding on global navigation structures

## When NOT to Activate

- When building an app exclusively locked to mobile portrait mode

---

## 1. The Core Paradigm Shift

| Device Class | Screen Width | Navigation Pattern | Content Layout |
|--------------|--------------|--------------------|----------------|
| **Compact** (Phone) | < 600dp | Bottom Navigation Bar | Single Column, lists |
| **Medium** (Tablet) | 600dp - 840dp | Navigation Rail (Left side) | Split View (Master/Detail), Grids |
| **Expanded** (Desktop) | > 840dp | Permanent Drawer (Left side) | Multi-column, complex dashboards |

---

## 2. Adaptive Navigation

Do not use `BottomNavigationBar` on desktop/tablet. It wastes horizontal space and forces users to look down.

**Flutter Strategy:** Use an Adaptive Scaffold approach.

```dart
// ✅ Adaptive Navigation Structure
class AdaptiveNavigationShell extends StatelessWidget {
  const AdaptiveNavigationShell({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;

    if (width >= 840) {
      // Expanded (Desktop) -> Permanent Drawer
      return Scaffold(
        body: Row(
          children: [
            const CustomNavigationDrawer(),
            Expanded(child: child),
          ],
        ),
      );
    } else if (width >= 600) {
      // Medium (Tablet) -> Navigation Rail
      return Scaffold(
        body: Row(
          children: [
            const CustomNavigationRail(),
            Expanded(child: child),
          ],
        ),
      );
    } else {
      // Compact (Phone) -> Bottom Navigation
      return Scaffold(
        body: child,
        bottomNavigationBar: const CustomBottomBar(),
      );
    }
  }
}
```

*Note: The `flutter_adaptive_scaffold` package handles this exact pattern out of the box.*

---

## 3. Canonical Layouts (M3)

Material 3 defines standard layout structures for large screens.

### A. List-Detail (Master-Detail)
On phones, tapping a list item pushes a new screen. On tablets, the list stays on the left, and the details appear on the right.

```dart
// ✅ Split View Logic
Widget build(BuildContext context) {
  final isWide = MediaQuery.sizeOf(context).width >= 600;

  if (isWide) {
    return Row(
      children: [
        SizedBox(
          width: 300,
          child: ItemList(onSelect: (item) => setState(() => selected = item)),
        ),
        const VerticalDivider(width: 1),
        Expanded(
          child: selected == null 
            ? const EmptyState() 
            : ItemDetails(item: selected!),
        ),
      ],
    );
  } else {
    // Mobile: Just show the list, navigation handles the detail screen
    return ItemList(
      onSelect: (item) => context.push('/details/${item.id}'),
    );
  }
}
```

### B. Supporting Pane
Used for side panels, filters, or properties. On mobile, this usually becomes a `BottomModalSheet`. On desktop, it's a fixed pane on the right side.

### C. Feed (Grids)
On mobile, a single column list. On tablet/desktop, it should dynamically change to a grid or masonry layout.

```dart
// ✅ Adaptive Grid
GridView.builder(
  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
    // Calculate columns based on width
    crossAxisCount: MediaQuery.sizeOf(context).width > 800 ? 4 : 2,
    crossAxisSpacing: 16,
    mainAxisSpacing: 16,
  ),
  itemBuilder: (context, index) => FeedItem(),
)
```

---

## 4. Platform-Specific UI (Optional but polished)

While Flutter renders the same everywhere, sometimes you *want* to adapt to the host OS conventions (e.g., Apple switches vs Material switches).

```dart
// ✅ Adaptive Switch
Switch.adaptive(
  value: _isActive,
  onChanged: (val) => setState(() => _isActive = val),
)
// Renders CupertinoSwitch on iOS/macOS, Material Switch on Android/Windows
```

Use `.adaptive()` constructors where available (`Slider.adaptive()`, `CircularProgressIndicator.adaptive()`).

---

## Anti-Patterns

❌ **Stretched Mobile UI** — A text field that is 1000px wide on a desktop monitor is unreadable and looks unprofessional. Constrain maximum widths (e.g., `Center(child: ConstrainedBox(constraints: BoxConstraints(maxWidth: 600), ...))`).
❌ **Bottom Navigation on Desktop** — Wastes space and violates desktop UX conventions.
❌ **`Platform.isIOS` checks for UI layout** — Do not base *layout* on the OS (Platform). Base it on the *available space* (`MediaQuery` width). An iPad and an iPhone are both `isIOS`, but require completely different layouts.

---

## Implementation Checklist

- [ ] The root navigation structure adapts (BottomBar for mobile, Rail/Drawer for tablet/desktop).
- [ ] List/Detail views switch from push-navigation to split-screen on wide devices.
- [ ] Text content blocks are constrained to a maximum readable width (usually ~600-700px).
- [ ] Grids dynamically adjust column count based on available width.
- [ ] `.adaptive()` constructors are used for basic input controls (switches, sliders) if native feel is desired.
- [ ] Layout decisions are based on screen width, NOT `Platform.isX` variables.

---

## Recommended Packages

- `flutter_adaptive_scaffold: ^0.3.0` — Official Flutter package for implementing M3 adaptive canonical layouts.

---

## References

- [Material 3 Adaptive Design](https://m3.material.io/foundations/adaptive-design/overview)
- [Flutter Adaptive Apps Guide](https://docs.flutter.dev/ui/adaptive)
