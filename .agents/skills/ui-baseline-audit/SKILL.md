---
name: ui-baseline-audit
description: >
  Quickly deslop UI code by fixing spacing, hierarchy, typography, and small layout issues. 
  Run technical UI quality audits across accessibility, WCAG contrast, and alignment.
---

# UI Baseline & Quality Audit

## Purpose

Inspired by `ibelick/baseline-ui` and `pbakaus/audit` from ui-skills.com, this skill acts as an 
automated "Design QA" pass. Before finalizing a screen, the AI must run a baseline audit to 
ensure the code doesn't contain layout thrashing, accessibility failures, or alignment bugs.

## When to Activate

- When refactoring an existing, messy screen
- During Code Review (`code-review` skill) specifically for the Presentation layer
- When the UI looks "off" but the developer isn't sure why

---

## 1. The Optical Alignment Check

Mathematical alignment often looks optically wrong.

- **Icons next to Text:** Icons usually need to be pushed slightly down (e.g., `padding: EdgeInsets.only(top: 2)`) to optically align with the baseline of text.
- **Corner Radii:** If a card has `borderRadius: 16`, and an image inside it touches the edges, the image must have `borderRadius: 16 - padding`. Otherwise, the corners look thick and broken.

```dart
// ✅ Correct nested radii
Container(
  padding: const EdgeInsets.all(8),
  decoration: BoxDecoration(
    borderRadius: BorderRadius.circular(16), // Outer radius
  ),
  child: ClipRRect(
    borderRadius: BorderRadius.circular(8), // Inner radius (16 - 8)
    child: Image.network(...),
  ),
)
```

---

## 2. Accessibility & Contrast Audit (WCAG)

- **Color Contrast:** Text must have a 4.5:1 contrast ratio against its background. Do not put light grey text on a white background.
- **Touch Targets:** Any clickable element must be at least 48x48 logical pixels. Wrap small icons in a `Padding` or `IconButton`.
- **Semantics:** Meaningful images must have `semanticLabel`. Decorative images should be explicitly excluded from screen readers if necessary.

---

## 3. The "Cramped Layout" Fix

If a layout feels cramped, apply the **Whitespace Multiplier Rule**:

1. Find the padding between the outer edge of the screen and the card (`OuterPadding`).
2. The padding *inside* the card (`InnerPadding`) should ideally be equal to or slightly less than `OuterPadding`.
3. The spacing between elements *inside* the card (`ElementSpacing`) should be exactly half of `InnerPadding`.

**Example:**
- Screen Padding: `24`
- Card Inner Padding: `24`
- Spacing between Text and Button in Card: `12`

---

## 4. The Overflow & Edge Case Audit

Design for the worst-case scenario.

- **Long Text:** What happens if the user's name is "Abdelrahman Mohammed Al-Faisal"? Does the row throw a RenderFlex Overflow?
  *Fix:* Wrap text in `Expanded` or use `TextOverflow.ellipsis`.
- **Translations/RTL:** Ensure `Row` layouts make sense when flipped horizontally for Arabic. Use `start`/`end` instead of `left`/`right`.

---

## Implementation Checklist (For the AI Auditor)

- [ ] Nested border radii are mathematically correct (Inner = Outer - Padding).
- [ ] Text and icons are optically aligned on their baselines.
- [ ] Minimum touch targets (48x48) are respected.
- [ ] All `Row` widgets handling text are protected against RenderFlex overflows using `Expanded` or `Flexible`.
- [ ] Spacing follows a strict rhythm (e.g., Screen: 24, Card: 16, Inner elements: 8).
