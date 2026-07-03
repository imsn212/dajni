// ═══════════════════════════════════════════════════════════════
// DiseaseCasesPage - صفحة حالات المرض لجزء تشريحي محدد
// ═══════════════════════════════════════════════════════════════
// تعرض قائمة SymptomEntryModel المرتبطة بصورة طبيعية معينة
// البيانات خفيفة من data_symptoms - لا تحتوي على DiseaseModel كامل
// ═══════════════════════════════════════════════════════════════

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'models/body_part_model.dart';
// نستخدم SymptomEntryModel بدلاً من DiseaseModel هنا
import 'models/symptom_entry_model.dart';
import 'controllers/disease_controller.dart';
import 'disease_quick_view_page.dart';

class DiseaseCasesPage extends StatefulWidget {
  final BodyPartModel bodyPart;
  final String normalImageId;

  const DiseaseCasesPage({
    super.key,
    required this.bodyPart,
    required this.normalImageId,
  });

  @override
  State<DiseaseCasesPage> createState() => _DiseaseCasesPageState();
}

class _DiseaseCasesPageState extends State<DiseaseCasesPage> {
  // قائمة الأعراض المفلترة - SymptomEntryModel وليس DiseaseModel
  late List<SymptomEntryModel> diseases;

  @override
  void initState() {
    super.initState();
    // فلترة الأعراض حسب الجزء التشريحي المحدد
    // النتيجة SymptomEntryModel من data_symptoms فقط
    final controller = context.read<DiseaseController>();
    diseases = controller.getDiseasesForPartIdAndNormalImage(
      widget.bodyPart,
      widget.normalImageId,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('أمراض ${widget.bodyPart.label}'),
        centerTitle: true,
        automaticallyImplyLeading: false,
        leading: IconButton(
          icon: const Icon(Icons.close),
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
                    size: 100,
                    color: Colors.grey[400],
                  ),
                  const SizedBox(height: 20),
                  Text(
                    'لا توجد أمراض مسجلة لهذا الجزء',
                    style: TextStyle(fontSize: 18, color: Colors.grey[600]),
                  ),
                ],
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.symmetric(vertical: 16),
              itemCount: diseases.length,
              itemBuilder: (context, index) {
                // تمرير SymptomEntryModel مباشرة لصفحة العرض السريع
                final symptom = diseases[index];
                return ListTile(
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => DiseaseQuickViewPage(symptom: symptom),
                    ),
                  ),
                  leading: const Icon(Icons.coronavirus_outlined, color: Color(0xFF006948)),
                  title: Text(
                    symptom.displayName,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  subtitle: symptom.quickView?.shortDescription.isNotEmpty == true
                      ? Text(
                          symptom.quickView!.shortDescription,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(color: Colors.grey[600], fontSize: 12),
                        )
                      : null,
                  trailing: const Icon(Icons.arrow_forward_ios, size: 14, color: Color(0xFF006948)),
                );
              },
            ),
    );
  }
}
