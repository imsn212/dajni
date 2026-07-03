---
name: offline-first
description: >
  Implement offline-first architecture in Flutter using Isar. Covers caching strategies, local databases as a single source of truth, 
  network connectivity checks, and syncing state. Use when building apps that must function seamlessly without an internet connection.
---

# Offline-First Architecture (Isar & Repository Pattern)

## Purpose
Ensure the application functions perfectly offline, using a local database (Isar) as the "Single Source of Truth." The UI should never interact with the remote API directly.

## 1. The Single Source of Truth Pattern
All reads by the UI must come from the Local Database.
- **UI** calls `Repository.fetchData()`
- **Repository** checks if it should fetch from network.
  - If Online: Fetch from API -> Save to Isar -> Return Isar Data.
  - If Offline: Return Isar Data immediately.

## 2. Local-First Write Flow
All writes must prioritize the local database first to ensure immediate UI feedback (Optimistic UI).
1. UI triggers a write action (e.g., `addChicken()`).
2. Repository saves the `Chicken` to Isar immediately.
3. Repository pushes the change to the API.
4. If the API push fails (offline), add the action to a **Sync Queue** (a separate Isar collection).

## 3. The Sync Queue
Create an Isar collection to hold pending actions.
```dart
@collection
class SyncQueueItem {
  Id id = Isar.autoIncrement;
  late String actionType; // e.g., 'CREATE_CHICKEN'
  late String payloadJson; // Data to send
  late DateTime createdAt;
}
```
Use a background worker (like `workmanager`) or listen to `connectivity_plus` to process the queue when the internet returns.

## 4. Reactive UI with Isar Watchers
Instead of manually updating state after a database write, bind the UI to Isar's reactive streams.

```dart
// Riverpod StreamProvider watching Isar
final chickensProvider = StreamProvider<List<Chicken>>((ref) {
  final isar = ref.watch(isarProvider);
  // Watch the collection. UI updates automatically when data changes (local or network sync).
  return isar.chickens.where().watch(fireImmediately: true);
});
```

## Checklist for AI
- [ ] Does the UI interact with the API directly? (❌ FAIL - Must go through Repository -> Isar).
- [ ] Is `isar.watch()` or a Stream used to keep the UI perfectly synced with local data?
- [ ] Is there a mechanism (Sync Queue or Fallback) for writes that occur while offline?
