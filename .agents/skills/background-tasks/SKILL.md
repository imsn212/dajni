---
name: background-tasks
description: >
  Run code in the background using Workmanager. Covers executing tasks when the app is
  terminated, handling OS restrictions, scheduling periodic syncing, and best practices
  for battery life.
---

# Background Tasks

## Purpose

iOS and Android aggressively kill apps in the background to save battery. If you need to
sync data, download large files, or perform maintenance while the app is closed or in the
background, you must use OS-approved scheduling mechanisms. The `workmanager` package
wraps Android's WorkManager and iOS's BackgroundTasks framework to do this securely.

## When to Activate

- Periodic background syncing (e.g., fetching new messages every 15 minutes)
- Sending analytics or logs when the app is closed
- Completing a large upload/download if the user minimizes the app
- Processing local database cleanup tasks

## When NOT to Activate

- Exact-time alarms (e.g., a morning alarm clock). Workmanager executes *around* the scheduled time, not precisely on the second. Use `android_alarm_manager` or local notifications for exact timing.
- Continuous audio playback or GPS tracking. Those require Foreground Services, not background tasks.

---

## 1. Setup

```yaml
dependencies:
  workmanager: ^0.5.2
```

**OS Limitations:**
- **Android:** Tasks run reliably, even if the app is killed (unless swiped away by user on some custom ROMs like Xiaomi/Huawei).
- **iOS:** Extremely restrictive. Minimum interval is 15 minutes, but iOS decides *when* to run it based on battery level and user habits. It will NOT run if the user force-quits (swipes up) the app.

---

## 2. Defining the Top-Level Callback

Background tasks run in a separate Dart Isolate. They **do not** have access to the UI or your current Riverpod/BLoC state. You must initialize any required services (like Firebase or Isar) inside the callback.

**CRITICAL: The callback must be a top-level function or a static method.**

```dart
// lib/core/services/background_service.dart
import 'package:workmanager/workmanager.dart';
import 'package:firebase_core/firebase_core.dart';

// 1. Define task names
const String taskSyncData = "syncDataTask";

// 2. Top-level function
@pragma('vm:entry-point') // Mandatory if using AOT compilation (release mode)
void callbackDispatcher() {
  Workmanager().executeTask((taskName, inputData) async {
    try {
      // 3. Initialize necessary services (runs in a new isolate!)
      await Firebase.initializeApp();
      
      switch (taskName) {
        case taskSyncData:
          // Do heavy work here (e.g., API calls, DB writes)
          print("Background task running: Syncing data...");
          await _performSync();
          break;
      }
      
      // 4. Return success
      return Future.value(true);
    } catch (err) {
      print("Background task failed: $err");
      return Future.value(false); // Tells OS to retry later
    }
  });
}
```

---

## 3. Initialization & Scheduling (In UI/Main)

Initialize Workmanager in `main.dart` and schedule tasks.

```dart
// main.dart
void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // 1. Initialize Workmanager
  Workmanager().initialize(
    callbackDispatcher, // The top level function
    isInDebugMode: true, // Set to true to see logs in console. Remove in prod!
  );

  runApp(const MyApp());
}
```

### Scheduling a Periodic Task
Runs repeatedly (minimum 15 minutes).
```dart
void schedulePeriodicSync() {
  Workmanager().registerPeriodicTask(
    "unique-sync-id", // A unique name for this specific task
    taskSyncData,     // The task name defined in callbackDispatcher
    frequency: const Duration(hours: 1), // How often it should run
    constraints: Constraints(
      networkType: NetworkType.connected, // Only run if online
      requiresBatteryNotLow: true,        // Don't kill the user's battery
    ),
  );
}
```

### Scheduling a One-Off Task
Runs exactly once.
```dart
void scheduleOneOffUpload(String fileId) {
  Workmanager().registerOneOffTask(
    "upload-$fileId",
    "uploadTask",
    inputData: {'fileId': fileId}, // Pass simple primitive data
    initialDelay: const Duration(seconds: 10),
  );
}
```

---

## 4. Canceling Tasks

```dart
// Cancel a specific task
Workmanager().cancelByUniqueName("unique-sync-id");

// Cancel ALL tasks for the app
Workmanager().cancelAll();
```

---

## Anti-Patterns

❌ **Accessing UI or Providers in the callback** — The background isolate has zero knowledge of your UI, context, or active StateManagement providers. You must instantiate fresh Repositories/Services inside the callback.
❌ **Passing complex objects in `inputData`** — `inputData` only accepts primitives (String, int, bool, double). Pass an ID, and fetch the complex object from the database inside the callback.
❌ **Expecting exact timing** — "I set it for 15 minutes, but it ran after 40 minutes!" This is expected. Android/iOS batch background tasks to save battery.
❌ **Forgetting `@pragma('vm:entry-point')`** — The task will work in debug mode but instantly crash in release mode because the Dart compiler will strip the function out, thinking it's unused.

---

## Implementation Checklist

- [ ] Callback dispatcher is a top-level function or static method.
- [ ] `@pragma('vm:entry-point')` is applied to the callback dispatcher.
- [ ] Heavy dependencies (Firebase, Local DB) are initialized *inside* the callback dispatcher.
- [ ] Tasks use `Constraints` (like `networkType.connected`) to avoid wasting resources.
- [ ] Return `Future.value(true)` on success and `false` on failure to allow OS retries.

---

## References

- [Workmanager Package](https://pub.dev/packages/workmanager)
- [Android Background Tasks Guidelines](https://developer.android.com/guide/background)
- [iOS Background Execution](https://developer.apple.com/documentation/backgroundtasks)
