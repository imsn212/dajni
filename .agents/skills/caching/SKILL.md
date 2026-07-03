---
name: caching
description: >
  Implement data caching strategies in Flutter using Riverpod and Isar. Covers in-memory caching, 
  cache invalidation (keepAlive), and Stale-While-Revalidate patterns.
---

# Caching & Stale-While-Revalidate

## Purpose
Prevent redundant network requests, reduce latency, and provide a snappy user experience using Riverpod's built-in caching and Isar local storage.

## 1. Riverpod In-Memory Caching (keepAlive)
By default, auto-dispose providers destroy their state when nobody is listening. If you want to cache the data for a specific duration, use `keepAlive()` combined with a timer.

```dart
@riverpod
Future<User> fetchUser(FetchUserRef ref, String userId) async {
  // Keep the data alive for 5 minutes after the last listener is removed
  final link = ref.keepAlive();
  final timer = Timer(const Duration(minutes: 5), () {
    link.close(); // Destroy state after 5 mins
  });

  ref.onDispose(() => timer.cancel());

  return ref.watch(userRepositoryProvider).getUser(userId);
}
```

## 2. The Stale-While-Revalidate Pattern
Show cached data immediately from local storage (Isar), while simultaneously fetching fresh data from the network in the background to update the cache.

```dart
@riverpod
Stream<List<Post>> posts(PostsRef ref) async* {
  final repo = ref.watch(postRepositoryProvider);
  
  // 1. Yield Stale Data (Instant)
  final localData = await repo.getLocalPosts();
  if (localData.isNotEmpty) {
    yield localData; 
  }

  // 2. Revalidate (Background Network Request)
  final freshData = await repo.fetchRemotePosts();
  await repo.saveLocalPosts(freshData);
  
  // 3. Yield Fresh Data
  yield freshData;
}
```

## Checklist for AI
- [ ] Is `ref.keepAlive()` used correctly with a `Timer` to prevent memory leaks?
- [ ] For critical data, is the Stale-While-Revalidate pattern used to avoid showing loading spinners to the user?
