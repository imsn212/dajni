import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'models/day_care.dart';
import 'controllers/poultry_section_controller.dart';
import '../../poultry_anatomy/models/disease_model.dart';
import '../../poultry_anatomy/widgets/disease_card_widget.dart';
import '../../poultry_anatomy/pharmaceuticals/models/pharmaceutical_model.dart';

/// صفحة تعرض تفاصيل الرعاية ليوم محدد
class DayCareDetailsPage extends StatefulWidget {
  final DayCare dayData; // بيانات اليوم
  final int birdsCount; // عدد الطيور بالمزرعة
  final String breedName; // اسم السلالة

  const DayCareDetailsPage({
    super.key,
    required this.dayData,
    required this.birdsCount,
    required this.breedName,
  });

  @override
  State<DayCareDetailsPage> createState() => _DayCareDetailsPageState();
}

class _DayCareDetailsPageState extends State<DayCareDetailsPage> {
  final _controller = PoultrySectionController();

  // حقول الإدخال
  final _mortalityController = TextEditingController();
  final _feedController = TextEditingController();
  final _weightController = TextEditingController();

  // الحقول الجديدة (حرارة ورطوبة)
  final _tempController = TextEditingController();
  final _humidityController = TextEditingController();

  // قائمة الأدوية
  List<Map<String, String>> _medications = [];

  bool _isExpanded = false; // للتحكم في ظهور نموذج الإدخال
  bool _isLoading = false;

  // الأمراض المتوقعة حسب العمر
  List<DiseaseModel> _expectedDiseases = [];
  bool _isLoadingDiseases = false;

  @override
  void initState() {
    super.initState();
    _loadSavedData();
    _loadExpectedDiseases();
  }

