---
name: widget-composition
description: >
  Build Flutter UIs through small, focused, composable widgets rather than large monolithic
  build methods. Apply const correctness, proper widget keys, composition over inheritance,
  and extract-widget refactoring. Use when designing widget trees or reviewing widget code.
---

# Widget Composition

## Purpose

Flutter's performance model rewards small, const, focused widgets. A widget that does one thing
is easier to test, reuse, and optimize. This skill establishes the discipline of composition —
breaking UIs into composable pieces — which is the single most impactful habit for both
performance and maintainability in Flutter.

## When to Activate

- Designing a new screen's widget tree
- A `build()` method exceeds ~40 lines
- A widget has more than one visual responsibility
- Optimizing for rebuild performance
- Widget testing fails because the widget is too tightly coupled

## When NOT to Activate

- Building a 2-line utility widget (keep it simple)
- In extremely performance-sensitive custom paint code where overhead matters

---

## Rules & Best Practices

### Rule 1 — One Widget, One Responsibility

```dart
// ❌ ProductCard doing too much
class ProductCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Column(children: [
      // Image loading + caching
      // Price calculation + formatting
      // Rating display + interaction
      // Add to cart button + state
      // Favorite toggle + animation
    ]); // 80+ lines
  }
}

// ✅ Each widget has one job
class ProductCard extends StatelessWidget {
  const ProductCard({super.key, required this.product});
  final Product product;

  @override
  Widget build(BuildContext context) => Column(children: [
    ProductImage(url: product.imageUrl),
    ProductPrice(price: product.price, originalPrice: product.originalPrice),
    ProductRating(rating: product.rating, reviewCount: product.reviewCount),
    AddToCartButton(productId: product.id),
  ]);
}
```

### Rule 2 — Const Everything Possible

```dart
// ✅ Static content → const
const SizedBox(height: 16)
const Text('Hello World')
const Icon(Icons.star)
const EdgeInsets.all(16)

// ✅ Const constructor with const parameters
const Padding(
  padding: EdgeInsets.symmetric(horizontal: 16),
  child: Text('Static label'),
)

// ✅ Const widget class with const constructor
class EmptyState extends StatelessWidget {
  const EmptyState({super.key, required this.message});
  final String message;
  // Can be const-constructed when message is known at compile time
}
```

### Rule 3 — Extract to Method vs Extract to Widget

**Extract to widget** (always preferred for reuse and performance):
```dart
// ✅ Extracted widget — independently rebuilt, testable, reusable
class _SectionHeader extends StatelessWidget {
  const _SectionHeader(this.title);
  final String title;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 8),
    child: Text(title, style: Theme.of(context).textTheme.titleMedium),
  );
}
```

**Extract to method** (acceptable only for dynamic content with local context):
```dart
// ⚠️ Method extraction — still rebuilt with parent, but organizes code
Widget _buildHeader(BuildContext context) {
  return Row(children: [
    Text(user.name, style: Theme.of(context).textTheme.titleLarge),
  ]);
}
// Note: this widget rebuilds whenever the PARENT rebuilds
```

### Rule 4 — Keys: When and How

```dart
// ✅ ValueKey for list items with stable identity
ListView.builder(
  itemBuilder: (_, index) => ListTile(
    key: ValueKey(items[index].id),
    title: Text(items[index].name),
  ),
)

// ✅ GlobalKey for imperative access (use sparingly)
final _formKey = GlobalKey<FormState>();
Form(key: _formKey, child: ...)
// Later: _formKey.currentState?.validate()

// ✅ UniqueKey to force widget recreation on change
AnimatedSwitcher(
  child: SomeWidget(key: UniqueKey(), data: data),
)

// ❌ Never use UniqueKey in build() without animation — causes every-frame rebuild
```

### Rule 5 — Composition over Inheritance

