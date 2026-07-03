---
name: ui-impeccable
description: >
  Flagship design skill for production-grade, anti-generic Flutter interfaces. 
  Enforces high-agency UX/UI, strict layout variance, premium typography, and 
  prevents generic "AI-generated slop" aesthetics.
---

# UI Impeccable (Anti-Slop Design)

## Purpose

Derived from the ui-skills.com philosophy, this skill prevents the AI from generating 
generic, boring, or "bootstrap-looking" interfaces. It forces the use of premium design 
engineering principles, ensuring the Flutter app looks like it was designed by a senior 
product designer at a top-tier tech company.

## When to Activate

- Generating a completely new UI screen from scratch
- Refactoring an existing UI that feels "cheap", "bland", or "developer-designed"
- When the user specifically requests a "premium" or "high-end" look

---

## 1. The Anti-Slop Directives

When building UI, absolutely **DO NOT**:
❌ Use harsh, pure colors (`Colors.red`, `Colors.black`, `Colors.white` without context).
❌ Use generic box shadows (`BoxShadow(color: Colors.grey)`).
❌ Use tight, cramped padding (`EdgeInsets.all(8.0)` on a major card).
❌ Use centered text everywhere.
❌ Make everything a standard rounded rectangle with `borderRadius: BorderRadius.circular(8)`.

---

## 2. Premium Typography Hierarchy

Typography is 80% of design. Establish extreme contrast between titles and body text.

**Rules:**
- Use a premium font (e.g., `Inter`, `SF Pro`, `Outfit`, `Plus Jakarta Sans`) via `google_fonts`.
- **Headlines:** Should be tight (negative letter spacing), heavy (w600/w700), and dark (not pure black, e.g., `Color(0xFF111827)`).
- **Body Text:** Should have generous line height (`height: 1.5`), be readable (w400/w500), and have lower contrast (e.g., `Color(0xFF4B5563)`).

```dart
// ✅ Good Typography
Text(
  'Welcome back, Ahmed',
  style: GoogleFonts.outfit(
    fontSize: 28,
    fontWeight: FontWeight.w700,
    letterSpacing: -0.5,
    color: const Color(0xFF111827),
  ),
);

Text(
  'Here is what\'s happening with your farm today.',
  style: GoogleFonts.inter(
    fontSize: 15,
    height: 1.5,
    color: const Color(0xFF4B5563),
  ),
);
```

---

## 3. Sophisticated Depth & Shadows

Flat is boring. Standard shadows are ugly. Use layered, diffused shadows to create realistic depth.

```dart
// ✅ Premium Shadow (Multiple layers for soft diffusion)
BoxShadow(
  color: Colors.black.withOpacity(0.03),
  blurRadius: 10,
  offset: const Offset(0, 4),
),
BoxShadow(
  color: Colors.black.withOpacity(0.02),
  blurRadius: 4,
  offset: const Offset(0, 2),
),
```

---

## 4. Intentional Whitespace (Layout Rhythm)

Whitespace is a structural element. Use it to group related elements and separate unrelated ones.

- Use a strict 8-point grid (`8`, `16`, `24`, `32`, `48`, `64`).
- **Inner Padding (Cards):** Generous (minimum `20` or `24`).
- **Outer Padding (Screen):** Minimum `24` on mobile.

---

## 5. Subtle Borders & Surfaces

Instead of heavy shadows, use subtle borders to define edges, especially in Dark Mode.

```dart
// ✅ Premium Card Surface
Container(
  decoration: BoxDecoration(
    color: Colors.white,
    borderRadius: BorderRadius.circular(20),
    border: Border.all(
      color: const Color(0xFFF3F4F6), // Extremely subtle border
      width: 1,
    ),
  ),
)
```

---

## Implementation Checklist (For the AI)

- [ ] Does the design look like a template? If yes, start over.
- [ ] Is there sufficient contrast in font sizes and weights?
- [ ] Are pure colors (`Colors.blue`) replaced with tuned hex codes (`#2563EB`)?
- [ ] Is the spacing generous and based on a multiple of 8?
- [ ] Do cards and containers have subtle borders or multi-layered soft shadows?
