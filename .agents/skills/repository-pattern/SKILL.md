---
name: repository-pattern
description: >
  Implement the repository pattern in Flutter to abstract data access behind clean interfaces.
  Covers abstract repository contracts, data source composition, caching strategy,
  offline fallback, and mapper patterns. Use when building data access layers.
---

# Repository Pattern

## Purpose

The repository pattern creates a clean boundary between your business logic and data sources.
Your app doesn't know or care whether data comes from Firebase, a REST API, a local Isar
database, or a mock. The repository handles that. This makes features testable, data sources
swappable, and business logic pure.

## When to Activate

- Creating any data access layer (API calls, database reads, local storage)
- When a feature needs both remote and local data (offline-first pattern)
- Switching data sources without rewriting business logic
- Writing unit tests that don't hit real networks or databases

## When NOT to Activate

- Purely local UI state with no external data
- Simple one-off `SharedPreferences` reads for app settings (a service is simpler)

---

## Pattern Structure

```
domain/repositories/
  user_repository.dart           ← Abstract interface (contract)

data/
  datasources/
    user_remote_datasource.dart  ← Firebase / REST API
    user_local_datasource.dart   ← Isar / sqflite / SharedPreferences
  models/
    user_model.dart              ← JSON-serializable, has .toEntity()
  repositories/
    user_repository_impl.dart    ← Implements the interface, composes data sources
```

---

## Step 1 — Define the Interface (Domain)

```dart
// domain/repositories/product_repository.dart
abstract class ProductRepository {
  /// Fetch products — returns cached data first, then updates from remote
  Future<Either<Failure, List<Product>>> getProducts({
    ProductCategory? category,
    int page = 1,
    int pageSize = 20,
  });

  /// Get a single product by ID
  Future<Either<Failure, Product>> getProduct(String id);

  /// Watch a product for real-time updates (Firestore streams, etc.)
  Stream<Either<Failure, Product>> watchProduct(String id);

  /// Save product locally (e.g., user's favorites)
  Future<Either<Failure, void>> saveProduct(Product product);

  /// Remove from local storage
  Future<Either<Failure, void>> removeProduct(String id);
}
```

---

## Step 2 — Data Sources

**Remote Data Source:**
```dart
// data/datasources/product_remote_datasource.dart
abstract class ProductRemoteDataSource {
  Future<List<ProductModel>> fetchProducts({
    String? categoryId,
    int page = 1,
    int pageSize = 20,
  });
  Future<ProductModel> fetchProduct(String id);
}

class ProductRemoteDataSourceImpl implements ProductRemoteDataSource {
  const ProductRemoteDataSourceImpl({required Dio dio}) : _dio = dio;
  final Dio _dio;

  @override
  Future<List<ProductModel>> fetchProducts({
    String? categoryId,
    int page = 1,
    int pageSize = 20,
  }) async {
    final response = await _dio.get(
      '/products',
      queryParameters: {
        if (categoryId != null) 'category': categoryId,
        'page': page,
        'limit': pageSize,
      },
    );
    return (response.data['data'] as List)
        .map((json) => ProductModel.fromJson(json as Map<String, dynamic>))
        .toList();
  }
}
```

**Local Data Source:**
```dart
// data/datasources/product_local_datasource.dart
abstract class ProductLocalDataSource {
  Future<List<ProductModel>?> getCachedProducts(String? categoryId);
  Future<void> cacheProducts(List<ProductModel> products, String? categoryId);
  Future<ProductModel?> getCachedProduct(String id);
  Future<void> cacheProduct(ProductModel product);
  Future<void> clearCache();
}

class ProductLocalDataSourceImpl implements ProductLocalDataSource {
  const ProductLocalDataSourceImpl({required Isar isar}) : _isar = isar;
  final Isar _isar;

  @override
  Future<List<ProductModel>?> getCachedProducts(String? categoryId) async {
    final cached = await _isar.productCaches
        .filter()
        .categoryIdEqualTo(categoryId)
        .findAll();
    if (cached.isEmpty) return null;
    // Check TTL
    final firstEntry = cached.first;
    if (DateTime.now().difference(firstEntry.cachedAt) > const Duration(hours: 1)) {
      return null; // Cache expired
    }
    return cached.map((c) => c.toModel()).toList();
  }
}
```

---

## Step 3 — Repository Implementation

