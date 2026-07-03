---
name: ui-design
description: >
  Apply professional UI/UX design principles to Flutter screens. Covers visual hierarchy,
  layout composition, whitespace, and cognitive load reduction. Use when building new
  screens to ensure they look premium and avoid "developer-designed" aesthetics.
---

# UI Design Principles

## Purpose

A technically perfect app with poor UI design will feel cheap and untrustworthy. This skill bridges
the gap between software engineering and visual design, translating design concepts into Flutter
layout strategies. It ensures apps feel premium, intentional, and user-friendly, avoiding the
dreaded "generic AI" or "developer-art" look.

## When to Activate

- Translating wireframes or requirements into Flutter code
- Designing a screen from scratch without a designer
- Reviewing UI code for visual quality
- When an interface feels "cluttered", "dense", or "hard to read"

## When NOT to Activate

- When strict, pixel-perfect Figma designs have already been provided (follow the Figma exactly)

---

## 1. Visual Hierarchy

Guide the user's eye to the most important element first. Size, weight, and color create hierarchy.

**Flutter Strategy:**
```dart
// ✅ Clear Hierarchy
Column(
  crossAxisAlignment: CrossAxisAlignment.start,
  children: [
    // 1. Primary info: Largest, boldest
    Text('Balance', style: Theme.of(context).textTheme.headlineMedium),
    // 2. Secondary info: Subdued color
    Text('\$4,200.00', style: Theme.of(context).textTheme.displayLarge?.copyWith(
      color: Theme.of(context).colorScheme.primary,
    )),
    // 3. Tertiary info: Smallest, lowest contrast
    Text('Updated just now', style: Theme.of(context).textTheme.bodySmall?.copyWith(
      color: Theme.of(context).colorScheme.onSurfaceVariant,
    )),
  ],
)
```

## 2. Whitespace is a Core Component

Amateurs pack things tightly. Professionals let UI breathe.
Whitespace (negative space) groups related items and separates unrelated ones (Gestalt principle of proximity).

**Flutter Strategy:**
- Use a **4dp/8dp grid** for all padding/margins.
- Give edge insets (outer padding) more space than internal item padding.

```dart
// ✅ Outer padding larger than inner spacing
ListView.separated(
  padding: const EdgeInsets.all(24), // Large outer whitespace
  itemCount: items.length,
  separatorBuilder: (_, __) => const SizedBox(height: 16), // Smaller inner whitespace
  itemBuilder: (_, i) => _ListItem(items[i]),
)
```

## 3. Contrast & Legibility

Ensure text is readable and interactive elements stand out.

**Flutter Strategy:**
- Use `onSurfaceVariant` for secondary text, NOT `Colors.grey`.
- Ensure contrast ratio is at least 4.5:1 for normal text.

```dart
// ❌ Hard to read, contrast fails
Container(
  color: Colors.blue,
  child: Text('Click me', style: TextStyle(color: Colors.blueGrey)),
)

// ✅ Accessible, guaranteed by M3 ColorScheme
Container(
  color: Theme.of(context).colorScheme.primaryContainer,
  child: Text(
    'Click me', 
    style: TextStyle(color: Theme.of(context).colorScheme.onPrimaryContainer),
  ),
)
```

## 4. Alignment & Grids

Items should align with each other to create a sense of order. Avoid centering everything.

**Flutter Strategy:**
- Prefer `CrossAxisAlignment.start` for text blocks.
- Center alignment is for empty states or standalone hero elements.

```dart
// ❌ Messy alignment
Column(
  crossAxisAlignment: CrossAxisAlignment.center, // Center makes reading hard
  children: [ Text('Title'), Text('A long description paragraph...') ],
)

// ✅ Clean, readable alignment
Column(
  crossAxisAlignment: CrossAxisAlignment.start, // Left-aligned (or right in RTL)
  children: [ Text('Title'), Text('A long description paragraph...') ],
)
```

## 5. Reducing Cognitive Load

Don't overwhelm the user. Group information into cards or sections.

**Flutter Strategy:**
- Use `Card` or container with `surfaceContainer` color to group related data.
- Hide secondary actions behind a popup menu or on a details screen.

```dart
// ✅ Grouping related data
Card(
  elevation: 0,
  color: Theme.of(context).colorScheme.surfaceContainerHighest,
  child: Padding(
    padding: const EdgeInsets.all(16),
    child: Column(
      children: [ /* Grouped details here */ ],
    ),
  ),
)
```

---

## Premium UI Checkpoints (The "Anti-Slop" Guide)

1. **Borders:** Subtle borders (`width: 1`, color: `outlineVariant`) look more premium than heavy shadows.
2. **Corner Radii:** Use consistent rounding. Inner radii should be slightly smaller than outer radii.
3. **Typography:** Avoid default system fonts if possible; a curated Google Font (e.g., Inter, Outfit, Plus Jakarta Sans) instantly elevates the design.
4. **Icons:** Use consistent icon sets (e.g., `lucide_icons` or unfilled Material icons). Don't mix filled and outlined icons randomly.
5. **Empty States:** Never show a blank screen. Empty states should have an illustration, a message, and a call-to-action.

---

## Anti-Patterns

❌ **The "Box in a Box"** — Too many nested cards and borders creating visual noise. Keep it flat.
❌ **Centered text paragraphs** — Very hard to read. Left-align (or right-align for RTL) multi-line text.
❌ **Too many primary colors** — Only the most important action on the screen should use the solid primary color. Use tonal/outlined for secondary actions.
❌ **Inconsistent padding** — e.g., 10px here, 15px there. Stick to the 8px multiplier (8, 16, 24, 32).

---

## Implementation Checklist

- [ ] Does the screen have a clear focal point? (Hierarchy)
- [ ] Is padding consistent and based on an 8dp grid? (Whitespace)
- [ ] Are related elements grouped visually? (Proximity)
- [ ] Is text contrast accessible? (Contrast)
- [ ] Are interactive elements (buttons, links) visually distinct? (Affordance)
- [ ] Is the primary action obvious? (Call to Action)

---

## References

- [Refactoring UI (Book/Concepts)](https://www.refactoringui.com/)
- [Material Design 3 Layout](https://m3.material.io/foundations/layout/understanding-layout)
- [Law of Proximity in UX](https://lawsofux.com/law-of-proximity/)
