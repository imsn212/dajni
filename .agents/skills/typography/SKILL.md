---
name: typography
description: >
  Implement consistent, scalable, and readable typography in Flutter using Material 3 TextTheme,
  Google Fonts, and Arabic font support. Use when styling text, setting up themes, or fixing
  hardcoded font sizes.
---

# Typography System

## Purpose

Typography is the most prevalent UI element in any app. A chaotic mix of hardcoded font sizes,
weights, and families makes an app look unprofessional and breaks accessibility scaling. This
skill enforces the use of the Material 3 `TextTheme` scale, proper font pairing (especially
for multi-language apps like Arabic/English), and responsive text sizing.

## When to Activate

- Defining the initial `ThemeData` for a project
- Refactoring UI code that uses hardcoded `TextStyle(fontSize: X)`
- Adding localization or RTL (Arabic) support that requires specific font faces
- Ensuring text scales properly for users with accessibility needs

## When NOT to Activate

- When applying a one-off color change to text inside a specific widget (though `copyWith` should still be used on a theme style)

---

## 1. Material 3 Type Scale

M3 defines a specific scale of 15 styles. **Never invent new sizes.**

| Category | Sizes | Usage |
|----------|-------|-------|
| **Display** | Large, Medium, Small | Hero text, massive numbers. Rarely used. |
| **Headline** | Large, Medium, Small | Page titles, major section headers. |
| **Title** | Large, Medium, Small | AppBar titles, card titles, list item titles. |
| **Body** | Large, Medium, Small | Long-form text, descriptions, default text. |
| **Label** | Large, Medium, Small | Button text, overlines, tiny metadata. |

### Accessing the Scale

```dart
// ✅ Correct usage
Text(
  'Welcome Back',
  style: Theme.of(context).textTheme.headlineMedium,
)

// ✅ Changing color/weight of a theme style
Text(
  'Error',
  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
    color: Theme.of(context).colorScheme.error,
    fontWeight: FontWeight.bold,
  ),
)

// ❌ Anti-pattern: Hardcoding
Text(
  'Welcome Back',
  style: TextStyle(fontSize: 24, fontWeight: FontWeight.w600), // DON'T DO THIS
)
```

---

## 2. Setting Up Google Fonts

Use `google_fonts` package to define the typography globally in `ThemeData`.

```yaml
dependencies:
  google_fonts: ^6.2.0
```

```dart
// core/theme/app_theme.dart
import 'package:google_fonts/google_fonts.dart';

class AppTheme {
  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      // Apply the font family to the entire M3 text theme
      textTheme: GoogleFonts.outfitTextTheme(),
      
      // Or for a custom color scheme mapping:
      // textTheme: GoogleFonts.outfitTextTheme(ThemeData.light().textTheme),
    );
  }
}
```

---

## 3. Arabic and Multi-Language Typography

Arabic text often requires different fonts and scaling compared to Latin text.
For the "Dajni" project (تطبيق داجن), a robust Arabic font is required.

**Recommended Arabic Fonts:**
- `Cairo` (Modern, clean, great for UI)
- `Tajawal` (Elegant, good for reading)
- `Almarai` (Corporate, highly legible)
- `IBM Plex Sans Arabic` (Technical, precise)

**Flutter Strategy for Multi-Language:**
```dart
// 1. Detect language
final isArabic = Localizations.localeOf(context).languageCode == 'ar';

// 2. Select font in Theme setup
TextTheme getTextTheme(String languageCode) {
  if (languageCode == 'ar') {
    return GoogleFonts.cairoTextTheme();
  }
  return GoogleFonts.interTextTheme();
}
```

**Line Height (Height multiplier):**
Arabic fonts often clip vertically or look too dense if the line height isn't adjusted.
```dart
// Apply specific height for better Arabic readability
final arabicStyle = GoogleFonts.cairo(
  height: 1.5, // 150% line height
);
```

---

## 4. Accessibility & Scaling

Users can increase system text sizes. Hardcoded fonts or tight containers will clip and break.

**Flutter Strategy:**
- Rely on `TextTheme` (it scales automatically).
- Do not constrain text height strictly (avoid fixed-height containers for text).
- Use `TextOverflow.ellipsis` where space is truly constrained.

```dart
// ✅ Allow flexible height
Container(
  padding: const EdgeInsets.all(16),
  child: Text('A long description...', style: textTheme.bodyLarge),
)

// ❌ Fixed height will clip if user increases text size
Container(
  height: 40, 
  child: Text('A long description...', style: textTheme.bodyLarge),
)
```

---

## Anti-Patterns

❌ **`TextStyle(fontSize: 14)` everywhere** — Defeats theming and often breaks accessibility scaling.
❌ **Mixing font families randomly** — Use at most 2 font families (e.g., one for display/headlines, one for body).
❌ **Using `bodySmall` for button text** — Use `labelLarge` or `labelMedium` which are optimized for buttons (tighter tracking, capitalized weight).
❌ **Forgetting text color contrast** — If you use `copyWith(color: ...)`, ensure it contrasts with the background.

---

## Implementation Checklist

- [ ] Global `TextTheme` defined in `ThemeData` using `google_fonts` (e.g., Cairo for Arabic).
- [ ] Zero instances of hardcoded `fontSize` in UI widgets.
- [ ] Text styles accessed via `Theme.of(context).textTheme`.
- [ ] Arabic typography considerations applied (proper font, adequate line height).
- [ ] Text containers allow vertical expansion for accessibility scaling.

---

## Recommended Packages

- `google_fonts: ^6.2.0` — Easy access to Google Fonts without downloading assets manually (though downloading is recommended for production performance).

---

## References

- [Material 3 Typography Guidelines](https://m3.material.io/styles/typography/overview)
- [Google Fonts](https://fonts.google.com/)
