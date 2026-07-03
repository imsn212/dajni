---
name: firebase-security-rules
description: >
  Write and structure Firebase Security Rules for Firestore and Storage. Covers authentication checks, 
  data validation, role-based access control (RBAC), and testing rules. Use when deploying a Firebase app or modifying database schemas.
---

# Firebase Security Rules (Best Practices)

## Purpose
Ensure data security and integrity in Firestore/Storage based on community best practices and "Deny-by-Default" architecture. Never use `allow read, write: if true;`.

## 1. Deny-by-Default Architecture
Always lock down the database first. Explicitly open paths only when needed.

```javascript
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    // ❌ DO NOT DO THIS
    // match /{document=**} { allow read, write: if true; }

    // ✅ DO THIS (Deny by default)
    match /{document=**} {
      allow read, write: if false;
    }
    
    // Explicit rules follow...
  }
}
```

## 2. Authentication & Ownership (Least Privilege)
Verify the user is logged in, and verify they own the data they are trying to access.

```javascript
match /users/{userId} {
  // Anyone logged in can read public profile
  allow read: if request.auth != null;
  // Only the owner can edit their document
  allow write: if request.auth != null && request.auth.uid == userId;
}
```

## 3. Data Integrity & Schema Validation
Security rules must validate the *shape* and *types* of data being written to prevent corrupt data from client apps.

```javascript
match /posts/{postId} {
  allow create: if request.auth != null 
    && request.resource.data.keys().hasAll(['title', 'content', 'authorId'])
    && request.resource.data.title is string
    && request.resource.data.title.size() > 0
    && request.resource.data.title.size() <= 100
    && request.resource.data.authorId == request.auth.uid;
}
```

## 4. Role-Based Access Control (RBAC)
For complex apps, store roles in custom claims or a specific `/roles/` collection.

```javascript
function isAdmin() {
  return request.auth.token.admin == true; // Custom Claim
}
```

## Checklist for AI
- [ ] Are all rules wrapped in a `match /{document=**} { allow read, write: if false; }` fallback?
- [ ] Is `request.auth != null` checked on every private route?
- [ ] Are incoming writes validated using `request.resource.data` to enforce types and required fields?
- [ ] Were emulator tests considered before deployment?
