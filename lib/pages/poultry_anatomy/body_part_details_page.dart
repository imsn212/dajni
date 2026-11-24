import 'package:flutter/material.dart';
import 'models/body_part_model.dart';
import 'widgets/normal_images_grid_widget.dart';
import 'widgets/sub_parts_grid_widget.dart';

class BodyPartDetailsPage extends StatelessWidget {
  final BodyPartModel bodyPart;
  const BodyPartDetailsPage({super.key, required this.bodyPart});

  @override
  Widget build(BuildContext context) {
    final imageIds = bodyPart.normalImages
        .map((image) => image.id)
        .whereType<String>()
        .toSet();

    // الأجزاء الفرعية التي لا تظهر لها صورة طبيعية في الشبكة العلوية
    final subPartsWithoutImage = (bodyPart.subParts ?? [])
        .where((subPart) => !imageIds.contains(subPart.id))
        .toList();

    return Scaffold(
      appBar: AppBar(
        title: Text(bodyPart.label),
        automaticallyImplyLeading: false,
        leading: IconButton(
          icon: const Icon(Icons.close),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.only(bottom: 24),
        children: [
          if (bodyPart.description != null)
            Padding(
              padding: const EdgeInsets.all(16),
              child: Text(
                bodyPart.description!,
                style: const TextStyle(fontSize: 14),
                textAlign: TextAlign.center,
              ),
            ),

          // عرض الصور الطبيعية
          if (bodyPart.normalImages.isNotEmpty)
            NormalImagesGridWidget(
              bodyPart: bodyPart,
            ),

          // عرض الأجزاء الفرعية التي لا تملك صورة
          if (subPartsWithoutImage.isNotEmpty) ...[
            const Padding(
              padding: EdgeInsets.fromLTRB(20, 12, 20, 4),
              child: Row(
                children: [
                  Icon(
                    Icons.grid_view_rounded,
                    size: 20,
                    color: Color(0xFF3B82F6),
                  ),
                  SizedBox(width: 8),
                  Text(
                    'الأعضاء والأجزاء',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF1E293B),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
              child: Text(
                'اختر عضوًا لعرض الأمراض المرتبطة به',
                style: TextStyle(
                  fontSize: 12.5,
                  color: Colors.grey.shade600,
                ),
              ),
            ),
            SubPartsGridWidget(subParts: subPartsWithoutImage),
          ],
        ],
      ),
    );
  }
}
