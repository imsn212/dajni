---
name: caching
description: >
  Implement caching in Flutter using Riverpod, Isar, in-memory state, and stale-while-revalidate.
  Use when data is loaded from services, APIs, local databases, weather endpoints, market pages,
  ads, or expensive calculators and the UI should avoid unnecessary loading.
---

# Caching And Stale-While-Revalidate

## Purpose

Reduce repeated work and make screens feel instant. Cache at the closest sensible layer:
controller/provider for short-lived UI state, Isar for durable app data, and simple app
preferences for small settings.

## Choose The Cache Level

| Data type | Preferred cache |
|---|---|
| Screen state while navigating back | Controller/provider memory |
| API result that can be reused for minutes | In-memory cache with TTL |
| Durable user/business data | Isar or existing local database helper |
| Settings/location choice | SharedPreferences or existing preferences helper |
| Computed calculator result | Memoize only if calculation is expensive or repeated |

## In-Memory TTL Pattern

Use a timestamp, not just a stored value. A stale value without a TTL becomes a hidden bug.

```dart
class CachedValue<T> {
  const CachedValue(this.value, this.fetchedAt);

  final T value;
  final DateTime fetchedAt;

  bool isFresh(Duration ttl) => DateTime.now().difference(fetchedAt) < ttl;
}
```

For Riverpod generated providers, use `ref.keepAlive()` with a timer when the cache should
survive temporary navigation away from the screen.

```dart
@riverpod
Future<WeatherModel> weather(WeatherRef ref, String cityId) async {
  final link = ref.keepAlive();
  final timer = Timer(const Duration(minutes: 10), link.close);
  ref.onDispose(timer.cancel);

  return ref.watch(weatherServiceProvider).fetchWeather(cityId);
}
```

## Stale-While-Revalidate

Show local data first, then refresh in the background and update the store.

```dart
Stream<List<AdModel>> watchAds(AdRepository repo) async* {
  final localAds = await repo.getLocalAds();
  if (localAds.isNotEmpty) {
    yield localAds;
  }

  final freshAds = await repo.fetchRemoteAds();
  await repo.saveLocalAds(freshAds);
  yield freshAds;
}
```

## Repository Rules

- The UI should ask a controller/provider for data.
- The controller/provider asks a service or repository.
- The service/repository owns cache freshness decisions.
- Never duplicate cache logic in multiple pages.
- Add a manual refresh path for user-visible data such as weather, prices, ads, and dashboards.

## Failure Behavior

- If refresh fails and cached data exists, show cached data plus a non-blocking error/refresh state.
- If refresh fails and no cached data exists, show a proper empty/error state.
- Do not silently swallow refresh errors in debug builds; log enough context to diagnose.

## Checklist For AI

- [ ] Is there a clear TTL or invalidation rule?
- [ ] Is cache logic centralized in a service/repository/controller rather than copied in UI?
- [ ] Does the screen show cached data before network refresh when possible?
- [ ] Does manual refresh bypass or update the cache?
- [ ] Are stale data and refresh errors represented honestly in the UI state?
