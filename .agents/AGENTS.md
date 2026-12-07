# Flutter Project Rules for Antigravity IDE

## Default Stack
- Language: Dart 3.x (null safety, records, sealed classes, pattern matching)
- Framework: Flutter (latest stable)
- UI System: Material 3 (useMaterial3: true — always)
- State Management: Riverpod 3.0 (preferred) or BLoC 9.0
- Navigation: GoRouter
- HTTP: Dio with interceptors
- Local DB: Isar (preferred) or sqflite

## Code Style
- File names: `snake_case.dart`
- Class names: `PascalCase`
- Variables/functions: `camelCase`
- Constants: `kConstantName` or `SCREAMING_SNAKE` for compile-time constants
- Private members: `_leadingUnderscore`
- Always use trailing commas in multi-line parameter lists
- Prefer `const` constructors wherever possible
- Max line length: 120 characters

## Architecture
- Default to Feature-First folder structure
- Keep `lib/core/` for shared utilities, theme, network, errors
- Never import presentation layer from domain layer
- Never import data layer from presentation layer directly (use repository)
- Every feature: data/ domain/ presentation/ sub-folders

## Flutter Best Practices
- Always dispose controllers, streams, animation controllers
- Use `const` constructors to minimize rebuilds
- Prefer `StatelessWidget` — add state only when required
- Use `MediaQuery.sizeOf(context)` not `MediaQuery.of(context).size` to avoid full rebuilds
- Use `Theme.of(context)` for all colors and text styles
- Never hardcode colors or font sizes — use the theme

## Linting
- Always use `flutter_lints` or `very_good_analysis`
- Run `dart fix --apply` before committing
- Address all warnings — treat them as errors

## Testing
- Unit test every use case and repository
- Widget test every screen
- Aim for 80%+ coverage on domain layer
- Use `mocktail` for mocking

## Documentation
- DartDoc comments on all public APIs
- Keep README.md updated
- Document architectural decisions in `docs/adr/`

## Poultry Disease Image Content
- Choose images based on scientific accuracy and relevance to the specific disease.
- Images must depict poultry and poultry disease cases; do not use pigeon or other non-poultry bird cases as substitutes.
- Prefer chicken/broiler images when available, and identify the species accurately in Arabic captions when using other poultry.
- Add as many verified, disease-relevant poultry images as can be found; there is no fixed maximum per disease.
- Give each image an accurate Arabic description, and include its scientific source or DOI when available.
- Never add unrelated or uncertain images just to increase a gallery's image count.

## Navigation & Routing
- Keep navigation code local: Use `Navigator.push(context, MaterialPageRoute(builder: (_) => TargetPage()))` directly within the calling widget for feature-specific sub-pages.
- Avoid defining every single transition in a centralized `app_routes.dart` to ensure navigation logic stays close to the UI components that trigger it.
- Only use centralized routes for main, top-level sections (e.g. bottom nav items).
