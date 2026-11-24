import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

/// صفحة مراحل تصنيع العلف
/// تعرض المراحل بالترتيب من الاستقبال حتى التعبئة مع ضوابط الجودة
class FeedManufacturingPage extends StatefulWidget {
  const FeedManufacturingPage({super.key});

  @override
  State<FeedManufacturingPage> createState() => _FeedManufacturingPageState();
}

class _FeedManufacturingPageState extends State<FeedManufacturingPage> {
  // مراحل التصنيع وأشكال العلف وضوابط الجودة
  List<dynamic> _stages = [];
  Map<String, dynamic> _feedForms = {};
  Map<String, dynamic> _qualityControl = {};
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  /// تحميل بيانات التصنيع من JSON
  Future<void> _loadData() async {
    try {
      final jsonString = await rootBundle.loadString(
        'assets/feed_data/feed_manufacturing.json',
      );
      final data = json.decode(jsonString);
      setState(() {
        _stages = data['manufacturing_process']?['stages'] ?? [];
        _feedForms = data['feed_forms'] ?? {};
        _qualityControl = data['quality_control'] ?? {};
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        title: const Text(
          'مراحل تصنيع العلف',
          style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        backgroundColor: Colors.white,
        elevation: 0,
        leading: const BackButton(color: Colors.black),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // قسم مراحل التصنيع
                  _buildSectionTitle('مراحل التصنيع', LucideIcons.factory),
                  const SizedBox(height: 12),
                  ..._stages.asMap().entries.map(
                    (entry) => _buildStageCard(entry.key, entry.value),
                  ),
                  const SizedBox(height: 24),
                  // قسم أشكال العلف
                  _buildSectionTitle('أشكال العلف', LucideIcons.shapes),
                  const SizedBox(height: 12),
                  ..._feedForms.entries.map(
                    (entry) => _buildFeedFormCard(entry.value),
                  ),
                  const SizedBox(height: 24),
                  // قسم ضوابط الجودة
                  _buildSectionTitle('ضوابط الجودة', LucideIcons.shieldCheck),
                  const SizedBox(height: 12),
                  _buildQualitySection(),
                  const SizedBox(height: 30),
                ],
              ),
            ),
    );
  }

