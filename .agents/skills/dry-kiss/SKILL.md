---
name: dry-kiss
description: >
  Apply DRY (Don't Repeat Yourself) and KISS (Keep It Simple, Stupid) principles in Flutter.
  Use when refactoring duplicate code, simplifying complex logic, or deciding when
  abstraction is necessary versus premature.
---

# DRY & KISS Principles

## Purpose

While SOLID principles focus on structural design, DRY and KISS focus on pragmatism and
maintainability. Over-engineering (violating KISS) is just as harmful as code duplication
(violating DRY). This skill balances the two to produce clean, readable, and practical code.

## When to Activate

- When you see the exact same code block 3 or more times (DRY)
- When a solution seems overly complicated with too many layers or abstractions (KISS)
- When writing utility functions or shared widgets
- During code review to suggest simpler approaches

## When NOT to Activate

- When code looks similar but changes for different reasons (Accidental Duplication)

---

## 1. DRY: Don't Repeat Yourself

"Every piece of knowledge must have a single, unambiguous, authoritative representation within a system."

### Applying DRY in Flutter

**Extracting Widgets:**
```dart
// ❌ WET (Write Everything Twice)
Column(
  children: [
    Container(padding: EdgeInsets.all(8), color: Colors.red, child: Text('Error 1')),
    Container(padding: EdgeInsets.all(8), color: Colors.red, child: Text('Error 2')),
  ],
)

// ✅ DRY
Column(
  children: [
    ErrorBanner('Error 1'),
    ErrorBanner('Error 2'),
  ],
)
```

**Shared Theme/Constants:**
```dart
// ❌ WET
Text('Title', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.black));
// ✅ DRY
Text('Title', style: Theme.of(context).textTheme.headlineSmall);
```

### The Rule of Three

Don't extract abstraction prematurely. Wait until you've duplicated the code **three times**.
Premature abstraction (extracting after just two instances) often leads to the wrong abstraction,
which is harder to maintain than duplication.

### Beware: Accidental Duplication

If two pieces of code look identical *now* but represent different business concepts that will
evolve independently, **DO NOT DRY THEM**.

```dart
// e.g., AdminUserModel and CustomerUserModel might both just have `id` and `name` today.
// But forcing them into a single `UserModel` is a mistake if admins will get `permissions` 
// and customers will get `loyaltyPoints` tomorrow.
```

---

## 2. KISS: Keep It Simple, Stupid

"Most systems work best if they are kept simple rather than made complicated."

### Applying KISS in Flutter

**Avoid Premature Architecture:**
If you are building a one-screen counter app, you do not need Clean Architecture, Use Cases,
and Repository interfaces. `setState` is fine.

**Simpler Logic:**
```dart
// ❌ Over-engineered
bool isEligibleForDiscount(User user) {
  final hasLoyalty = user.loyaltyPoints > 100;
  final isFirstPurchase = user.purchaseCount == 0;
  final isPremium = user.subscriptionTier == Tier.premium;
  
  if (hasLoyalty) {
    return true;
  } else if (isFirstPurchase) {
    return true;
  } else if (isPremium) {
    return true;
  } else {
    return false;
  }
}

// ✅ KISS
bool isEligibleForDiscount(User user) {
  return user.loyaltyPoints > 100 || 
         user.purchaseCount == 0 || 
         user.subscriptionTier == Tier.premium;
}
```

**Avoid "Clever" Code:**
Code is read far more often than it is written. Prefer readable, boring code over clever,
dense one-liners.

```dart
// ❌ Clever but unreadable
final result = data.map((e) => e.x).where((x) => x > 5).fold(0, (a, b) => a + b);

// ✅ Simple and clear
int sum = 0;
for (final item in data) {
  if (item.x > 5) sum += item.x;
}
```

---

## 3. YAGNI: You Aren't Gonna Need It

A corollary to KISS. Always implement things when you **actually need them**, never when you just
**foresee that you need them**.

```dart
// ❌ YAGNI violation: Adding parameters "just in case"
class CustomButton extends StatelessWidget {
  const CustomButton({
    super.key, 
    required this.text,
    // We only need a blue button now, but maybe later we'll need these?
    this.hoverColor,
    this.splashColor,
    this.borderRadius,
    this.elevation,
    this.shadowColor,
  });
}

// ✅ YAGNI adherence: Build what you need today
class CustomButton extends StatelessWidget {
  const CustomButton({super.key, required this.text});
}
// Add the other parameters *when* the design requires them.
```

---

## Implementation Checklist

- [ ] Are there 3 or more instances of identical code? (Apply DRY)
- [ ] Do these 3 instances change for the *same reason*? (If no, keep them separate)
- [ ] Is this abstraction needed *right now*, or am I guessing about the future? (Apply YAGNI)
- [ ] Can a junior developer easily understand this logic? (Apply KISS)
- [ ] Are UI constants (colors, padding, text styles) pulled from the Theme rather than hardcoded? (Apply DRY)

---

## References

- [Don't Repeat Yourself (Wikipedia)](https://en.wikipedia.org/wiki/Don%27t_repeat_yourself)
- [KISS Principle (Wikipedia)](https://en.wikipedia.org/wiki/KISS_principle)
- [You Aren't Gonna Need It (Wikipedia)](https://en.wikipedia.org/wiki/You_aren%27t_gonna_need_it)