  /// تحميل الأمراض المتوقعة حسب عمر اليوم
  Future<void> _loadExpectedDiseases() async {
    setState(() => _isLoadingDiseases = true);
    try {
      final diseaseMaps = await _controller.getDiseasesForAge(
        widget.dayData.day,
      );
      final diseases = diseaseMaps.map((d) {
        return DiseaseModel.fromJson(d);
      }).toList();
      if (mounted) {
        setState(() {
          _expectedDiseases = diseases;
          _isLoadingDiseases = false;
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() => _isLoadingDiseases = false);
      }
    }
  }

  /// تحميل البيانات المحفوظة إن وجدت
  Future<void> _loadSavedData() async {
    final logs = await _controller.getCycleLogs();
    final dayKey = widget.dayData.day.toString();

    if (logs.containsKey(dayKey)) {
      final data = logs[dayKey];
      _mortalityController.text = data['mortality']?.toString() ?? '';
      _feedController.text = data['feed']?.toString() ?? '';
      _weightController.text = data['weight']?.toString() ?? '';
      _tempController.text = data['temp']?.toString() ?? '';
      _humidityController.text = data['humidity']?.toString() ?? '';

      // تحميل الأدوية
      if (data['meds'] != null) {
        if (data['meds'] is List) {
          _medications = List<Map<String, String>>.from(
            (data['meds'] as List).map((e) => Map<String, String>.from(e)),
          );
        } else if (data['meds'] is String &&
            data['meds'].toString().isNotEmpty) {
          // التعامل مع البيانات القديمة (نص واحد)
          _medications = [
            {'name': data['meds'].toString(), 'dose': '-', 'duration': '-'},
          ];
        }
      }

      setState(() => _isExpanded = true); // فتح النموذج إذا وجدت بيانات
    }
  }

  @override
  void dispose() {
    _mortalityController.dispose();
    _feedController.dispose();
    _weightController.dispose();
    _tempController.dispose();
    _humidityController.dispose();
    super.dispose();
  }

  /// حفظ البيانات
  Future<void> _saveData() async {
    setState(() => _isLoading = true);

    // تجميع البيانات
    final data = {
      'day': widget.dayData.day,
      'mortality': double.tryParse(_mortalityController.text) ?? 0.0,
      'feed': double.tryParse(_feedController.text) ?? 0.0,
      'weight': double.tryParse(_weightController.text) ?? 0.0,
      'temp': double.tryParse(_tempController.text) ?? 0.0,
      'humidity': double.tryParse(_humidityController.text) ?? 0.0,
      'meds': _medications, // حفظ كقائمة
      'date': DateTime.now().toIso8601String(),
    };

    await _controller.saveDayDetails(widget.dayData.day, data);

    if (mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('تم حفظ البيانات بنجاح ✅')));
      setState(() => _isLoading = false);
    }
  }

  /// إضافة دواء جديد
  void _showAddMedicationDialog() {
    final nameController = TextEditingController();
    final doseController = TextEditingController();
    final durationController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('إضافة دواء جديد'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameController,
              decoration: const InputDecoration(
                labelText: 'اسم الدواء',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: doseController,
              decoration: const InputDecoration(
                labelText: 'الجرعة (مثال: 1 مل/لتر)',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: durationController,
              decoration: const InputDecoration(
                labelText: 'المدة (عدد الأيام)',
                border: OutlineInputBorder(),
              ),
              keyboardType: TextInputType.number,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('إلغاء'),
          ),
          ElevatedButton(
            onPressed: () {
              if (nameController.text.isNotEmpty) {
                setState(() {
                  _medications.add({
                    'name': nameController.text,
                    'dose': doseController.text.isNotEmpty
                        ? doseController.text
                        : '-',
                    'duration': durationController.text.isNotEmpty
                        ? durationController.text
                        : '-',
                  });
                });
                Navigator.pop(context);
              }
            },
            child: const Text('إضافة'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // حساب القيم الإجمالية (للمزرعة) (نظرياً)
    final totalFeed =
        (widget.dayData.feedAmountPerBird * widget.birdsCount) / 1000;
    final totalWater =
        (widget.dayData.waterAmountPerBird * widget.birdsCount) / 1000;

    return Scaffold(
      appBar: AppBar(
        title: Text('${widget.dayData.day} يوم - ${widget.breedName}'),
        centerTitle: true,
        backgroundColor: const Color(0xFFF39C12),
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // بطاقة الملخص (العمر والحرارة)
            _buildSummaryCard(),
            const SizedBox(height: 20),

            // === قسم تسجيل البيانات العملي (الجديد) ===
            _buildDataEntrySection(),
            const SizedBox(height: 20),
            // ======================================

            // قسم التغذية (علف ومياه)
            _buildSectionTitle('التغذية والمياه (نظري)'),
            _buildInfoCard(
              icon: LucideIcons.wheat,
              title: 'العلف المقرر',
              content: Column(
                children: [
                  _row('النوع', widget.dayData.feedType),
                  _row('للطائر', '${widget.dayData.feedAmountPerBird} جم'),
                  const Divider(),
                  _row(
                    'الإجمالي للمزرعة',
                    '${totalFeed.toStringAsFixed(1)} كجم',
                    isBold: true,
                  ),
                ],
              ),
              color: Colors.orange[100]!,
            ),

            // ... (باقي الأقسام تبقى كما هي)
            const SizedBox(height: 10),
            _buildInfoCard(
              icon: LucideIcons.droplets,
              title: 'المياه المقررة',
              content: Column(
                children: [
                  _row('للطائر', '${widget.dayData.waterAmountPerBird} مل'),
                  const Divider(),
                  _row(
                    'الإجمالي للمزرعة',
                    '${totalWater.toStringAsFixed(1)} لتر',
                    isBold: true,
                  ),
                ],
              ),
              color: Colors.blue[100]!,
            ),

            const SizedBox(height: 20),

            // قسم البيئة
            _buildSectionTitle('بيئة العنبر'),
            _buildInfoGrid([
              _gridItem(
                LucideIcons.thermometer,
                '${widget.dayData.temperatureCelsius}°C',
                'الحرارة',
                Colors.red,
              ),
              _gridItem(
                LucideIcons.cloud,
                '${widget.dayData.humidityPercentage}%',
                'الرطوبة',
                Colors.blue,
              ),
              _tappableGridItem(
                LucideIcons.wind,
                widget.dayData.ventilation.type,
                'التهوية',
                Colors.green,
                onTap: () => _showVentilationDetails(),
              ),
              _gridItem(
                LucideIcons.lightbulb,
                '${widget.dayData.lightingHours} ساعة',
                'الإضاءة',
                Colors.amber,
              ),
            ]),

            const SizedBox(height: 20),

            // قسم الصحة
            _buildSectionTitle('الصحة والرعاية'),
            if (widget.dayData.vaccinations.isNotEmpty)
              _buildInfoCard(
                icon: LucideIcons.syringe,
                title: 'التحصينات',
                content: Text(
                  widget.dayData.vaccinations,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                color: Colors.purple[100]!,
              ),
            // الأمراض المتوقعة حسب العمر (من ملفات البيانات)
            if (_isLoadingDiseases)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 10),
                child: Center(child: CircularProgressIndicator()),
              )
            else if (_expectedDiseases.isNotEmpty)
              _buildInfoCard(
                icon: LucideIcons.alertTriangle,
                title:
                    'أمراض متوقعة في هذا العمر (${_expectedDiseases.length})',
                content: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: _expectedDiseases.map((disease) {
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: InkWell(
                        onTap: () => DiseaseCardWidget.showDetailsDirectly(
                          context,
                          disease,
                        ),
                        borderRadius: BorderRadius.circular(8),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 10,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.red[50],
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: Colors.red[200]!),
                          ),
                          child: Row(
                            children: [
                              Icon(
                                LucideIcons.alertTriangle,
                                size: 18,
                                color: Colors.red[700],
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      disease.name,
                                      style: TextStyle(
                                        fontWeight: FontWeight.bold,
                                        color: Colors.red[800],
                                      ),
                                    ),
                                    if (disease.infectionAge != null)
                                      Text(
                                        'عمر الإصابة: ${disease.infectionAge}',
                                        style: TextStyle(
                                          fontSize: 11,
                                          color: Colors.red[600],
                                        ),
                                      ),
                                  ],
                                ),
                              ),
                              Icon(
                                LucideIcons.chevronLeft,
                                size: 16,
                                color: Colors.red[400],
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
                color: Colors.red[100]!,
              )
            else if (widget.dayData.expectedDiseases.isNotEmpty)
              _buildInfoCard(
                icon: LucideIcons.alertTriangle,
                title: 'أمراض متوقعة',
                content: Text(
                  widget.dayData.expectedDiseases,
                  style: const TextStyle(color: Colors.red),
                ),
                color: Colors.red[50]!,
              ),
            if (widget.dayData.recommendedMedications.isNotEmpty)
              _buildInfoCard(
                icon: LucideIcons.pill,
                title: 'أدوية مقترحة',
                content: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: widget.dayData.recommendedMedications.map((med) {
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: InkWell(
                        onTap: () => _showMedicationDetails(med),
                        borderRadius: BorderRadius.circular(8),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.green[50],
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: Colors.green[200]!),
                          ),
                          child: Row(
                            children: [
                              Icon(
                                LucideIcons.pill,
                                size: 16,
                                color: Colors.green[700],
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      med.name,
                                      style: TextStyle(
                                        fontWeight: FontWeight.bold,
                                        color: Colors.green[800],
                                      ),
                                    ),
                                    if (med.type.isNotEmpty)
                                      Text(
                                        med.type,
                                        style: TextStyle(
                                          fontSize: 12,
                                          color: Colors.green[600],
                                        ),
                                      ),
                                  ],
                                ),
                              ),
                              Icon(
                                LucideIcons.chevronLeft,
                                size: 16,
                                color: Colors.green[400],
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
                color: Colors.green[100]!,
              ),

            const SizedBox(height: 20),

            // مؤشرات الأداء
            _buildSectionTitle('مؤشرات الأداء'),
            _buildInfoCard(
              icon: LucideIcons.scale,
              title: 'الوزن المثالي',
              content: Text('${widget.dayData.idealBodyWeightGrams} جم'),
              color: Colors.grey[200]!,
            ),
            if (widget.dayData.notes.isNotEmpty)
              _buildInfoCard(
                icon: LucideIcons.stickyNote,
                title: 'ملاحظات هامة',
                content: Text(widget.dayData.notes),
                color: Colors.yellow[100]!,
              ),
          ],
        ),
      ),
    );
  }

  // === واجهة إدخال البيانات ===
  Widget _buildDataEntrySection() {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      child: ExpansionTile(
        initiallyExpanded: _isExpanded,
        onExpansionChanged: (val) => setState(() => _isExpanded = val),
        leading: const Icon(LucideIcons.edit3, color: Color(0xFFF39C12)),
        title: const Text(
          'تسجيل البيانات اليومية',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
        ),
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(
                      child: _buildInputRow(
                        'النافق (عدد)',
                        _mortalityController,
                        LucideIcons.skull,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _buildInputRow(
                        'العلف (كجم)',
                        _feedController,
                        LucideIcons.wheat,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: _buildInputRow(
                        'الوزن (جم)',
                        _weightController,
                        LucideIcons.scale,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: _buildInputRow(
                        'الحرارة °C',
                        _tempController,
                        LucideIcons.thermometer,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _buildInputRow(
                        'الرطوبة %',
                        _humidityController,
                        LucideIcons.cloud,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),

                // قسم الأدوية الجديد
                const Align(
                  alignment: Alignment.centerRight,
                  child: Text(
                    'الأدوية والعلاجات المضافة:',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                  ),
                ),
                const SizedBox(height: 10),
                if (_medications.isEmpty)
                  const Text(
                    'لم يتم إضافة أدوية بعد',
                    style: TextStyle(color: Colors.grey),
                  ),

                ..._medications.asMap().entries.map((entry) {
                  final index = entry.key;
                  final med = entry.value;
                  return Card(
                    margin: const EdgeInsets.symmetric(vertical: 5),
                    color: Colors.blue[50],
                    child: ListTile(
                      leading: const Icon(LucideIcons.pill, color: Colors.blue),
                      title: Text(
                        med['name'] ?? '',
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      subtitle: Text(
                        'الجرعة: ${med['dose']} | المدة: ${med['duration']} أيام',
                      ),
                      trailing: IconButton(
                        icon: const Icon(
                          LucideIcons.trash2,
                          color: Colors.red,
                          size: 20,
                        ),
                        onPressed: () {
                          setState(() {
                            _medications.removeAt(index);
                          });
                        },
                      ),
                    ),
                  );
                }).toList(),

                const SizedBox(height: 10),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: _showAddMedicationDialog,
                    icon: const Icon(LucideIcons.plus),
                    label: const Text('إضافة دواء / تحصين'),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                  ),
                ),

                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: _isLoading ? null : _saveData,
                    icon: const Icon(Icons.save),
                    label: Text(_isLoading ? 'جاري الحفظ...' : 'حفظ البيانات'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF2ECC71),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInputRow(
    String label,
    TextEditingController controller,
    IconData icon,
  ) {
    return TextField(
      controller: controller,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon, size: 20),
        border: const OutlineInputBorder(),
        contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      ),
    );
  }
  // ============================

  Widget _buildSummaryCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFFF39C12), Colors.orangeAccent],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(15),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          Column(
            children: [
              const Text(
                'العمر',
                style: TextStyle(color: Colors.white, fontSize: 16),
              ),
              Text(
                '${widget.dayData.day} يوم',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          Container(height: 40, width: 1, color: Colors.white54),
          Column(
            children: [
              const Text(
                'السلالة',
                style: TextStyle(color: Colors.white, fontSize: 16),
              ),
              Text(
                widget.breedName,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        children: [
          Container(width: 5, height: 20, color: const Color(0xFFF39C12)),
          const SizedBox(width: 10),
          Text(
            title,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Color(0xFF2C3E50),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoCard({
    required IconData icon,
    required String title,
    required Widget content,
    required Color color,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: color.withOpacity(0.5),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.8)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: Colors.black54, size: 20),
              const SizedBox(width: 8),
              Text(
                title,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                  color: Colors.black87,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          content,
        ],
      ),
    );
  }

  Widget _row(String label, String value, {bool isBold = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(color: Colors.black54)),
          Text(
            value,
            style: TextStyle(
              fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
              fontSize: isBold ? 16 : 14,
              color: Colors.black87,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoGrid(List<Widget> children) {
    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      mainAxisSpacing: 10,
      crossAxisSpacing: 10,
      childAspectRatio: 2.5,
      children: children,
    );
  }

  Widget _gridItem(IconData icon, String value, String label, Color color) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.grey[300]!),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            blurRadius: 5,
            spreadRadius: 1,
          ),
        ],
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 18,
            backgroundColor: color.withOpacity(0.1),
            child: Icon(icon, color: color, size: 18),
          ),
          const SizedBox(width: 10),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                value,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                ),
              ),
              Text(
                label,
                style: const TextStyle(fontSize: 12, color: Colors.grey),
              ),
            ],
          ),
        ],
      ),
    );
  }

  /// عنصر شبكة قابل للضغط
  Widget _tappableGridItem(
    IconData icon,
    String value,
    String label,
    Color color, {
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: color.withOpacity(0.3)),
          boxShadow: [
            BoxShadow(
              color: Colors.grey.withOpacity(0.1),
              blurRadius: 5,
              spreadRadius: 1,
            ),
          ],
        ),
        child: Row(
          children: [
            CircleAvatar(
              radius: 18,
              backgroundColor: color.withOpacity(0.1),
              child: Icon(icon, color: color, size: 18),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    value,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                  Row(
                    children: [
                      Text(
                        label,
                        style: const TextStyle(
                          fontSize: 12,
                          color: Colors.grey,
                        ),
                      ),
                      const SizedBox(width: 4),
                      Icon(
                        LucideIcons.info,
                        size: 12,
                        color: color.withOpacity(0.5),
                      ),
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

  /// عرض تفاصيل التهوية في BottomSheet
  void _showVentilationDetails() {
    final vent = widget.dayData.ventilation;
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return Directionality(
          textDirection: TextDirection.rtl,
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // العنوان
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: Colors.grey[300],
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    CircleAvatar(
                      backgroundColor: Colors.green[100],
                      child: Icon(LucideIcons.wind, color: Colors.green[700]),
                    ),
                    const SizedBox(width: 12),
                    Text(
                      'تفاصيل التهوية',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Colors.green[800],
                      ),
                    ),
                  ],
                ),
                const Divider(height: 24),

                // نوع التهوية
                _detailRow(LucideIcons.wind, 'النوع', vent.type),
                const SizedBox(height: 12),

                // كمية الهواء
                if (vent.airPerBirdM3Hr > 0)
                  _detailRow(
                    LucideIcons.gauge,
                    'هواء لكل طائر',
                    '${vent.airPerBirdM3Hr} م³/ساعة',
                  ),
                const SizedBox(height: 12),

                // التفاصيل
                if (vent.details.isNotEmpty) ...[
                  _detailRow(LucideIcons.fileText, 'التفاصيل', vent.details),
                  const SizedBox(height: 12),
                ],

                // النصائح
                if (vent.tips.isNotEmpty)
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.amber[50],
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: Colors.amber[200]!),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(
                          LucideIcons.lightbulb,
                          size: 18,
                          color: Colors.amber[700],
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            vent.tips,
                            style: TextStyle(color: Colors.amber[900]),
                          ),
                        ),
                      ],
                    ),
                  ),
                const SizedBox(height: 16),
              ],
            ),
          ),
        );
      },
    );
  }

  /// عرض تفاصيل الدواء
  void _showMedicationDetails(MedicationRecommendation med) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return DraggableScrollableSheet(
          initialChildSize: 0.6,
          minChildSize: 0.4,
          maxChildSize: 0.95,
          builder: (_, scrollController) {
            return Container(
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
              ),
              child: FutureBuilder<PharmaceuticalModel?>(
                future: _controller.findMedication(med.name),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  final pharma = snapshot.data;

                  return Directionality(
                    textDirection: TextDirection.rtl,
                    child: ListView(
                      controller: scrollController,
                      padding: const EdgeInsets.all(20),
                      children: [
                        Center(
                          child: Container(
                            width: 40,
                            height: 4,
                            decoration: BoxDecoration(
                              color: Colors.grey[300],
                              borderRadius: BorderRadius.circular(2),
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),

                        // Header
                        Row(
                          children: [
                            CircleAvatar(
                              backgroundColor: Colors.green[100],
                              child: Icon(
                                LucideIcons.pill,
                                color: Colors.green[700],
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    pharma?.nameAr ?? med.name,
                                    style: TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.green[800],
                                    ),
                                  ),
                                  if (pharma != null)
                                    Text(
                                      pharma.name,
                                      style: TextStyle(
                                        fontSize: 14,
                                        color: Colors.green[600],
                                      ),
                                    ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const Divider(height: 24),

                        if (pharma != null) ...[
                          // تفاصيل الدواء الكاملة
                          _detailSection(
                            'الوصف',
                            pharma.description,
                            LucideIcons.fileText,
                          ),
                          _detailSection(
                            'الاستخدامات',
                            pharma.usedFor.join('، '),
                            LucideIcons.checkCircle,
                          ),
                          _detailSection(
                            'الجرعة',
                            pharma.dosage,
                            LucideIcons.flaskConical,
                          ),
                          _detailSection(
                            'الشكل الدوائي',
                            pharma.form,
                            LucideIcons.box,
                          ),
                          if (pharma.notes.isNotEmpty)
                            Container(
                              margin: const EdgeInsets.only(top: 10),
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: Colors.amber[50],
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(color: Colors.amber[200]!),
                              ),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Icon(
                                    LucideIcons.alertTriangle,
                                    size: 18,
                                    color: Colors.amber[700],
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      pharma.notes,
                                      style: TextStyle(
                                        color: Colors.amber[900],
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),

                          const SizedBox(height: 10),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: pharma.commercialNames
                                .map(
                                  (name) => Chip(
                                    label: Text(
                                      name,
                                      style: const TextStyle(fontSize: 12),
                                    ),
                                    backgroundColor: Colors.green[50],
                                    padding: EdgeInsets.zero,
                                    visualDensity: VisualDensity.compact,
                                  ),
                                )
                                .toList(),
                          ),
                        ] else ...[
                          // البيانات الأساسية فقط في حالة عدم العثور على الدواء
                          if (med.type.isNotEmpty)
                            _detailRow(LucideIcons.tag, 'النوع', med.type),
                          const SizedBox(height: 12),
                          if (med.purpose.isNotEmpty)
                            _detailRow(
                              LucideIcons.target,
                              'الغرض',
                              med.purpose,
                            ),

                          const SizedBox(height: 20),
                          Container(
                            padding: const EdgeInsets.all(15),
                            decoration: BoxDecoration(
                              color: Colors.grey[100],
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: const Row(
                              children: [
                                Icon(LucideIcons.info, color: Colors.grey),
                                SizedBox(width: 10),
                                Expanded(
                                  child: Text(
                                    'لا تتوفر تفاصيل إضافية لهذا الدواء في قاعدة البيانات حالياً.',
                                    style: TextStyle(color: Colors.grey),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ],
                    ),
                  );
                },
              ),
            );
          },
        );
      },
    );
  }

  Widget _detailSection(String title, String content, IconData icon) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 16, color: Colors.grey[600]),
              const SizedBox(width: 8),
              Text(
                title,
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: Colors.grey[800],
                  fontSize: 14,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Padding(
            padding: const EdgeInsets.only(right: 24),
            child: Text(
              content,
              style: const TextStyle(
                fontSize: 14,
                height: 1.5,
                color: Colors.black87,
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// صف تفاصيل
  Widget _detailRow(IconData icon, String label, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 18, color: Colors.grey[600]),
        const SizedBox(width: 8),
        Text(
          '$label: ',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: Colors.grey[700],
          ),
        ),
        Expanded(child: Text(value, style: const TextStyle(fontSize: 14))),
      ],
    );
  }
}
