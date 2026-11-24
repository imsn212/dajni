import 'package:flutter/material.dart';

import '../models/body_part_model.dart';
import '../anatomy_diseases_page.dart';

class NormalImagesGridWidget extends StatelessWidget {
  final BodyPartModel bodyPart;

  const NormalImagesGridWidget({
    super.key,
    required this.bodyPart,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: GridView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          crossAxisSpacing: 16,
          mainAxisSpacing: 16,
          childAspectRatio: 1,
        ),
        itemCount: bodyPart.normalImages.length,
        itemBuilder: (context, index) {
          final image = bodyPart.normalImages[index];

          return GestureDetector(
            onTap: () {
              // البحث عن الجزء الفرعي المطابق (sub_part) من البيانات القديمة
              final String organId = image.id ?? '';
              BodyPartModel? matchingSubPart;

              if (bodyPart.subParts != null) {
                for (final subPart in bodyPart.subParts!) {
                  if (subPart.id == organId) {
                    matchingSubPart = subPart;
                    break;
                  }
                }
              }

              if (matchingSubPart != null) {
                // فتح صفحة أمراض العضو الجديدة بتصميم carousel
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => AnatomyDiseasesPage(
                      organPart: matchingSubPart!,
                    ),
                  ),
                );
              } else {
                // لو مفيش sub_part مطابق، عرض رسالة
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('لا توجد بيانات أمراض لـ ${image.label ?? organId}'),
                    duration: const Duration(seconds: 2),
                  ),
                );
              }
            },
            child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                    color: Colors.grey.withOpacity(0.3),
                    blurRadius: 5,
                    spreadRadius: 2,
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    // الصورة
                    Image.asset(
                      image.path,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) {
                        return Container(
                          color: Colors.grey[300],
                          child: const Icon(
                            Icons.image_not_supported,
                            size: 50,
                            color: Colors.grey,
                          ),
                        );
                      },
                    ),

                    // التسمية
                    if (image.label != null)
                      Positioned(
                        bottom: 0,
                        left: 0,
                        right: 0,
                        child: Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.bottomCenter,
                              end: Alignment.topCenter,
                              colors: [
                                Colors.black.withOpacity(0.8),
                                Colors.transparent,
                              ],
                            ),
                          ),
                          child: Text(
                            image.label!,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

