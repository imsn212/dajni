import 'package:flutter/material.dart';
import 'models/body_part_model.dart';
// نستخدم SymptomEntryModel لأن الأمراض هنا مصدرها data_symptoms فقط
import 'models/symptom_entry_model.dart';
import 'disease_quick_view_page.dart';

/// صفحة عرض الأمراض المرتبطة بعضو معين من قسم التشريح
/// تعرض قائمة الأمراض بتصميم carousel بسيط: صورة كبيرة فوق + اسم المرض تحت
class AnatomyDiseasesPage extends StatelessWidget {
  final BodyPartModel organPart;

  const AnatomyDiseasesPage({
    super.key,
    required this.organPart,
  });

  @override
  Widget build(BuildContext context) {
    final diseases = organPart.diseases;

    return Scaffold(
      backgroundColor: const Color(0xFFF7F7F7),
      appBar: AppBar(
        title: Text('أمراض ${organPart.label}'),
        centerTitle: true,
        backgroundColor: Colors.white,
        foregroundColor: Colors.black87,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: diseases.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.medical_information_outlined,
                    size: 80,
                    color: Colors.grey[300],
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'لا توجد أمراض مسجلة لهذا العضو',
                    style: TextStyle(
                      fontSize: 16,
                      color: Colors.grey[500],
                    ),
                  ),
                ],
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
              itemCount: diseases.length,
              itemBuilder: (context, index) {
                // تمرير SymptomEntryModel من قائمة organPart.diseases
                return _DiseaseCarouselCard(symptom: diseases[index]);
              },
            ),
    );
  }
}

/// بطاقة مرض واحد: صورة كبيرة carousel + اسم المرض تحت
/// تعتمد على SymptomEntryModel (بيانات خفيفة من data_symptoms)
class _DiseaseCarouselCard extends StatefulWidget {
  // بيانات خفيفة من data_symptoms - وليس DiseaseModel الكامل
  final SymptomEntryModel symptom;

  const _DiseaseCarouselCard({required this.symptom});

  @override
  State<_DiseaseCarouselCard> createState() => _DiseaseCarouselCardState();
}

class _DiseaseCarouselCardState extends State<_DiseaseCarouselCard> {
  int _currentImageIndex = 0;
  late final PageController _pageController;

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // استخدام SymptomEntryModel مباشرة - لا يوجد تحويل لـ DiseaseModel هنا
    final symptom = widget.symptom;
    final hasImages = symptom.images.isNotEmpty;

    return GestureDetector(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(
          // تمرير SymptomEntryModel للصفحة التي تقبل هذا النوع حصراً
          builder: (_) => DiseaseQuickViewPage(symptom: symptom),
        ),
      ),
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.06),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // الصور (carousel)
            if (hasImages)
              SizedBox(
                height: 220,
                child: Stack(
                  children: [
                    // PageView للصور
                    PageView.builder(
                      controller: _pageController,
                      // استخدام symptom.images من SymptomEntryModel
                      itemCount: symptom.images.length,
                      onPageChanged: (index) {
                        setState(() => _currentImageIndex = index);
                      },
                      itemBuilder: (context, index) {
                        return Image.asset(
                          // الصور مصدرها data_symptoms مباشرة
                          symptom.images[index].path,
                          fit: BoxFit.cover,
                          width: double.infinity,
                          errorBuilder: (context, error, stackTrace) {
                            return Container(
                              color: Colors.grey[200],
                              child: Center(
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(Icons.image_not_supported,
                                        size: 40, color: Colors.grey[400]),
                                    const SizedBox(height: 8),
                                    Text(
                                      symptom.images[index].label ?? '',
                                      style: TextStyle(
                                          color: Colors.grey[500],
                                          fontSize: 12),
                                      textAlign: TextAlign.center,
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        );
                      },
                    ),

                    // وصف الصورة الحالية
                    if (symptom.images[_currentImageIndex].label != null)
                      Positioned(
                        bottom: 0,
                        left: 0,
                        right: 0,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 8),
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.bottomCenter,
                              end: Alignment.topCenter,
                              colors: [
                                Colors.black.withOpacity(0.6),
                                Colors.transparent,
                              ],
                            ),
                          ),
                          child: Text(
                            symptom.images[_currentImageIndex].label!,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ),

                    // Dots indicator (لو أكثر من صورة)
                    if (symptom.images.length > 1)
                      Positioned(
                        top: 10,
                        left: 0,
                        right: 0,
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: List.generate(
                            symptom.images.length,
                            (index) => Container(
                              width: _currentImageIndex == index ? 20 : 7,
                              height: 7,
                              margin: const EdgeInsets.symmetric(horizontal: 2),
                              decoration: BoxDecoration(
                                color: _currentImageIndex == index
                                    ? Colors.white
                                    : Colors.white.withOpacity(0.5),
                                borderRadius: BorderRadius.circular(4),
                              ),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              )
            else
              // لو مفيش صور
              Container(
                height: 120,
                color: Colors.grey[100],
                child: Center(
                  child: Icon(Icons.coronavirus,
                      size: 48, color: Colors.grey[300]),
                ),
              ),

            // اسم المرض + وصف مختصر
            Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // اسم المرض من SymptomEntryModel - displayName أو name
                  Text(
                    symptom.displayName,
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF1A1A1A),
                    ),
                  ),
                  const SizedBox(height: 6),
                  // الوصف المختصر من data_symptoms
                  Text(
                    symptom.description,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 13,
                      color: Colors.grey[600],
                      height: 1.4,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Text(
                        'اضغط لعرض التفاصيل',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.blue.shade400,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(width: 4),
                      Icon(Icons.arrow_forward_ios,
                          size: 12, color: Colors.blue.shade400),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
