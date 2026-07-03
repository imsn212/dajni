---
name: use-cases
description: >
  Design and implement use cases (interactors) in Flutter Clean Architecture. Each use case
  represents one business action, contains validation and orchestration logic, and is
  independently testable. Use when adding business logic to a feature.
---

# Use Cases

## Purpose

Use cases (also called Interactors) are the single-responsibility units of business logic in
Clean Architecture. They sit between the presentation layer and repositories. A use case answers
the question: "What can a user do with this feature?" Each action is one use case. They make
business rules explicit, testable in isolation, and reusable across multiple screens.

## When to Activate

- Adding a new user-facing action that involves more than a trivial data lookup
- When business rules need to be validated before calling a repository
- When an operation involves multiple repositories or services
- When the same logic is needed from two different screens/entry points

## When NOT to Activate

- Simple CRUD passthrough with no business rules → the repository alone is sufficient
- Pure UI logic (form validation rules that don't affect business state)

---

## The Single-Responsibility Rule

```
One Use Case = One Business Action

✅ LoginUseCase
✅ LogoutUseCase
✅ GetCurrentUserUseCase
✅ UpdateProfileUseCase
✅ DeleteAccountUseCase
✅ PlaceOrderUseCase
✅ CancelOrderUseCase

❌ UserUseCase (too broad — what does it do?)
❌ AuthAndProfileUseCase (two responsibilities)
```

---

## Base Use Case Classes

```dart
// core/usecases/usecase.dart

// Sync use case
abstract class UseCase<Type, Params> {
  Type execute(Params params);
}

// Async use case (most common)
abstract class AsyncUseCase<Type, Params> {
  Future<Either<Failure, Type>> execute(Params params);
}

// Stream use case (real-time data)
abstract class StreamUseCase<Type, Params> {
  Stream<Either<Failure, Type>> execute(Params params);
}

// No parameters needed
class NoParams {
  const NoParams();
}
```

---

## Simple Use Case (No Complex Logic)

```dart
// features/auth/domain/usecases/get_current_user_usecase.dart
class GetCurrentUserUseCase extends AsyncUseCase<User, NoParams> {
  const GetCurrentUserUseCase(this._repository);
  final AuthRepository _repository;

  @override
  Future<Either<Failure, User>> execute(NoParams params) =>
      _repository.getCurrentUser();
}
```

---

## Use Case with Validation (Business Rules)

```dart
// features/auth/domain/usecases/register_usecase.dart

// Params class — input is typed, not raw strings
class RegisterParams {
  const RegisterParams({
    required this.email,
    required this.password,
    required this.displayName,
    required this.birthDate,
  });

  final String email;
  final String password;
  final String displayName;
  final DateTime birthDate;
}

class RegisterUseCase extends AsyncUseCase<User, RegisterParams> {
  const RegisterUseCase({
    required AuthRepository authRepository,
    required ProfileRepository profileRepository,
  })  : _authRepository = authRepository,
        _profileRepository = profileRepository;

  final AuthRepository _authRepository;
  final ProfileRepository _profileRepository;

  @override
  Future<Either<Failure, User>> execute(RegisterParams params) async {
    // Business rule 1: Email format
    if (!_isValidEmail(params.email)) {
      return Left(ValidationFailure('Invalid email format'));
    }

    // Business rule 2: Password strength
    final passwordError = _validatePassword(params.password);
    if (passwordError != null) return Left(ValidationFailure(passwordError));

    // Business rule 3: Must be 13+ years old
    final age = DateTime.now().difference(params.birthDate).inDays ~/ 365;
    if (age < 13) {
      return Left(ValidationFailure('Must be at least 13 years old'));
    }

    // Business rule 4: Display name length
    if (params.displayName.trim().length < 2) {
      return Left(ValidationFailure('Display name must be at least 2 characters'));
    }

    // All rules passed — create account
    final authResult = await _authRepository.register(
      email: params.email,
      password: params.password,
    );

    return authResult.flatMap(
      (user) async => _profileRepository.createProfile(
        userId: user.id,
        displayName: params.displayName,
        birthDate: params.birthDate,
      ),
    );
  }

  bool _isValidEmail(String email) {
    return RegExp(r'^[\w.-]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(email);
  }

  String? _validatePassword(String password) {
    if (password.length < 8) return 'Password must be at least 8 characters';
    if (!password.contains(RegExp(r'[A-Z]'))) return 'Must contain uppercase letter';
    if (!password.contains(RegExp(r'[0-9]'))) return 'Must contain a number';
    return null;
  }
}
```

---

## Orchestrating Multiple Repositories

```dart
// features/checkout/domain/usecases/place_order_usecase.dart
class PlaceOrderParams {
  const PlaceOrderParams({
    required this.cartId,
    required this.shippingAddressId,
    required this.paymentMethodId,
  });

  final String cartId;
  final String shippingAddressId;
  final String paymentMethodId;
}

class PlaceOrderUseCase extends AsyncUseCase<Order, PlaceOrderParams> {
  const PlaceOrderUseCase({
    required CartRepository cartRepository,
    required OrderRepository orderRepository,
    required PaymentRepository paymentRepository,
    required NotificationService notificationService,
  })  : _cart = cartRepository,
        _orders = orderRepository,
        _payment = paymentRepository,
        _notifications = notificationService;

  final CartRepository _cart;
  final OrderRepository _orders;
  final PaymentRepository _payment;
  final NotificationService _notifications;

  @override
  Future<Either<Failure, Order>> execute(PlaceOrderParams params) async {
    // 1. Validate cart has items and is not expired
    final cartResult = await _cart.getCart(params.cartId);
    if (cartResult.isLeft()) return cartResult.map((_) => throw Error());

    final cart = cartResult.getRight().getOrElse(() => throw Error());
    if (cart.items.isEmpty) return Left(ValidationFailure('Cart is empty'));
    if (cart.isExpired) return Left(ValidationFailure('Cart has expired'));

    // 2. Process payment
    final paymentResult = await _payment.processPayment(
      amount: cart.totalAmount,
      paymentMethodId: params.paymentMethodId,
    );
    if (paymentResult.isLeft()) return paymentResult.map((_) => throw Error());

    // 3. Create order
    final orderResult = await _orders.createOrder(
      cart: cart,
      paymentId: paymentResult.getRight().getOrElse(() => ''),
      shippingAddressId: params.shippingAddressId,
    );

    // 4. On success — clear cart and send notification
    if (orderResult.isRight()) {
      await _cart.clearCart(params.cartId);
      await _notifications.sendOrderConfirmation(
        orderId: orderResult.getRight().getOrElse(() => throw Error()).id,
      );
    }

    return orderResult;
  }
}
```

---

## Stream Use Case (Real-Time)

```dart
// features/messages/domain/usecases/watch_messages_usecase.dart
class WatchMessagesParams {
  const WatchMessagesParams({required this.conversationId});
  final String conversationId;
}

class WatchMessagesUseCase extends StreamUseCase<List<Message>, WatchMessagesParams> {
  const WatchMessagesUseCase(this._repository);
  final MessageRepository _repository;

  @override
  Stream<Either<Failure, List<Message>>> execute(WatchMessagesParams params) {
    return _repository.watchMessages(params.conversationId);
  }
}
```

---

## Riverpod Provider for Use Cases

```dart
// Registered in providers file
@riverpod
PlaceOrderUseCase placeOrderUseCase(Ref ref) => PlaceOrderUseCase(
  cartRepository: ref.watch(cartRepositoryProvider),
  orderRepository: ref.watch(orderRepositoryProvider),
  paymentRepository: ref.watch(paymentRepositoryProvider),
  notificationService: ref.watch(notificationServiceProvider),
);
```

---

## Testing Use Cases

```dart
// Unit test — no widget, no Flutter, no network
void main() {
  late RegisterUseCase sut;
  late MockAuthRepository mockAuth;
  late MockProfileRepository mockProfile;

  setUp(() {
    mockAuth = MockAuthRepository();
    mockProfile = MockProfileRepository();
    sut = RegisterUseCase(
      authRepository: mockAuth,
      profileRepository: mockProfile,
    );
  });

  test('returns ValidationFailure when password too short', () async {
    final result = await sut.execute(
      RegisterParams(
        email: 'test@test.com',
        password: 'abc',  // too short
        displayName: 'Test User',
        birthDate: DateTime(2000),
      ),
    );

    expect(result.isLeft(), true);
    result.fold(
      (failure) => expect(failure, isA<ValidationFailure>()),
      (_) => fail('Expected failure'),
    );
    verifyNever(() => mockAuth.register(email: any, password: any));
  });

  test('creates profile after successful registration', () async {
    when(() => mockAuth.register(email: any, password: any))
        .thenAnswer((_) async => Right(mockUser));
    when(() => mockProfile.createProfile(userId: any, displayName: any, birthDate: any))
        .thenAnswer((_) async => Right(mockUser));

    final result = await sut.execute(validParams);

    expect(result.isRight(), true);
    verify(() => mockProfile.createProfile(userId: mockUser.id, displayName: any, birthDate: any)).called(1);
  });
}
```

---

## Anti-Patterns

❌ **Use case importing Flutter** — domain is pure Dart; no `package:flutter` anywhere
❌ **Use case calling another use case** — extract shared logic into a domain service instead
❌ **Use case with `void execute()`** — always return `Either<Failure, T>` for error propagation
❌ **Repository logic in use case** — the use case orchestrates; the repository handles data access
❌ **UI logic in use case** — string formatting, widget states are NOT business rules

---

## Implementation Checklist

- [ ] One use case per business action (one `execute()` method)
- [ ] Input typed with a `Params` class (not raw strings)
- [ ] Returns `Either<Failure, T>` — no throwing exceptions
- [ ] Business rules validated before repository calls
- [ ] Zero Flutter or external package imports in use case
- [ ] Use case registered as a Riverpod provider
- [ ] Unit tested independently with mock repositories

---

## References

- [Clean Architecture — Use Cases](https://blog.cleancoder.com/uncle-bob/2012/08/13/the-clean-architecture.html)
- [Flutter Architecture — Use Cases](https://docs.flutter.dev/app-architecture/design-patterns/command)
- [fpdart — Either type](https://pub.dev/packages/fpdart)
