import 'package:flutter/material.dart';
import '../models/image_model.dart';

class ImageController extends ChangeNotifier {
  final Set<String> _cachedImages = {};
  
  // تحميل الصور مسبقاً
  Future<void> precacheImages(
    BuildContext context,
    List<ImageModel> images,
  ) async {
    for (final image in images) {
      if (!_cachedImages.contains(image.path)) {
        try {
          await precacheImage(AssetImage(image.path), context);
          _cachedImages.add(image.path);
        } catch (e) {
          debugPrint('خطأ في تحميل الصورة: ${image.path}');
        }
      }
    }
  }
  
  // تحميل صورة واحدة مسبقاً
  Future<void> precacheSingleImage(
    BuildContext context,
    String imagePath,
  ) async {
    if (!_cachedImages.contains(imagePath)) {
      try {
        await precacheImage(AssetImage(imagePath), context);
        _cachedImages.add(imagePath);
      } catch (e) {
        debugPrint('خطأ في تحميل الصورة: $imagePath');
      }
    }
  }
  
  // التحقق من تحميل الصورة
  bool isImageCached(String imagePath) {
    return _cachedImages.contains(imagePath);
  }
  
  // مسح الكاش
  void clearCache() {
    _cachedImages.clear();
    notifyListeners();
  }
}
