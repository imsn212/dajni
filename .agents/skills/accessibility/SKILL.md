---
name: accessibility
description: >
  Implement WCAG compliant accessibility (a11y) in Flutter. Covers Semantics widgets,
  screen readers (TalkBack/VoiceOver), color contrast, touch targets, and RTL/Arabic
  support. Use when building inclusive UI components.
---

# Accessibility (a11y)

## Purpose

An app must be usable by everyone, including people with vision, motor, or cognitive impairments.
Flutter draws its own UI, so it doesn't get native accessibility for free — you must explicitly
announce the semantic meaning of your custom widgets to the OS accessibility engine (VoiceOver/TalkBack).

## When to Activate

- Building custom interactive widgets (buttons, sliders, toggles)
- Implementing images, icons, or visual state indicators
- Supporting RTL (Right-to-Left) languages like Arabic
- Fixing contrast or touch target size issues

## When NOT to Activate

- Standard Material widgets (like `ElevatedButton`, `Switch`) already have accessibility built-in; you only need to ensure they have proper labels.

---

## 1. Semantics (Screen Readers)

The `Semantics` widget describes the UI to screen readers.

```dart
// ❌ Invisible to screen readers, or reads confusingly
GestureDetector(
  onTap: _toggleFavorite,
  child: Icon(_isFavorite ? Icons.star : Icons.star_border),
)

// ✅ Accessible custom button
Semantics(
  button: true,
  enabled: true,
  label: _isFavorite ? 'Remove from favorites' : 'Add to favorites',
  hint: 'Double tap to toggle',
  child: GestureDetector(
    onTap: _toggleFavorite,
    child: Icon(_isFavorite ? Icons.star : Icons.star_border),
  ),
)
```

### Excluding Decorative Elements
If an image or icon is purely decorative and offers no information, hide it from the screen reader so the user isn't spammed with useless noise.

```dart
// ✅ Hide decorative icon
ExcludeSemantics(
  child: Icon(Icons.format_quote, color: Colors.grey),
)
```

### Grouping Semantics
If a card has a title, subtitle, and date, the screen reader shouldn't force the user to swipe 3 times to read it. Group it into one logical block.

```dart
// ✅ Reads the whole column as one focusable item
MergeSemantics(
  child: Column(
    children: [
      Text('Order #1234'),
      Text('Delivered'),
      Text('Oct 24, 2026'),
    ],
  ),
)
```

---

## 2. Touch Targets

Material Design requires all interactive elements to have a minimum touch target size of **48x48 logical pixels** to accommodate users with motor impairments.

```dart
// ❌ Too small, hard to tap
GestureDetector(
  onTap: close,
  child: Icon(Icons.close, size: 24), 
)

// ✅ Built-in IconButton handles the 48x48 padding automatically
IconButton(
  icon: Icon(Icons.close),
  onPressed: close,
  tooltip: 'Close', // Also adds Semantics label automatically!
)
```

If making a custom widget, ensure it has padding or use `ConstrainedBox(constraints: BoxConstraints(minWidth: 48, minHeight: 48))`.

---

## 3. RTL and Arabic Support

"Dajni" is an Arabic app, meaning Right-to-Left (RTL) is the default.

**Flutter Strategy:**
- Never hardcode `left` or `right` for layout padding/margins unless it strictly applies to a physical side regardless of language.
- Use `start` and `end` instead.

```dart
// ❌ Breaks in Arabic (padding stays on the physical left, but text starts on the right)
Padding(
  padding: EdgeInsets.only(left: 16),
  child: Text('Hello'),
)

// ✅ Correctly flips in Arabic (padding moves to the right)
Padding(
  padding: EdgeInsetsDirectional.only(start: 16),
  child: Text('Hello'),
)
```

**Directionality widget:**
If you must force a specific direction for a widget (e.g., an English phone number input inside an Arabic app), use `Directionality`.

```dart
Directionality(
  textDirection: TextDirection.ltr,
  child: TextField(...),
)
```

---

## 4. Text Scaling

Users can increase font size in their OS settings by up to 300%.

**Flutter Strategy:**
- Never restrict the `height` of a text container. Let it expand.
- If text must be restricted, provide a way to expand it or use `TextOverflow.ellipsis` (but know that the user loses information).

```dart
// ❌ Will clip when text is scaled up
Container(
  height: 50,
  child: Text('Important instructions...'),
)

// ✅ Will grow vertically
Container(
  constraints: const BoxConstraints(minHeight: 50),
  child: Text('Important instructions...'),
)
```

---

## Anti-Patterns

❌ **`EdgeInsets.only(left: X, right: Y)`** — Use `EdgeInsetsDirectional.only(start: X, end: Y)` for RTL support.
❌ **`Align(alignment: Alignment.centerLeft)`** — Use `AlignmentDirectional.centerStart`.
❌ **Tooltip-less IconButtons** — Screen readers will just say "Button". Always provide the `tooltip` property on `IconButton`.
❌ **Images without Semantic labels** — If an image conveys information, wrap it in `Semantics(image: true, label: '...')`.

---

## Implementation Checklist

- [ ] All custom interactive widgets are wrapped in `Semantics`.
- [ ] `MergeSemantics` is used for logically grouped text (like cards).
- [ ] Touch targets are at least 48x48 pixels.
- [ ] `EdgeInsetsDirectional` and `AlignmentDirectional` are used instead of left/right.
- [ ] Text containers do not have fixed heights that clip scaled text.
- [ ] `IconButton`s all have the `tooltip` property populated.
- [ ] Color contrast between text and background is at least 4.5:1.

---

## References

- [Flutter Accessibility Guidelines](https://docs.flutter.dev/ui/accessibility-and-localization/accessibility)
- [Material Design Accessibility](https://m3.material.io/foundations/accessible-design/overview)
- [W3C WCAG Standards](https://www.w3.org/WAI/standards-guidelines/wcag/)
