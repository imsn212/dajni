---
name: background-tasks
description: >
  Run Flutter code in the background using Workmanager or platform-approved scheduling.
  Covers isolate setup, OS restrictions, sync queues, constraints, and battery-safe periodic
  work. Use for offline sync, cleanup, uploads, and maintenance jobs.
---

# Background Tasks

## Purpose

Android and iOS limit background execution to protect battery. Use background tasks for work
that can run eventually, not at an exact second.

Good use cases:

- Offline sync queue processing.
- Periodic data refresh.
- Cleanup of local cache/database records.
- Completing uploads when the app is backgrounded.

Bad use cases:

- Exact alarms.
- Continuous GPS tracking.
- Continuous audio.
- UI work or showing dialogs.

## Package

At the time this skill was updated, pub.dev listed:

```yaml
dependencies:
  workmanager: ^0.9.0+3
```

Verify pub.dev before changing a real project dependency.

## Callback Rules

Background work runs in a separate Dart isolate.

- The callback must be top-level or static.
- Add `@pragma('vm:entry-point')`.
- Initialize Firebase, Isar, preferences, and services inside the callback.
- Do not access `BuildContext`, widgets, active providers, or UI state.
- Pass primitive `inputData`; load complex objects from local storage by ID.

```dart
const syncQueueTask = 'syncQueueTask';

@pragma('vm:entry-point')
void callbackDispatcher() {
  Workmanager().executeTask((taskName, inputData) async {
    try {
      switch (taskName) {
        case syncQueueTask:
          await processSyncQueue();
          return true;
      }

      return true;
    } catch (_) {
      return false;
    }
  });
}
```

## Initialization

```dart
Future<void> initializeBackgroundTasks() async {
  await Workmanager().initialize(
    callbackDispatcher,
    isInDebugMode: false,
  );
}
```

Keep initialization near app startup, but keep feature-specific scheduling in the relevant
service/controller.

## Scheduling

```dart
Future<void> scheduleSyncQueue() {
  return Workmanager().registerPeriodicTask(
    'sync-queue',
    syncQueueTask,
    frequency: const Duration(hours: 1),
    constraints: Constraints(
      networkType: NetworkType.connected,
      requiresBatteryNotLow: true,
    ),
  );
}
```

iOS may delay or skip tasks based on battery, usage patterns, and whether the user force-quit
the app. Design sync so it also runs when the app opens.

## Checklist For AI

- [ ] Is this eventual work rather than exact-time work?
- [ ] Is the callback top-level/static with `@pragma('vm:entry-point')`?
- [ ] Are dependencies initialized inside the background isolate?
- [ ] Are constraints used to protect battery and network?
- [ ] Does the app also recover/sync on foreground startup?
- [ ] Was the current package version verified before dependency edits?
