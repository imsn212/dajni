import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

/// صفحة تفاصيل العشبة
/// تعرض كل المعلومات المتاحة عن عشبة معينة بشكل مفصل
class HerbDetailsPage extends StatelessWidget {
  // بيانات العشبة المحددة
  final Map<String, dynamic> herb;
  // لون الفئة
  final Color categoryColor;

  const HerbDetailsPage({
    super.key,
    required this.herb,
    required this.categoryColor,
  });

  @override
  Widget build(BuildContext context) {
    final benefits = herb['benefits'] as List<dynamic>? ?? [];
    final dosage = herb['dosage'] as Map<String, dynamic>? ?? {};

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      body: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          // شريط التطبيق المتحرك مع معلومات العشبة
          SliverAppBar(
            expandedHeight: 200,
            pinned: true,
            backgroundColor: categoryColor,
            leading: const BackButton(color: Colors.white),
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [categoryColor, categoryColor.withOpacity(0.7)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
                child: SafeArea(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const SizedBox(height: 30),
                      // إيموجي العشبة
                      Text(
                        herb['image_emoji'] ?? '🌿',
                        style: const TextStyle(fontSize: 50),
                      ),
                      const SizedBox(height: 8),
                      // اسم العشبة
                      Text(
                        herb['name'] ?? '',
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                      // الاسم العلمي
                      Text(
                        herb['scientific_name'] ?? '',
                        style: TextStyle(
                          fontSize: 13,
                          color: Colors.white.withOpacity(0.8),
                          fontStyle: FontStyle.italic,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),

          // محتوى الصفحة
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // الوصف العام
                  _buildSection(
                    title: 'الوصف',
                    icon: LucideIcons.bookOpen,
                    child: Text(
                      herb['description'] ?? '',
                      style: const TextStyle(
                        fontSize: 14,
                        color: Color(0xFF7F8C8D),
                        height: 1.6,
                      ),
                    ),
                  ),

                  const SizedBox(height: 16),

                  // المعلومات الأساسية
                  Row(
                    children: [
                      Expanded(
                        child: _buildInfoChip(
                          label: 'التصنيف',
                          value: herb['category'] ?? '',
                          color: categoryColor,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _buildInfoChip(
                          label: 'العمر المناسب',
                          value: herb['best_age'] ?? '',
                          color: const Color(0xFF3498DB),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 16),

                  // الفوائد
                  _buildSection(
                    title: 'الفوائد',
                    icon: LucideIcons.checkCircle,
                    child: Column(
                      children: benefits
                          .map(
                            (benefit) => _buildBenefitItem(benefit.toString()),
                          )
                          .toList(),
                    ),
                  ),

                  const SizedBox(height: 16),

                  // الجرعات
                  _buildSection(
                    title: 'الجرعات الموصى بها',
                    icon: LucideIcons.beaker,
                    child: Column(
                      children: dosage.entries.map((entry) {
                        return _buildDosageItem(
                          _getDosageLabel(entry.key),
                          entry.value.toString(),
                        );
                      }).toList(),
                    ),
                  ),

                  const SizedBox(height: 16),

                  // طريقة الاستخدام
                  _buildSection(
                    title: 'طريقة الاستخدام',
                    icon: LucideIcons.listChecks,
                    child: Text(
                      herb['usage_instructions'] ?? '',
                      style: const TextStyle(
                        fontSize: 14,
                        color: Color(0xFF7F8C8D),
                        height: 1.6,
                      ),
                    ),
                  ),

                  const SizedBox(height: 16),

                  // التحذيرات والاحتياطات
                  _buildSection(
                    title: 'تحذيرات واحتياطات',
                    icon: LucideIcons.alertTriangle,
                    titleColor: const Color(0xFFE74C3C),
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: const Color(0xFFE74C3C).withOpacity(0.05),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: const Color(0xFFE74C3C).withOpacity(0.15),
                        ),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Icon(
                            LucideIcons.alertCircle,
                            size: 16,
                            color: Color(0xFFE74C3C),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              herb['precautions'] ?? '',
                              style: const TextStyle(
                                fontSize: 13,
                                color: Color(0xFFE74C3C),
                                height: 1.5,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 40),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// بناء قسم
  Widget _buildSection({
    required String title,
    required IconData icon,
    required Widget child,
    Color? titleColor,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.06),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // عنوان القسم
          Row(
            children: [
              Icon(icon, color: titleColor ?? categoryColor, size: 20),
              const SizedBox(width: 8),
              Text(
                title,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: titleColor ?? const Color(0xFF2C3E50),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          child,
        ],
      ),
    );
  }

  /// شريحة معلومات صغيرة
  Widget _buildInfoChip({
    required String label,
    required String value,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withOpacity(0.08),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(fontSize: 11, color: Color(0xFF95A5A6)),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  /// عنصر فائدة
  Widget _buildBenefitItem(String benefit) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(LucideIcons.check, size: 16, color: categoryColor),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              benefit,
              style: const TextStyle(
                fontSize: 13,
                color: Color(0xFF7F8C8D),
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// عنصر جرعة
  Widget _buildDosageItem(String label, String value) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 4),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: categoryColor.withOpacity(0.05),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          Icon(LucideIcons.pipette, size: 14, color: categoryColor),
          const SizedBox(width: 8),
          Text(
            '$label: ',
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: categoryColor,
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(fontSize: 13, color: Color(0xFF2C3E50)),
            ),
          ),
        ],
      ),
    );
  }

  /// تحويل مفتاح الجرعة لنص عربي واضح
  String _getDosageLabel(String key) {
    final labels = {
      'powder': 'مسحوق',
      'oil': 'زيت',
      'water': 'ماء',
      'fresh': 'طازج',
      'tea': 'شاي/منقوع',
      'extract': 'مستخلص',
      'seeds': 'بذور',
      'inhalation': 'استنشاق',
      'spray': 'رش',
      'gel': 'هلام (جل)',
      'juice': 'عصير',
      'slices': 'شرائح',
      'citric_acid': 'حمض الستريك',
      'soaked': 'منقوع',
      'supplement': 'كمكمل',
      'percentage': 'نسبة من العلف',
      'mixed': 'مخلوط',
      'prevention': 'وقائي',
      'treatment': 'علاجي',
      'cleaning': 'تنظيف',
    };
    return labels[key] ?? key;
  }
}
