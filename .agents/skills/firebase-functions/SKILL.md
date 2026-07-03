---
name: firebase-functions
description: >
  Write and deploy Firebase Cloud Functions using Node.js/TypeScript. Covers HTTP triggers,
  Firestore triggers, background tasks, and calling functions securely from a Flutter app.
  Use when business logic must run securely on the server.
---

# Firebase Cloud Functions

## Purpose

While Flutter apps connect directly to Firestore, some operations **must** happen on a secure server.
For example: sending push notifications, processing payments, resizing uploaded images, or updating
massive amounts of data securely. Firebase Cloud Functions allow you to run backend code without
managing servers.

## When to Activate

- Implementing a payment gateway (Stripe, PayPal)
- Sending FCM push notifications or emails
- Running scheduled tasks (cron jobs, e.g., nightly database cleanup)
- Aggregating data (e.g., maintaining a "total likes" counter)
- Implementing custom Authentication claims (e.g., making a user an Admin)

## When NOT to Activate

- Simple CRUD operations (let the Flutter client read/write directly to Firestore using Security Rules)

---

## 1. Project Setup (TypeScript)

Cloud Functions are written in Node.js (TypeScript is highly recommended).

```bash
# In the root of your Flutter project
firebase init functions

# 1. Select TypeScript
# 2. Select ESLint
# 3. Install dependencies via npm
```

Your project will now have a `functions/` folder alongside `lib/`.

---

## 2. Calling Functions from Flutter (Callable Functions)

The most secure way to call a function from Flutter is an `onCall` trigger. It automatically handles authentication tokens, CORS, and data serialization.

### The Backend (TypeScript)
```typescript
// functions/src/index.ts
import * as functions from "firebase-functions";
import * as admin from "firebase-admin";

admin.initializeApp();

export const makeAdmin = functions.https.onCall(async (data, context) => {
  // 1. Check if the user calling the function is authenticated
  if (!context.auth) {
    throw new functions.https.HttpsError(
      "unauthenticated", "You must be logged in."
    );
  }

  // 2. Validate input
  const targetEmail = data.email;
  if (typeof targetEmail !== "string") {
    throw new functions.https.HttpsError(
      "invalid-argument", "Target email is required."
    );
  }

  try {
    // 3. Perform server-side action
    const user = await admin.auth().getUserByEmail(targetEmail);
    await admin.auth().setCustomUserClaims(user.uid, { admin: true });
    
    return { success: true, message: `Made ${targetEmail} an admin.` };
  } catch (error) {
    throw new functions.https.HttpsError("internal", "Failed to set claim.");
  }
});
```

### The Flutter Client (Dart)
```yaml
dependencies:
  cloud_functions: ^5.0.0
```
```dart
// features/admin/data/datasources/admin_remote_datasource.dart
Future<void> makeUserAdmin(String email) async {
  try {
    final functions = FirebaseFunctions.instance;
    // The name must match the export name in TypeScript exactly
    final callable = functions.httpsCallable('makeAdmin');
    
    final result = await callable.call({'email': email});
    print(result.data['message']);
  } on FirebaseFunctionsException catch (e) {
    // Handle specific backend errors
    if (e.code == 'unauthenticated') throw AuthFailure();
    if (e.code == 'invalid-argument') throw ValidationFailure();
    throw ServerFailure(500, e.message);
  }
}
```

---

## 3. Background Triggers (Firestore)

Sometimes you don't want the client to call a function. You want the function to run automatically when the database changes.

```typescript
// functions/src/index.ts
export const onPostCreated = functions.firestore
  .document("posts/{postId}")
  .onCreate(async (snap, context) => {
    const newPost = snap.data();
    const postId = context.params.postId;
    const authorId = newPost.authorId;

    // e.g., Update a counter on the user's profile
    const userRef = admin.firestore().collection("users").doc(authorId);
    
    await userRef.update({
      postCount: admin.firestore.FieldValue.increment(1)
    });
  });
```
*Note: Background triggers do not have a Flutter counterpart. They run entirely on the server.*

---

## 4. Scheduled Functions (Cron Jobs)

Run a function on a schedule.

```typescript
export const nightlyCleanup = functions.pubsub
  .schedule("every 24 hours")
  .onRun(async (context) => {
    const expiredSessions = admin.firestore()
      .collection("sessions")
      .where("expiresAt", "<", admin.firestore.Timestamp.now());
      
    const snap = await expiredSessions.get();
    
    const batch = admin.firestore().batch();
    snap.docs.forEach(doc => batch.delete(doc.ref));
    
    await batch.commit();
    console.log(`Deleted ${snap.size} expired sessions.`);
  });
```

---

## Anti-Patterns

❌ **HTTP Request (`onRequest`) instead of Callable (`onCall`)** — If a Flutter app is talking to your Firebase backend, ALWAYS use `onCall`. If you use `onRequest` (REST API), you have to manually parse headers, decode JWTs, handle CORS, and manage error serializations.
❌ **Putting CRUD logic in Functions unnecessarily** — A Cloud Function takes time to spin up ("cold start"). Writing to Firestore from Flutter takes 50ms. Calling a function to write to Firestore takes 1500ms. Only use functions when you *must* hide a secret or bypass security rules.
❌ **Infinite Loops (Trigger Warning)** — An `onUpdate` trigger that updates its own document will trigger itself again, running infinitely and costing thousands of dollars. Always check if the specific field you care about actually changed.

---

## Implementation Checklist

- [ ] Firebase CLI is used to initialize the `functions/` directory.
- [ ] TypeScript is used for type safety on the backend.
- [ ] Flutter client uses `FirebaseFunctions.instance.httpsCallable()` to communicate.
- [ ] Callable functions explicitly check `context.auth` before proceeding.
- [ ] Functions are deployed using `firebase deploy --only functions`.

---

## References

- [Firebase Functions Docs](https://firebase.google.com/docs/functions)
- [Calling Functions from Flutter](https://firebase.flutter.dev/docs/functions/overview/)