```dart
// data/repositories/product_repository_impl.dart
class ProductRepositoryImpl implements ProductRepository {
  const ProductRepositoryImpl({
    required ProductRemoteDataSource remote,
    required ProductLocalDataSource local,
  }) : _remote = remote, _local = local;

  final ProductRemoteDataSource _remote;
  final ProductLocalDataSource _local;

  @override
  Future<Either<Failure, List<Product>>> getProducts({
    ProductCategory? category,
    int page = 1,
    int pageSize = 20,
  }) async {
    final categoryId = category?.id;

    // 1. Try cache first (for page 1 requests)
    if (page == 1) {
      final cached = await _local.getCachedProducts(categoryId);
      if (cached != null) {
        // Return cache, then refresh in background
        _refreshInBackground(categoryId: categoryId);
        return Right(cached.map((m) => m.toEntity()).toList());
      }
    }

    // 2. Fetch from remote
    try {
      final models = await _remote.fetchProducts(
        categoryId: categoryId,
        page: page,
        pageSize: pageSize,
      );
      // Cache fresh data
      if (page == 1) await _local.cacheProducts(models, categoryId);
      return Right(models.map((m) => m.toEntity()).toList());
    } on DioException catch (e) {
      return Left(_handleDioError(e));
    } catch (e) {
      return Left(ServerFailure(500, e.toString()));
    }
  }

  Failure _handleDioError(DioException e) {
    return switch (e.type) {
      DioExceptionType.connectionTimeout ||
      DioExceptionType.receiveTimeout => const NetworkFailure('Connection timeout'),
      DioExceptionType.badResponse => ServerFailure(
          e.response?.statusCode ?? 500,
          e.response?.statusMessage ?? 'Server error',
        ),
      _ => const NetworkFailure(),
    };
  }

  Future<void> _refreshInBackground({String? categoryId}) async {
    try {
      final fresh = await _remote.fetchProducts(categoryId: categoryId);
      await _local.cacheProducts(fresh, categoryId);
    } catch (_) {
      // Background refresh failure is silent — user already has cached data
    }
  }
}
```

---

## Step 4 — Wire via Riverpod

```dart
// Providers
@riverpod
ProductRemoteDataSource productRemoteDataSource(Ref ref) =>
    ProductRemoteDataSourceImpl(dio: ref.watch(dioProvider));

@riverpod
ProductLocalDataSource productLocalDataSource(Ref ref) =>
    ProductLocalDataSourceImpl(isar: ref.watch(isarProvider));

@riverpod
ProductRepository productRepository(Ref ref) => ProductRepositoryImpl(
  remote: ref.watch(productRemoteDataSourceProvider),
  local: ref.watch(productLocalDataSourceProvider),
);

@riverpod
GetProductsUseCase getProductsUseCase(Ref ref) =>
    GetProductsUseCase(ref.watch(productRepositoryProvider));
```

---

## Mapper Pattern

Models (data layer) must convert to entities (domain layer):

```dart
// Extension-based mappers (cleaner than methods on the model)
extension ProductModelMapper on ProductModel {
  Product toEntity() => Product(
    id: id,
    name: name,
    price: Price(amount: price, currency: currency),
    category: ProductCategory.fromId(categoryId),
    images: imageUrls.map(ProductImage.new).toList(),
    stockCount: stockCount,
    isAvailable: stockCount > 0,
  );
}

extension ProductMapper on Product {
  ProductModel toModel() => ProductModel(
    id: id,
    name: name,
    price: price.amount,
    currency: price.currency,
    categoryId: category.id,
    imageUrls: images.map((i) => i.url).toList(),
    stockCount: stockCount,
  );
}
```

---

## Anti-Patterns

❌ **Calling `Dio.get()` directly in a widget or provider** — no abstraction, untestable
❌ **Returning raw JSON `Map<String, dynamic>` from repository** — domain must not know about JSON
❌ **Mixing local and remote logic in data sources** — keep each data source single-purpose
❌ **Repository throwing exceptions** — return `Either<Failure, T>` instead
❌ **Caching in the domain use case** — caching is a data concern; belongs in repository
❌ **One repository for all features** — each feature has its own repository

---

## Implementation Checklist

- [ ] Abstract repository interface defined in `domain/repositories/`
- [ ] Concrete implementation in `data/repositories/` with `Impl` suffix
- [ ] Separate remote and local data sources (single responsibility)
- [ ] All errors mapped to `Failure` types (never raw exceptions)
- [ ] Models have `.toEntity()` mapper method or extension
- [ ] Repository wired via Riverpod provider
- [ ] Cache TTL strategy implemented for remote data
- [ ] Repository implementation unit tested with mock data sources

---

## Recommended Packages

- `fpdart: ^1.1.0` — `Either<Failure, T>` type
- `dio: ^5.0.0` — HTTP client for remote data source
- `isar: ^3.1.0` — Local database for local data source
- `mocktail: ^1.0.0` — Mock data sources in tests

---

## References

- [Repository Pattern — Flutter Architecture](https://docs.flutter.dev/app-architecture/design-patterns/repository)
- [Clean Architecture Layers](https://blog.cleancoder.com/uncle-bob/2012/08/13/the-clean-architecture.html)
