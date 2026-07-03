---
name: firestore-data-modeling
description: >
  Design NoSQL data models for Cloud Firestore in Flutter. Covers collections vs subcollections, 
  denormalization, references, and mapping JSON to Dart Data Classes (Freezed/Serializable).
---

# Firestore Data Modeling & Freezed

## Purpose
Design immutable, type-safe data models for Firestore using `freezed` and `json_serializable`. Enforces clean conversion of Firestore types (like `Timestamp`) to Dart types (`DateTime`).

## 1. The Standard Model Structure
Every Firestore model must use `@freezed` to ensure immutability (`copyWith` support) and type-safe JSON conversion.

```dart
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

part 'user_model.freezed.dart';
part 'user_model.g.dart';

@freezed
class UserModel with _$UserModel {
  const factory UserModel({
    // ID is usually fetched from DocumentSnapshot, not data.
    @JsonKey(includeFromJson: false, includeToJson: false) @Default('') String id,
    required String name,
    @JsonKey(fromJson: _dateTimeFromTimestamp, toJson: _dateTimeToTimestamp)
    required DateTime createdAt,
  }) = _UserModel;

  factory UserModel.fromJson(Map<String, dynamic> json) => _$UserModelFromJson(json);
}

// Global Converters for Firestore Timestamp
DateTime _dateTimeFromTimestamp(Timestamp timestamp) => timestamp.toDate();
Timestamp _dateTimeToTimestamp(DateTime date) => Timestamp.fromDate(date);
```

## 2. Handling Document IDs
In Firestore, the ID is metadata on the `DocumentSnapshot`, not a field in the `.data()`.
- Define `id` in the Freezed model, but exclude it from JSON serialization.
- Manually inject the ID when mapping the snapshot.

```dart
factory UserModel.fromFirestore(DocumentSnapshot doc) {
  final data = doc.data() as Map<String, dynamic>;
  return UserModel.fromJson(data).copyWith(id: doc.id);
}
```

## 3. Collections vs Subcollections
- **Large, unbounded lists** (e.g., all posts across the app) → Root Collection (`/posts`).
- **Hierarchical, scoped lists** (e.g., a user's private settings or order history) → Subcollection (`/users/{uid}/orders`).
- **Do not deeply nest:** Avoid going deeper than `Collection > Doc > Subcollection > Doc`.

## 4. Denormalization (Read Optimization)
Firestore charges per read. If you frequently need a user's name on a Post, store the user's name directly in the Post document instead of doing a separate read (Join). Update the name in the Post via a Cloud Function if the user changes it.

## Checklist for AI
- [ ] Is `freezed` and `json_serializable` used for the model?
- [ ] Are Firestore `Timestamp` objects properly converted to `DateTime` using custom `@JsonKey` functions?
- [ ] Is the document ID handled outside of standard JSON serialization?