  /// عنوان القسم
  Widget _buildSectionTitle(String title, IconData icon) {
    return Row(
      children: [
        Icon(icon, color: const Color(0xFFE67E22), size: 22),
        const SizedBox(width: 8),
        Text(
          title,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Color(0xFF2C3E50),
          ),
        ),
      ],
    );
  }

  /// بطاقة مرحلة تصنيع
  Widget _buildStageCard(int index, Map<String, dynamic> stage) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE67E22).withOpacity(0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // رقم المرحلة واسمها
          Row(
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: const Color(0xFFE67E22),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Center(
                  child: Text(
                    '${stage['stage'] ?? index + 1}',
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      stage['name'] ?? '',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF2C3E50),
                      ),
                    ),
                    Text(
                      stage['english'] ?? '',
                      style: const TextStyle(
                        fontSize: 11,
                        color: Color(0xFF95A5A6),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          // الوصف
          Text(
            stage['description'] ?? '',
            style: const TextStyle(fontSize: 13, color: Color(0xFF7F8C8D)),
          ),
          // عرض القوائم الفرعية
          ..._buildStageDetails(stage),
        ],
      ),
    );
  }

  /// عناصر تفصيلية للمرحلة
  List<Widget> _buildStageDetails(Map<String, dynamic> stage) {
    final widgets = <Widget>[];

    // فحوصات الجودة
    if (stage['quality_checks'] != null) {
      widgets.add(const SizedBox(height: 8));
      for (final check in stage['quality_checks']) {
        widgets.add(_bulletItem(check.toString()));
      }
    }
    // المتطلبات
    if (stage['requirements'] != null) {
      widgets.add(const SizedBox(height: 8));
      for (final req in stage['requirements']) {
        widgets.add(_bulletItem(req.toString()));
      }
    }
    // المميزات
    if (stage['advantages'] != null) {
      widgets.add(const SizedBox(height: 8));
      for (final adv in stage['advantages']) {
        widgets.add(_bulletItem(adv.toString()));
      }
    }
    // الفوائد
    if (stage['benefits'] != null) {
      widgets.add(const SizedBox(height: 8));
      for (final benefit in stage['benefits']) {
        widgets.add(_bulletItem(benefit.toString()));
      }
    }
    // التسلسل
    if (stage['sequence'] != null) {
      widgets.add(const SizedBox(height: 8));
      for (int i = 0; i < stage['sequence'].length; i++) {
        widgets.add(_bulletItem('${i + 1}. ${stage['sequence'][i]}'));
      }
    }

    return widgets;
  }

  /// بطاقة شكل العلف
  Widget _buildFeedFormCard(Map<String, dynamic> form) {
    final advantages = form['advantages'] as List<dynamic>? ?? [];
    final disadvantages = form['disadvantages'] as List<dynamic>? ?? [];

    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '${form['name'] ?? ''} (${form['english'] ?? ''})',
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.bold,
              color: Color(0xFF2C3E50),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            form['description'] ?? '',
            style: const TextStyle(fontSize: 13, color: Color(0xFF7F8C8D)),
          ),
          const SizedBox(height: 6),
          Text(
            'مناسب لـ: ${form['suitable_for'] ?? ''}',
            style: const TextStyle(
              fontSize: 12,
              color: Color(0xFF2ECC71),
              fontWeight: FontWeight.w600,
            ),
          ),
          if (advantages.isNotEmpty) ...[
            const SizedBox(height: 6),
            Wrap(
              spacing: 6,
              runSpacing: 4,
              children: advantages
                  .map(
                    (a) => Chip(
                      label: Text('✅ $a', style: const TextStyle(fontSize: 11)),
                      backgroundColor: const Color(
                        0xFF2ECC71,
                      ).withOpacity(0.08),
                      padding: EdgeInsets.zero,
                      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                  )
                  .toList(),
            ),
          ],
          if (disadvantages.isNotEmpty) ...[
            const SizedBox(height: 6),
            Wrap(
              spacing: 6,
              runSpacing: 4,
              children: disadvantages
                  .map(
                    (d) => Chip(
                      label: Text(
                        '⚠️ $d',
                        style: const TextStyle(fontSize: 11),
                      ),
                      backgroundColor: const Color(
                        0xFFE74C3C,
                      ).withOpacity(0.08),
                      padding: EdgeInsets.zero,
                      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                  )
                  .toList(),
            ),
          ],
        ],
      ),
    );
  }

  /// قسم ضوابط الجودة
  Widget _buildQualitySection() {
    final rawMaterials = _qualityControl['raw_materials'];
    final finishedFeed = _qualityControl['finished_feed'];
    final storage = _qualityControl['storage_conditions'];

    return Column(
      children: [
        if (rawMaterials != null)
          _buildQualityCard('فحص المواد الخام', rawMaterials),
        if (finishedFeed != null)
          _buildQualityCard('فحص العلف الجاهز', finishedFeed),
        if (storage != null) _buildStorageCard(storage),
      ],
    );
  }

  /// بطاقة فحوصات الجودة
  Widget _buildQualityCard(String title, Map<String, dynamic> data) {
    final tests = data['tests'] as List<dynamic>? ?? [];
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.bold,
              color: Color(0xFF2C3E50),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'التكرار: ${data['frequency'] ?? ''}',
            style: const TextStyle(
              fontSize: 12,
              color: Color(0xFF3498DB),
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 8),
          ...tests.map((t) => _bulletItem(t.toString())),
        ],
      ),
    );
  }

  /// بطاقة ظروف التخزين
  Widget _buildStorageCard(Map<String, dynamic> data) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'ظروف التخزين',
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.bold,
              color: Color(0xFF2C3E50),
            ),
          ),
          const SizedBox(height: 8),
          _bulletItem('درجة الحرارة: ${data['temperature'] ?? ''}'),
          _bulletItem('الرطوبة: ${data['humidity'] ?? ''}'),
          _bulletItem('مدة الصلاحية: ${data['shelf_life'] ?? ''}'),
          _bulletItem('التدوير: ${data['rotation'] ?? ''}'),
        ],
      ),
    );
  }

  /// عنصر نقطي
  Widget _bulletItem(String text) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('• ', style: TextStyle(color: Color(0xFFE67E22))),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(fontSize: 13, color: Color(0xFF7F8C8D)),
            ),
          ),
        ],
      ),
    );
  }
}
