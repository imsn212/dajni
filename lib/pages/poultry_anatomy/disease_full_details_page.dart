import 'package:flutter/material.dart';
import 'models/disease_model.dart';
import 'disease_gallery_page.dart';
import 'widgets/full_screen_image_viewer.dart';
import 'widgets/veterinary_disclaimer_box.dart';

/// صفحة تفاصيل المرض الكاملة - تعرض جميع البيانات من ملفات data_diseases
/// تُفتح عند الضغط على "معلومات إضافية" من صفحة العرض السريع
class DiseaseFullDetailsPage extends StatelessWidget {
  /// بيانات المرض الكاملة المحملة من data_diseases
  final DiseaseModel disease;

  const DiseaseFullDetailsPage({
    super.key,
    required this.disease,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F7F7),
      body: CustomScrollView(
        slivers: [
          // الشريط العلوي مع صورة خلفية
          _buildSliverAppBar(context),

          // محتوى الصفحة
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                // 1. الوصف الكامل
                _buildSection(
                  icon: Icons.description_outlined,
                  title: 'الوصف الكامل',
                  color: Colors.blue,
                  child: Text(
                    disease.description,
                    style: const TextStyle(fontSize: 14, height: 1.7, color: Color(0xFF333333)),
                  ),
                ),

                // 2. إحصائيات المرض (الجديد)
                _buildKeyStatsSection(),

                // 3. الوصف التشريحي - إذا كان List of Objects يظهر بتفصيل الأعضاء
                if (disease.anatomicalFindings.isNotEmpty)
                  _buildAnatomicalFindingsSection(),

                // الوصف التشريحي البسيط (String) إذا لم يوجد findings
                if (disease.anatomicalFindings.isEmpty &&
                    disease.anatomicalDescription != null &&
                    disease.anatomicalDescription!.isNotEmpty)
                  _buildAnatomicalSection(),

                // التحذيرات والملاحظات (إن وجد)
                if (disease.warningsAndNotes.isNotEmpty)
                  _buildWarningsSection(),

                // المضاعفات (إن وجد)
                if (disease.complications.isNotEmpty)
                  _buildComplicationsSection(),

                // الأعراض
                if (disease.symptoms.isNotEmpty)
                  _buildSection(
                    icon: Icons.sick_outlined,
                    title: 'الأعراض',
                    color: Colors.orange,
                    child: _buildBulletList(disease.symptoms),
                  ),

                // الأسباب
                if (disease.causes.isNotEmpty)
                  _buildSection(
                    icon: Icons.coronavirus_outlined,
                    title: 'الأسباب',
                    color: Colors.red,
                    child: _buildBulletList(disease.causes),
                  ),

                // الوقاية
                if (disease.prevention.isNotEmpty)
                  _buildSection(
                    icon: Icons.shield_outlined,
                    title: 'الوقاية',
                    color: Colors.green,
                    child: _buildBulletList(disease.prevention),
                  ),

                // خطوات العلاج
                if (disease.treatmentSteps.isNotEmpty)
                  _buildSection(
                    icon: Icons.medical_services_outlined,
                    title: 'خطوات العلاج',
                    color: Colors.teal,
                    child: _buildNumberedList(disease.treatmentSteps),
                  ),

                // الأدوية
                if (disease.medications.isNotEmpty)
                  _buildMedicationsSection(),

                // الصور (أول 6 صور + زر عرض المزيد)
                if (disease.images.isNotEmpty)
                  _buildImagesSection(context),

                // معلومات إضافية (التأثير الاقتصادي، تكلفة العلاج، إلخ)
                _buildEconomicSection(),

                const VeterinaryDisclaimerBox(
                  margin: EdgeInsets.only(top: 4),
                ),

                const SizedBox(height: 32),
              ]),
            ),
          ),
        ],
      ),
    );
  }

  /// الشريط العلوي مع صورة خلفية
  Widget _buildSliverAppBar(BuildContext context) {
    return SliverAppBar(
      expandedHeight: 200,
      pinned: true,
      backgroundColor: Colors.white,
      foregroundColor: Colors.black87,
      surfaceTintColor: Colors.transparent,
      leading: IconButton(
        icon: Container(
          padding: const EdgeInsets.all(6),
          decoration: BoxDecoration(
            color: Colors.black.withOpacity(0.3),
            shape: BoxShape.circle,
          ),
          child: const Icon(Icons.arrow_back_ios_new, size: 18, color: Colors.white),
        ),
        onPressed: () => Navigator.pop(context),
      ),
      flexibleSpace: FlexibleSpaceBar(
        title: Text(
          disease.displayName.isNotEmpty ? disease.displayName : disease.name,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: Colors.white,
            shadows: [Shadow(blurRadius: 8, color: Colors.black54)],
          ),
        ),
        background: disease.images.isNotEmpty
            ? Stack(
                fit: StackFit.expand,
                children: [
                  Image.asset(
                    disease.images.first.path,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stack) => Container(
                      color: Colors.grey[300],
                      child: const Icon(Icons.coronavirus, size: 64, color: Colors.white54),
                    ),
                  ),
                  // تدرج داكن للنص
                  const DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [Colors.transparent, Colors.black54],
                      ),
                    ),
                  ),
                ],
              )
            : Container(
                color: Colors.blueGrey[100],
                child: const Icon(Icons.coronavirus, size: 64, color: Colors.white54),
              ),
      ),
    );
  }

  /// بناء قسم عام مع أيقونة وعنوان
  Widget _buildSection({
    required IconData icon,
    required String title,
    required Color color,
    required Widget child,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // عنوان القسم
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: color.withOpacity(0.08),
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(14),
                topRight: Radius.circular(14),
              ),
            ),
            child: Row(
              children: [
                Icon(icon, size: 20, color: color),
                const SizedBox(width: 8),
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                    color: color.withOpacity(0.9),
                  ),
                ),
              ],
            ),
          ),
          // المحتوى
          Padding(
            padding: const EdgeInsets.all(14),
            child: child,
          ),
        ],
      ),
    );
  }

  /// بناء قائمة نقطية
  Widget _buildBulletList(List<String> items) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: items.map((item) {
        return Padding(
          padding: const EdgeInsets.only(bottom: 6),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                margin: const EdgeInsets.only(top: 7),
                width: 5,
                height: 5,
                decoration: BoxDecoration(
                  color: Colors.grey[600],
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  item,
                  style: const TextStyle(fontSize: 13, height: 1.5, color: Color(0xFF444444)),
                ),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }

  /// بناء قائمة مرقمة (لخطوات العلاج)
  Widget _buildNumberedList(List<String> items) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: items.asMap().entries.map((entry) {
        return Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 24,
                height: 24,
                decoration: BoxDecoration(
                  color: Colors.teal.withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: Center(
                  child: Text(
                    '${entry.key + 1}',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      color: Colors.teal[700],
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(top: 3),
                  child: Text(
                    entry.value,
                    style: const TextStyle(fontSize: 13, height: 1.5, color: Color(0xFF444444)),
                  ),
                ),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }

  /// قسم الوصف التشريحي البسيط (String فقط)
  Widget _buildAnatomicalSection() {
    return _buildSection(
      icon: Icons.biotech_outlined,
      title: 'الوصف التشريحي',
      color: Colors.purple,
      child: Text(
        disease.anatomicalDescription!,
        style: const TextStyle(fontSize: 13, height: 1.6, color: Color(0xFF444444)),
      ),
    );
  }

  /// قسم الوصف التشريحي التفصيلي - `ComplicationModel` بهيكل title + findings
  /// يُستخدم عندما يكون anatomical_description في ملف data_diseases عبارة عن قائمة أعضاء
  Widget _buildAnatomicalFindingsSection() {
    return _buildSection(
      icon: Icons.biotech_outlined,
      title: 'الوصف التشريحي',
      color: Colors.purple,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: disease.anatomicalFindings.map((finding) {
          return Container(
            margin: const EdgeInsets.only(bottom: 10),
            decoration: BoxDecoration(
              color: Colors.purple.withOpacity(0.04),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: Colors.purple.withOpacity(0.12)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // عنوان العضو
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(
                    color: Colors.purple.withOpacity(0.10),
                    borderRadius: const BorderRadius.only(
                      topLeft: Radius.circular(10),
                      topRight: Radius.circular(10),
                    ),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.chevron_left_rounded, size: 16, color: Colors.purple[700]),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          finding.title,
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.bold,
                            color: Colors.purple[800],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                // نتائج الفحص
                Padding(
                  padding: const EdgeInsets.all(10),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: finding.findings.map((f) => Padding(
                      padding: const EdgeInsets.only(bottom: 4),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('• ', style: TextStyle(color: Colors.purple[600], fontWeight: FontWeight.bold)),
                          Expanded(
                            child: Text(f, style: const TextStyle(fontSize: 12, height: 1.4, color: Color(0xFF444444))),
                          ),
                        ],
                      ),
                    )).toList(),
                  ),
                ),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }

  /// قسم المضاعفات - `ComplicationModel` بهيكل title + findings
  /// يُستخدم مع حقل complications في ملفات data_diseases
  Widget _buildComplicationsSection() {
    return _buildSection(
      icon: Icons.warning_amber_outlined,
      title: 'المضاعفات',
      color: Colors.deepOrange,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: disease.complications.map((comp) {
          return Container(
            margin: const EdgeInsets.only(bottom: 10),
            decoration: BoxDecoration(
              color: Colors.orange.withOpacity(0.04),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: Colors.orange.withOpacity(0.15)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // عنوان المضاعفة
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(
                    color: Colors.deepOrange.withOpacity(0.08),
                    borderRadius: const BorderRadius.only(
                      topLeft: Radius.circular(10),
                      topRight: Radius.circular(10),
                    ),
                  ),
                  child: Text(
                    comp.title,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                      color: Colors.deepOrange[800],
                    ),
                  ),
                ),
                // نتائج المضاعفة
                Padding(
                  padding: const EdgeInsets.all(10),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: comp.findings.map((f) => Padding(
                      padding: const EdgeInsets.only(bottom: 4),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('• ', style: TextStyle(color: Colors.deepOrange[600], fontWeight: FontWeight.bold)),
                          Expanded(
                            child: Text(f, style: const TextStyle(fontSize: 12, height: 1.4, color: Color(0xFF555555))),
                          ),
                        ],
                      ),
                    )).toList(),
                  ),
                ),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }

  /// قسم التحذيرات والملاحظات - يستخدم warningsAndNotes من DiseaseModel
  Widget _buildWarningsSection() {
    return _buildSection(
      icon: Icons.warning_amber_outlined,
      title: 'تحذيرات وملاحظات',
      color: Colors.deepOrange,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: disease.warningsAndNotes.map((note) {
          return Container(
            margin: const EdgeInsets.only(bottom: 6),
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            decoration: BoxDecoration(
              color: Colors.orange.withOpacity(0.05),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: Colors.orange.withOpacity(0.15)),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.info_outline, size: 14, color: Colors.deepOrange[400]),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    note,
                    style: const TextStyle(fontSize: 12, height: 1.4, color: Color(0xFF555555)),
                  ),
                ),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }

  /// قسم الأدوية
  Widget _buildMedicationsSection() {
    return _buildSection(
      icon: Icons.medication_outlined,
      title: 'الأدوية',
      color: Colors.indigo,
      child: Column(
        children: disease.medications.map((med) {
          return Container(
            margin: const EdgeInsets.only(bottom: 8),
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: Colors.indigo.withOpacity(0.04),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: Colors.indigo.withOpacity(0.1)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // اسم الدواء
                Text(
                  med.name,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: Colors.indigo[700],
                  ),
                ),
                if (med.activeIngredient.isNotEmpty) ...[
                  const SizedBox(height: 2),
                  Text(
                    med.activeIngredient,
                    style: TextStyle(fontSize: 11, color: Colors.grey[600], fontStyle: FontStyle.italic),
                  ),
                ],
                const SizedBox(height: 6),
                // تفاصيل الجرعة
                if (med.route.isNotEmpty)
                  _buildMedDetail('الطريقة', med.route),
                if (med.dosage.isNotEmpty)
                  _buildMedDetail('الجرعة', med.dosage),
                if (med.duration.isNotEmpty)
                  _buildMedDetail('المدة', med.duration),
                if (med.notes.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text(
                    med.notes,
                    style: TextStyle(fontSize: 11, color: Colors.grey[600], height: 1.4),
                  ),
                ],
              ],
            ),
          );
        }).toList(),
      ),
    );
  }

  /// سطر تفصيلي للدواء
  Widget _buildMedDetail(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 2),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 55,
            child: Text(
              '$label:',
              style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: Colors.grey[700]),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(fontSize: 11, height: 1.3, color: Color(0xFF555555)),
            ),
          ),
        ],
      ),
    );
  }

  /// قسم الصور - أول 4 صور + زر "عرض الكل"
  Widget _buildImagesSection(BuildContext context) {
    // عدد الصور المعروضة في الملخص
    final previewCount = disease.images.length > 4 ? 4 : disease.images.length;
    final hasMore = disease.images.length > 4;

    return _buildSection(
      icon: Icons.photo_library_outlined,
      title: 'الصور (${disease.images.length})',
      color: Colors.brown,
      child: Column(
        children: [
          // شبكة الصور المصغرة
          SizedBox(
            height: 200,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: previewCount + (hasMore ? 1 : 0),
              itemBuilder: (context, index) {
                // زر "عرض الكل" في النهاية
                if (hasMore && index == previewCount) {
                  return _buildViewAllButton(context);
                }
                return _buildImagePreview(context, index);
              },
            ),
          ),

          // زر عرض معرض الصور الكامل
          if (hasMore)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: TextButton.icon(
                onPressed: () => _openGallery(context),
                icon: const Icon(Icons.grid_view, size: 18),
                label: Text('عرض كل الصور (${disease.images.length})'),
                style: TextButton.styleFrom(
                  foregroundColor: Colors.brown[700],
                ),
              ),
            ),
        ],
      ),
    );
  }

  /// بناء صورة مصغرة واحدة
  Widget _buildImagePreview(BuildContext context, int index) {
    final image = disease.images[index];
    return GestureDetector(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => FullScreenImageViewer(
            images: disease.images,
            initialIndex: index,
          ),
        ),
      ),
      child: Container(
        width: 160,
        margin: const EdgeInsets.only(left: 8),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(10),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.08),
              blurRadius: 4,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        clipBehavior: Clip.antiAlias,
        child: Stack(
          fit: StackFit.expand,
          children: [
            Image.asset(
              image.path,
              fit: BoxFit.cover,
              cacheWidth: 300,
              errorBuilder: (context, error, stack) => Container(
                color: Colors.grey[200],
                child: Icon(Icons.broken_image, color: Colors.grey[400]),
              ),
            ),
            // وصف الصورة
            if (image.label != null)
              Positioned(
                bottom: 0,
                left: 0,
                right: 0,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
                  color: Colors.black.withOpacity(0.5),
                  child: Text(
                    image.label!,
                    style: const TextStyle(color: Colors.white, fontSize: 10),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  /// زر "عرض الكل" في نهاية قائمة الصور
  Widget _buildViewAllButton(BuildContext context) {
    return GestureDetector(
      onTap: () => _openGallery(context),
      child: Container(
        width: 120,
        margin: const EdgeInsets.only(left: 8),
        decoration: BoxDecoration(
          color: Colors.brown.withOpacity(0.1),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: Colors.brown.withOpacity(0.3)),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.grid_view, size: 32, color: Colors.brown[600]),
            const SizedBox(height: 8),
            Text(
              'عرض الكل',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: Colors.brown[700],
              ),
            ),
            Text(
              '${disease.images.length} صورة',
              style: TextStyle(fontSize: 11, color: Colors.brown[400]),
            ),
          ],
        ),
      ),
    );
  }

  /// فتح صفحة معرض الصور
  void _openGallery(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => DiseaseGalleryPage(disease: disease),
      ),
    );
  }

  /// قسم إحصائيات المرض الرئيسية
  Widget _buildKeyStatsSection() {
    return _buildSection(
      icon: Icons.analytics_outlined,
      title: 'إحصائيات المرض',
      color: Colors.indigo,
      child: Column(
        children: [
          Row(
            children: [
              _buildStatCard('عمر الإصابة', disease.infectionAge ?? '', Icons.child_care, Colors.blue),
              const SizedBox(width: 10),
              _buildStatCard('نسبة النافق', disease.mortalityRate ?? '', Icons.trending_up, Colors.red),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              _buildStatCard('فترة الحضانة', disease.incubationPeriod ?? 'غير محدد', Icons.timer_outlined, Colors.orange),
              const SizedBox(width: 10),
              _buildStatCard('القابلية للعدوى', disease.contagious == true ? 'عالية' : 'منخفضة', Icons.group_add_outlined, Colors.purple),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatCard(String label, String value, IconData icon, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: color.withOpacity(0.05),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color.withOpacity(0.1)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, size: 14, color: color),
                const SizedBox(width: 6),
                Text(label, style: TextStyle(fontSize: 11, color: color.withOpacity(0.8), fontWeight: FontWeight.bold)),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              value.isEmpty ? 'غير محدد' : value,
              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: Color(0xFF2D3436)),
            ),
          ],
        ),
      ),
    );
  }

  /// قسم البيانات الاقتصادية والتعافي
  Widget _buildEconomicSection() {
    final hasData = disease.economicImpact.isNotEmpty || disease.treatmentCost.isNotEmpty || disease.recoveryTime.isNotEmpty;
    if (!hasData) return const SizedBox.shrink();

    return _buildSection(
      icon: Icons.attach_money_outlined,
      title: 'المعلومات الاقتصادية والتعافي',
      color: Colors.green,
      child: Column(
        children: [
          if (disease.economicImpact.isNotEmpty)
            _buildEconomicItem('التأثير الاقتصادي', disease.economicImpact, Icons.trending_down, Colors.redAccent),
          if (disease.treatmentCost.isNotEmpty)
            _buildEconomicItem('تكلفة العلاج المتوقعة', disease.treatmentCost, Icons.payments_outlined, Colors.green),
          if (disease.recoveryTime.isNotEmpty)
            _buildEconomicItem('وقت التعافي المتوقع', disease.recoveryTime, Icons.health_and_safety_outlined, Colors.blue),
        ],
      ),
    );
  }

  Widget _buildEconomicItem(String label, String value, IconData icon, Color color) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 4, offset: const Offset(0, 2))],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(color: color.withOpacity(0.1), shape: BoxShape.circle),
            child: Icon(icon, size: 18, color: color),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: TextStyle(fontSize: 11, color: Colors.grey[600])),
                const SizedBox(height: 2),
                Text(value, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: Color(0xFF2D3436))),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
