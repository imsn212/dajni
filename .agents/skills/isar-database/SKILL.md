---
name: isar-database
description: >
  Implement local data storage using Isar Database. Covers schema definition, CRUD operations,
  queries, and watchers (streams). Use when building offline-first apps or caching remote data
  locally for high performance.
---

# Isar Database

## Purpose

Isar is an extremely fast, NoSQL local database built specifically for Flutter. It is the modern
replacement for SQLite, Hive, and SharedPreferences for structured data. This skill covers how
to define schemas, perform CRUD operations, and listen to real-time changes in the database to
drive reactive UIs.

## When to Activate

- Implementing an Offline-First architecture (caching API data)
- Storing complex user preferences, history, or favorites locally
- Replacing Hive (if needing complex queries) or sqflite (if needing better performance and NoSQL)
- When the app needs to query local data with complex filters (e.g., full-text search)

## When NOT to Activate

- Storing a single primitive value like `hasSeenOnboarding` (use `shared_preferences` instead)
- Storing sensitive tokens (use `flutter_secure_storage`)

---

## 1. Setup & Initialization

```yaml
dependencies:
  isar: ^3.1.0
  isar_flutter_libs: ^3.1.0
  path_provider: ^2.1.1
dev_dependencies:
  build_runner: ^2.4.0
  isar_generator: ^3.1.0
```

Isar must be opened before the app runs, or lazily provided.

```dart
// main.dart
void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  final dir = await getApplicationDocumentsDirectory();
  final isar = await Isar.open(
    [UserSchema, ProductSchema], // Add all generated schemas here
    directory: dir.path,
  );

  runApp(
    ProviderScope(
      overrides: [
        isarProvider.overrideWithValue(isar),
      ],
      child: const MyApp(),
    ),
  );
}

@riverpod
Isar isar(Ref ref) => throw UnimplementedError('Initialized in main');
```

---

## 2. Defining Schemas (Collections)

Isar uses annotations to generate schemas. Run `dart run build_runner build` after creating these.

```dart
// data/models/product_local.dart
import 'package:isar/isar.dart';

part 'product_local.g.dart';

@collection
class ProductLocal {
  // 1. Every collection needs an ID. 
  // Isar.autoIncrement generates a unique int automatically.
  Id id = Isar.autoIncrement;

  // 2. Indexes speed up queries. Use IndexType.value for exact matches.
  @Index(type: IndexType.value)
  late String remoteId; // The string ID from Firebase/REST API

  late String name;
  late double price;
  late String category;

  // 3. Full-text search index
  @Index(type: IndexType.words)
  late String description;

  // Optional: Map to domain entity
  Product toEntity() => Product(id: remoteId, name: name, price: price);
}
```

---

## 3. CRUD Operations

All writes must happen inside a transaction (`writeTxn`).

```dart
class ProductLocalDataSource {
  ProductLocalDataSource(this.isar);
  final Isar isar;

  // CREATE / UPDATE (Put)
  Future<void> saveProduct(ProductLocal product) async {
    await isar.writeTxn(() async {
      await isar.productLocals.put(product); // insert or update based on id
    });
  }

  // BATCH INSERT (Much faster than individual puts)
  Future<void> saveMany(List<ProductLocal> products) async {
    await isar.writeTxn(() async {
      await isar.productLocals.putAll(products);
    });
  }

  // READ (Query)
  Future<List<ProductLocal>> getCategory(String category) async {
    return await isar.productLocals
        .filter()
        .categoryEqualTo(category)
        .findAll();
  }

  // DELETE
  Future<void> deleteProduct(int id) async {
    await isar.writeTxn(() async {
      await isar.productLocals.delete(id);
    });
  }
}
```

---

## 4. Watchers (Real-time UI Updates)

The most powerful feature of Isar is `watch()`. It emits a new stream every time the queried data changes. This powers offline-first apps.

```dart
// In Data Source:
Stream<List<ProductLocal>> watchFavorites() {
  // Watch all products where isFavorite == true.
  // The stream updates immediately when ANY product changes its favorite status.
  return isar.productLocals
      .filter()
      .isFavoriteEqualTo(true)
      .watch(fireImmediately: true);
}

// In Repository:
@override
Stream<List<Product>> getFavorites() {
  return _localDataSource.watchFavorites()
      .map((locals) => locals.map((l) => l.toEntity()).toList());
}

// In UI (Riverpod):
final favorites = ref.watch(favoritesStreamProvider);
```

---

## 5. Relationships (Links)

Isar supports relationships between collections.

```dart
@collection
class UserLocal {
  Id id = Isar.autoIncrement;
  late String name;

  // One-to-Many relationship (User has many Posts)
  final posts = IsarLinks<PostLocal>();
}

@collection
class PostLocal {
  Id id = Isar.autoIncrement;
  late String title;
  
  // Backlink (Post belongs to User)
  @Backlink(to: 'posts')
  final author = IsarLink<UserLocal>();
}

// Saving linked data
await isar.writeTxn(() async {
  await isar.userLocals.put(user);
  await isar.postLocals.put(post);
  
  user.posts.add(post);
  await user.posts.save(); // Crucial: You must save the link explicitly
});
```

---

## Anti-Patterns

❌ **Doing database writes outside `writeTxn`** — Isar will throw an error. All writes must be transacted.
❌ **Using `String` as the Isar `Id`** — Isar `Id` must be a 64-bit integer. Store your UUIDs/Firebase IDs in a separate field (e.g., `remoteId`) and index it.
❌ **Storing UI state in Isar** — Database is for persistence. Use Riverpod/State for ephemeral UI states (like "is this dropdown open?").
❌ **Forgetting `fireImmediately: true`** — When using `.watch()`, you usually want the current data right now, plus future updates.

---

## Implementation Checklist

- [ ] `Isar.open()` is called during app initialization with all generated schemas.
- [ ] Schema classes are annotated with `@collection`.
- [ ] `Id` fields are integers (using `Isar.autoIncrement` if needed).
- [ ] String identifiers (UUIDs) are stored in a separate `@Index` field.
- [ ] All insert, update, and delete operations are wrapped in `writeTxn`.
- [ ] `watch()` streams are used to keep the UI in sync with the local database.

---

## References

- [Isar Database Documentation](https://isar.dev/)
- [Isar Queries & Filters](https://isar.dev/queries)
- [Flutter Offline First Architecture](https://docs.flutter.dev/data-and-backend/state-mgmt/offline)