```dart
// ❌ Inheritance — rigid, hard to reuse
class PrimaryButton extends ElevatedButton {
  // Can't do this cleanly in Flutter
}

// ✅ Composition — flexible, testable
class AppButton extends StatelessWidget {
  const AppButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.isLoading = false,
    this.variant = AppButtonVariant.primary,
  });

  final String label;
  final VoidCallback? onPressed;
  final bool isLoading;
  final AppButtonVariant variant;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return FilledButton(
      onPressed: isLoading ? null : onPressed,
      child: isLoading
          ? const SizedBox(
              width: 20, height: 20,
              child: CircularProgressIndicator(strokeWidth: 2),
            )
          : Text(label),
    );
  }
}
```

### Rule 6 — Avoid Rebuilding the World

```dart
// ❌ One big widget that rebuilds everything on any state change
class HomePage extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(homeProvider); // rebuilds entire tree
    return Column(children: [
      ExpensiveHeader(),
      ProductList(products: state.products),
      BottomNavBar(),
    ]);
  }
}

// ✅ Only the part that needs data rebuilds
class HomePage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Column(children: [
      const ExpensiveHeader(),       // Never rebuilds (const)
      const ProductListSection(),    // Internally watches its own provider
      const BottomNavBar(),          // Never rebuilds (const)
    ]);
  }
}

class ProductListSection extends ConsumerWidget {
  const ProductListSection({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final products = ref.watch(productsProvider); // only this rebuilds
    return ProductList(products: products.valueOrNull ?? []);
  }
}
```

---

## Widget Lifecycle Reference

| Lifecycle | StatelessWidget | StatefulWidget |
|-----------|----------------|----------------|
| Created | `build()` | `createState()` → `initState()` → `build()` |
| Updated (parent rebuilds) | `build()` | `didUpdateWidget()` → `build()` |
| Dependencies changed | `build()` | `didChangeDependencies()` → `build()` |
| Destroyed | — | `dispose()` |

**Always override `dispose()`** in StatefulWidget:
```dart
@override
void dispose() {
  _controller.dispose();
  _subscription.cancel();
  _focusNode.dispose();
  super.dispose(); // must be last
}
```

---

## Anti-Patterns

❌ **`build()` method > 60 lines** — extract into sub-widgets
❌ **Calling `setState` with identical values** — check for equality first
❌ **`GlobalKey` on every widget** — expensive; use only when imperative access is truly needed
❌ **Returning `Container()` as placeholder** — use `const SizedBox.shrink()` instead
❌ **Nested `Column` inside `Column` without reason** — flatten the tree
❌ **Creating anonymous functions inside `build()` for callbacks** — prevents const optimization

---

## Implementation Checklist

- [ ] No `build()` method exceeds 60 lines
- [ ] All stateless content has `const` constructor
- [ ] List items use `ValueKey` with stable IDs
- [ ] `GlobalKey` used only when imperative form/animation access is needed
- [ ] Each widget has exactly one visual responsibility
- [ ] Composition used instead of inheritance for custom components
- [ ] All `StatefulWidget`s properly `dispose()` all resources
- [ ] State is pulled as close to the leaf as possible (minimize rebuild scope)

---

## Common Mistakes

1. **Extract to method instead of widget** — methods don't get independent lifecycle or rebuild optimization
2. **`setState(() {})` with no actual change** — triggers rebuild without reason; guard with equality check
3. **Forgetting `const` on `SizedBox` and `Padding`** — most common missed optimization
4. **Widget parameters that are too broad** — pass only what the widget needs, not the whole model
5. **Using `Widget?` fields without null handling** — causes layout issues; use `SizedBox.shrink()` fallback

---

## Recommended Flutter APIs

- `RepaintBoundary` — isolate expensive painters from rebuild tree
- `ValueKey`, `ObjectKey`, `UniqueKey` — control widget identity
- `AnimatedSwitcher` — smooth transitions between widget states
- `LayoutBuilder` — build based on available constraints
- `SizedBox.shrink()` — zero-size placeholder (better than `Container()`)
- `Spacer()` — flexible space in Flex widgets

---

## References

- [Flutter Widget Catalog](https://docs.flutter.dev/ui/widgets)
- [Flutter Performance — Build and Layout](https://docs.flutter.dev/perf/rendering/ui-performance)
- [Keys in Flutter](https://docs.flutter.dev/flutter/widgets/Key-class.html)
- [Effective Flutter — Widget Composition](https://docs.flutter.dev/ui/layout)
