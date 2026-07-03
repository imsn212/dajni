---
name: solid-principles
description: >
  Apply SOLID principles to Flutter and Dart code: Single Responsibility, Open/Closed,
  Liskov Substitution, Interface Segregation, and Dependency Inversion. Use when designing
  class structures, refactoring tight coupling, or reviewing object-oriented design.
---

# SOLID Principles in Flutter

## Purpose

SOLID principles prevent code rot. They guide you to write code that is easy to maintain,
understand, and extend. In Flutter, violating these principles leads to "God Widgets" (widgets
that do everything), fragile data layers, and impossible-to-test business logic. This skill
translates abstract SOLID concepts into concrete Dart/Flutter patterns.

## When to Activate

- Designing the architecture of a new feature
- Refactoring a large, complex widget or class
- Reviewing a Pull Request for architectural quality
- When adding a new feature requires modifying many existing classes

## When NOT to Activate

- Writing simple UI scripts or throwaway prototypes
- When strict adherence leads to over-engineering (e.g., extracting an interface for a class that will only ever have one implementation and doesn't need mocking)

---

## 1. Single Responsibility Principle (SRP)

**"A class should have one, and only one, reason to change."**

In Flutter, this usually means separating UI, state management, and data fetching.

```dart
// ❌ Violates SRP: Handles UI, network, AND parsing
class UserProfileWidget extends StatefulWidget { ... }
class _UserProfileWidgetState extends State<UserProfileWidget> {
  User? user;
  
  @override
  void initState() {
    super.initState();
    _fetchUser();
  }
  
  Future<void> _fetchUser() async {
    final response = await http.get(Uri.parse('/api/user'));
    setState(() {
      user = User.fromJson(jsonDecode(response.body));
    });
  }
  
  @override
  Widget build(BuildContext context) => Text(user?.name ?? 'Loading');
}

// ✅ Follows SRP:
// 1. Repository: Fetches and parses data (Data responsibility)
// 2. Provider/BLoC: Manages state (State responsibility)
// 3. Widget: Only displays data (UI responsibility)
class UserProfileWidget extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(userProvider);
    return user.when(
      data: (u) => Text(u.name),
      loading: () => CircularProgressIndicator(),
      error: (e, _) => Text(e.toString()),
    );
  }
}
```

---

## 2. Open/Closed Principle (OCP)

**"Software entities should be open for extension, but closed for modification."**

You should be able to add new functionality without changing existing code.

```dart
// ❌ Violates OCP: Must modify this class to add a new payment method
class PaymentProcessor {
  void process(String type, double amount) {
    if (type == 'credit_card') {
      // process credit card
    } else if (type == 'paypal') {
      // process paypal
    }
    // Need Apple Pay? Must modify this class.
  }
}

// ✅ Follows OCP: Add new methods by creating new classes
abstract class PaymentMethod {
  void pay(double amount);
}

class CreditCardPayment implements PaymentMethod {
  @override
  void pay(double amount) { /* ... */ }
}

class PayPalPayment implements PaymentMethod {
  @override
  void pay(double amount) { /* ... */ }
}

class PaymentProcessor {
  void process(PaymentMethod method, double amount) {
    method.pay(amount); // Never needs to change when adding new methods
  }
}
```

---

## 3. Liskov Substitution Principle (LSP)

**"Derived classes must be substitutable for their base classes."**

A subclass should behave in a way that clients of the base class expect.

```dart
// ❌ Violates LSP: Subclass throws an exception for an expected method
abstract class Bird {
  void fly();
}

class Eagle extends Bird {
  @override
  void fly() { print("Flying"); }
}

class Penguin extends Bird {
  @override
  void fly() {
    throw UnimplementedError("Penguins can't fly!"); // Violates LSP!
  }
}

// ✅ Follows LSP: Restructure the hierarchy
abstract class Bird {}

abstract class FlyingBird extends Bird {
  void fly();
}

class Eagle extends FlyingBird {
  @override
  void fly() { print("Flying"); }
}

class Penguin extends Bird {
  void swim() { print("Swimming"); }
}
```

---

## 4. Interface Segregation Principle (ISP)

**"Make fine-grained interfaces that are client-specific."**

Don't force a class to implement methods it doesn't use.

```dart
// ❌ Violates ISP: Forces all workers to implement everything
abstract class Worker {
  void work();
  void eat();
  void sleep();
}

class Robot implements Worker {
  @override
  void work() { /* ... */ }
  
  @override
  void eat() { throw UnimplementedError(); } // Robots don't eat!
  
  @override
  void sleep() { throw UnimplementedError(); } // Robots don't sleep!
}

// ✅ Follows ISP: Segregate interfaces
abstract class Workable {
  void work();
}

abstract class Eatable {
  void eat();
}

abstract class Sleepable {
  void sleep();
}

class Human implements Workable, Eatable, Sleepable {
  // Implements all
}

class Robot implements Workable {
  @override
  void work() { /* ... */ }
  // Doesn't need to implement eat() or sleep()
}
```

---

## 5. Dependency Inversion Principle (DIP)

**"Depend on abstractions, not on concretions."**

High-level modules should not depend on low-level modules. Both should depend on abstractions.

```dart
// ❌ Violates DIP: High-level UseCase depends on concrete Repository
class GetUserUseCase {
  // Depends on a concrete implementation (e.g., hitting a real API)
  final UserRepositoryImpl repository = UserRepositoryImpl();
  
  Future<User> execute(String id) => repository.getUser(id);
}

// ✅ Follows DIP: Depends on abstraction
// Abstract interface (Domain layer)
abstract class UserRepository {
  Future<User> getUser(String id);
}

// Concrete implementation (Data layer)
class UserRepositoryImpl implements UserRepository {
  @override
  Future<User> getUser(String id) { /* ... */ }
}

// High-level module depends ONLY on the interface
class GetUserUseCase {
  const GetUserUseCase(this.repository);
  
  final UserRepository repository; // Injected abstraction
  
  Future<User> execute(String id) => repository.getUser(id);
}
```

---

## Implementation Checklist

- [ ] UI widgets contain only UI code, no business logic (SRP)
- [ ] New types can be added via polymorphism without modifying `switch`/`if` chains (OCP)
- [ ] Subclasses do not narrow the contract of their base classes (e.g., throwing `UnimplementedError`) (LSP)
- [ ] Large interfaces are broken into smaller, role-specific interfaces (ISP)
- [ ] Business logic classes accept dependencies via interfaces, not concrete classes (DIP)

---

## References

- [SOLID Principles explained](https://en.wikipedia.org/wiki/SOLID)
- [Clean Architecture by Robert C. Martin](https://blog.cleancoder.com/uncle-bob/2012/08/13/the-clean-architecture.html)
