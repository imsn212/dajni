import 'package:flutter/material.dart';
import 'models/disease_model.dart';
import 'widgets/full_screen_image_viewer.dart';

/// صفحة معرض صور المرض - تستخدم GridView.builder للتحميل الكسول
/// تعرض جميع صور المرض في شبكة 3 أعمدة مع إمكانية فتح أي صورة بملء الشاشة
class DiseaseGalleryPage extends StatelessWidget {
  /// بيانات المرض الكاملة
  final DiseaseModel disease;

  const DiseaseGalleryPage({
    super.key,
    required this.disease,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F7F7),
      appBar: AppBar(
        title: Text('صور ${disease.displayName.isNotEmpty ? disease.displayName : disease.name}'),
        centerTitle: true,
        backgroundColor: Colors.white,
        foregroundColor: Colors.black87,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
        // عداد الصور في الشريط العلوي
        actions: [
          Padding(
            padding: const EdgeInsets.only(left: 16),
            child: Center(
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.blue.shade50,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  '${disease.images.length} صورة',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: Colors.blue.shade700,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
      body: disease.images.isEmpty
          ? _buildEmptyState()
          : GridView.builder(
              padding: const EdgeInsets.all(4),
              // التحميل الكسول - يحمّل فقط الصور المرئية
              cacheExtent: 200,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 3,
                crossAxisSpacing: 4,
                mainAxisSpacing: 4,
              ),
              itemCount: disease.images.length,
              itemBuilder: (context, index) {
                return _buildImageTile(context, index);
              },
            ),
    );
  }

  /// بناء بلاطة صورة واحدة في الشبكة
  Widget _buildImageTile(BuildContext context, int index) {
    final image = disease.images[index];

    return GestureDetector(
      onTap: () => _openFullScreenViewer(context, index),
      child: Hero(
        tag: 'disease_image_$index',
        child: Stack(
          fit: StackFit.expand,
          children: [
            // الصورة - تحميل كسول مع تصغير في الذاكرة
            Image.asset(
              image.path,
              fit: BoxFit.cover,
              cacheWidth: 300, // تصغير الصورة في الذاكرة لتحسين الأداء
              errorBuilder: (context, error, stackTrace) {
                return Container(
                  color: Colors.grey[200],
                  child: Center(
                    child: Icon(
                      Icons.broken_image,
                      size: 32,
                      color: Colors.grey[400],
                    ),
                  ),
                );
              },
            ),

            // رقم الصورة في الزاوية
            Positioned(
              top: 4,
              right: 4,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: Colors.black.withOpacity(0.5),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  '${index + 1}',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// فتح عارض الصور بملء الشاشة عند الضغط على صورة
  void _openFullScreenViewer(BuildContext context, int index) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => FullScreenImageViewer(
          images: disease.images,
          initialIndex: index,
        ),
      ),
    );
  }

  /// حالة عدم وجود صور
  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.photo_library_outlined, size: 80, color: Colors.grey[300]),
          const SizedBox(height: 16),
          Text(
            'لا توجد صور لهذا المرض',
            style: TextStyle(fontSize: 16, color: Colors.grey[500]),
          ),
        ],
      ),
    );
  }
}
