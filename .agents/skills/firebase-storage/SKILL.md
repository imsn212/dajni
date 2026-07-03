---
name: firebase-storage
description: >
  Implement file uploads and downloads using Firebase Cloud Storage in Flutter. Covers
  image picking, compression, upload progress tracking, generating download URLs, and
  caching images locally.
---

# Firebase Cloud Storage

## Purpose

Firestore has a strict 1MB limit per document, making it impossible to store images or large files
directly in the database. Firebase Cloud Storage is designed exactly for this: storing user-generated
content like profile pictures, videos, and PDFs. This skill covers the pipeline from picking a file
on the device to uploading it, securing it, and displaying it in the app.

## When to Activate

- Implementing a "Profile Picture" upload feature
- Building a chat app that sends image/audio attachments
- Uploading documents or receipts

## When NOT to Activate

- Storing simple text, JSON, or configuration data (use Firestore)
- If the app requires a CDN with specific edge-computing transformations (consider Cloudinary or Imgix instead)

---

## 1. Setup

```yaml
dependencies:
  firebase_storage: ^11.6.0
  image_picker: ^1.1.0  # For getting images from camera/gallery
  image_cropper: ^7.0.0 # Highly recommended for profile pics
  flutter_image_compress: ^8.0.0 # Crucial to save bandwidth
  cached_network_image: ^3.3.0 # For displaying the uploaded images
```

---

## 2. The Upload Pipeline (Clean Architecture)

Uploading a file involves multiple steps. Hide this complexity inside a Service or Repository.

### Step 1: Pick and Compress (UI/Service layer)
Never upload a raw 12MB photo from a modern smartphone. Always compress it first.

```dart
// core/utils/image_picker_service.dart
class ImageService {
  final ImagePicker _picker = ImagePicker();

  Future<File?> pickAndCompressImage() async {
    // 1. Pick
    final XFile? image = await _picker.pickImage(source: ImageSource.gallery);
    if (image == null) return null;

    // 2. Compress
    final dir = await getTemporaryDirectory();
    final targetPath = '${dir.absolute.path}/temp_${DateTime.now().millisecondsSinceEpoch}.jpg';
    
    final compressedFile = await FlutterImageCompress.compressAndGetFile(
      image.path, 
      targetPath,
      quality: 70, // 70% quality is usually indistinguishable but 1/5 the size
      minWidth: 1024,
      minHeight: 1024,
    );
    
    return compressedFile != null ? File(compressedFile.path) : null;
  }
}
```

### Step 2: Upload to Firebase Storage (Data Layer)
```dart
// data/repositories/storage_repository_impl.dart
class StorageRepositoryImpl {
  final FirebaseStorage _storage = FirebaseStorage.instance;

  Future<String> uploadProfilePicture(String userId, File file) async {
    try {
      // 1. Create a reference (path)
      // e.g., users/12345/profile.jpg
      final ref = _storage.ref().child('users').child(userId).child('profile.jpg');
      
      // 2. Upload file
      // Note: For large files, use uploadTask.snapshotEvents to track progress
      await ref.putFile(file);
      
      // 3. Get the public download URL to store in Firestore
      final downloadUrl = await ref.getDownloadURL();
      return downloadUrl;
      
    } catch (e) {
      throw StorageFailure('Failed to upload image: ${e.toString()}');
    }
  }
}
```

### Step 3: Save URL to Firestore
Storage doesn't organize data, it just holds files. You must save the resulting URL to Firestore so the app knows how to find it.

```dart
// In a UseCase or Notifier
final imageUrl = await _storageRepo.uploadProfilePicture(user.id, file);
await _userRepo.updateProfilePicture(user.id, imageUrl);
```

---

## 3. Displaying Images

Never use the default `Image.network()` for Firebase Storage URLs. It does not cache the image, meaning every time the user opens the app, it downloads the image again, costing you bandwidth money and slowing down the UI.

Use `cached_network_image`.

```dart
// ✅ Cached Network Image
CachedNetworkImage(
  imageUrl: user.profilePictureUrl, // The URL retrieved from Firestore
  placeholder: (context, url) => const CircularProgressIndicator(),
  errorWidget: (context, url, error) => const Icon(Icons.person),
  imageBuilder: (context, imageProvider) => CircleAvatar(
    backgroundImage: imageProvider,
  ),
)
```

---

## 4. Security Rules (Crucial)

Just like Firestore, Storage needs rules.

```javascript
// storage.rules
rules_version = '2';
service firebase.storage {
  match /b/{bucket}/o {
    
    // Profile pictures
    match /users/{userId}/profile.jpg {
      // Anyone can see a profile picture
      allow read: if true;
      
      // Only the owning user can upload it
      // Must be an image, must be under 5MB
      allow write: if request.auth != null 
                   && request.auth.uid == userId
                   && request.resource.contentType.matches('image/.*')
                   && request.resource.size < 5 * 1024 * 1024;
    }
  }
}
```

---

## Anti-Patterns

❌ **Uploading raw uncompressed photos** — Mobile data is expensive, and Firebase Storage bandwidth costs money. Always compress using `flutter_image_compress` before uploading.
❌ **Using `Image.network()`** — Always use `CachedNetworkImage` to prevent redundant downloads.
❌ **Storing the GS URI (`gs://...`) in Firestore** — Store the HTTPS download URL instead (from `ref.getDownloadURL()`). The client app needs an HTTP URL to display the image.

---

## Implementation Checklist

- [ ] Images are compressed locally before being uploaded.
- [ ] Unique file paths are generated (e.g., using `userId` or UUIDs) to prevent overwriting unrelated files.
- [ ] `getDownloadURL()` is called after upload, and the URL is saved to Firestore.
- [ ] Images are displayed in the UI using `CachedNetworkImage`.
- [ ] Storage Security Rules are configured to restrict uploads by file size, content type, and authentication status.

---

## References

- [Firebase Storage for Flutter](https://firebase.flutter.dev/docs/storage/overview)
- [Cached Network Image Package](https://pub.dev/packages/cached_network_image)
- [Flutter Image Compress](https://pub.dev/packages/flutter_image_compress)
