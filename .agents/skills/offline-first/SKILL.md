---
name: offline-first
description: >
  Implement offline-first Flutter features using Isar or existing local database helpers.
  Covers local source of truth, optimistic writes, sync queues, conflict handling, and
  reactive UI. Use when a feature must keep working without internet.
---

# Offline-First Architecture

## Purpose

The app should keep core poultry/farm workflows usable when the network is slow or absent.
The local database is the source of truth; network sync is an enhancement, not a requirement
for rendering existing data.

## Read Flow

1. UI watches controller/provider state.
2. Controller/provider reads from repository or database helper.
3. Repository/database reads local data first.
4. Network refresh updates local data.
5. UI updates from local watchers or refreshed controller state.

The UI must not call remote APIs directly.

## Write Flow

Use optimistic local writes for user-entered data:

1. Validate input.
2. Save locally immediately.
3. Mark the record as `pendingSync` when remote sync is required.
4. Try remote sync.
5. On success, clear sync metadata.
6. On failure, keep the local record and queue a retry.

## Sync Queue Shape

```dart
@collection
class SyncQueueItem {
  Id id = Isar.autoIncrement;
  late String actionType;
  late String entityType;
  late String entityId;
  late String payloadJson;
  late DateTime createdAt;
  int retryCount = 0;
  String? lastError;
}
```

Process the queue when connectivity returns, when the app starts, or through a background task
if the platform allows it.

## Conflict Rules

Pick and document one rule per entity:

- `lastWriteWins`: acceptable for low-risk notes/settings.
- `serverWins`: acceptable for authoritative remote data such as prices.
- `manualReview`: use for business-critical records where data loss matters.

Never hide conflicts by overwriting silently if both local and remote data changed.

## Isar Watchers

Prefer reactive local streams for lists and dashboards.

```dart
final cycleRecordsProvider = StreamProvider<List<DailyRecord>>((ref) {
  final isar = ref.watch(isarProvider);
  return isar.dailyRecords.where().watch(fireImmediately: true);
});
```

## Checklist For AI

- [ ] Does every UI read go through local state/repository instead of a remote API call?
- [ ] Are writes saved locally before remote sync?
- [ ] Is there a retry queue or explicit offline fallback?
- [ ] Are conflicts handled with a documented rule?
- [ ] Does the UI expose pending/synced/error states where users need to trust the data?
