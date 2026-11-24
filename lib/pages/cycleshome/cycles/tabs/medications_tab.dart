import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'dart:io';
import 'package:isar/isar.dart';
import '../../../../isar_database/cycles/models/cycle.dart';
import '../../../../isar_database/cycles/models/daily_house_stats.dart';
import 'package:dajn/isar_database/isar_service.dart';

class MedicationsTab extends StatefulWidget {
  final Cycle cycle;
  final int numberOfHouses;

  const MedicationsTab({
    super.key,
    required this.cycle,
    required this.numberOfHouses,
  });

  @override
  State<MedicationsTab> createState() => _MedicationsTabState();
}

class _MedicationsTabState extends State<MedicationsTab> {
  // التصفية
  int? _selectedHouse;

  // قائمة التصنيفات الثابتة
  final List<String> _categories = [
    'مضاد حيوي تنفسي',
    'مضاد حيوي معوي',
    'رفع مناعه',
    'مضاد فيروسي',
    'فيتامينات',
    'تحصينات',
    'أخرى',
  ];

  @override
  void dispose() {
    super.dispose();
  }

  // State for caching
  List<DailyHouseStats> _stats = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _selectedHouse = 1; // Default to house 1
    _loadData();
  }

  Future<void> _loadData() async {
    try {
      final data = await IsarService().getHouseStatsForCycle(widget.cycle.id);
      if (mounted) {
        setState(() {
          _stats = data;
          _isLoading = false;
        });
      }
    } catch (e) {
      debugPrint('Error loading stats: $e');
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    final allStats = _stats;

    // جمع كل الأدوية مع معلوماتها
    List<Map<String, dynamic>> allMedications = [];

    for (var stat in allStats) {
      if (stat.medications != null && stat.medications!.isNotEmpty) {
        try {
          final json = jsonDecode(stat.medications!);
          if (json is List) {
            for (int i = 0; i < json.length; i++) {
              final med = json[i];
              final medMap = Map<String, dynamic>.from(med);
              medMap['date'] = stat.date;
              medMap['houseNumber'] = stat.houseNumber;
              medMap['statId'] = stat.id;
              medMap['originalIndex'] = i; // Store index for deletion
              allMedications.add(medMap);
            }
          }
        } catch (_) {}
      }
    }

    // تطبيق التصفية
    var filteredMeds = allMedications;

    if (_selectedHouse != null) {
      filteredMeds = filteredMeds.where((med) {
        return med['houseNumber'] == _selectedHouse;
      }).toList();
    }

    // ترتيب حسب التاريخ (الأحدث أولاً)
    filteredMeds.sort(
      (a, b) => (b['date'] as DateTime).compareTo(a['date'] as DateTime),
    );

    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _showAddMedsDialog,
        label: const Text('إضافة دواء'),
        icon: const Icon(Icons.medication),
        backgroundColor: Colors.teal,
      ),
      body: Column(
        children: [
          // شريط التصفية بالعنابر
          _buildHouseFilters(),

          // قائمة الأدوية
          Expanded(
            child: filteredMeds.isEmpty
                ? _buildEmptyState()
                : ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: filteredMeds.length,
                    itemBuilder: (context, index) {
                      final med = filteredMeds[index];
                      return _buildMedicationCard(med);
                    },
                  ),
          ),
        ],
      ),
    );
  }

  /// شريط فلاتر العنابر
  Widget _buildHouseFilters() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.05),
            blurRadius: 5,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'تصفية حسب العنبر:',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: Colors.grey,
            ),
          ),
          const SizedBox(height: 8),
          SingleChildScrollView(
            key: const PageStorageKey('medication_house_filters'),
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                // العنابر
                ...List.generate(widget.numberOfHouses > 0 ? widget.numberOfHouses : 1, (index) {
                  int houseNum = index + 1;
                  return Padding(
                    padding: const EdgeInsets.only(left: 8),
                    child: FilterChip(
                      label: Text('عنبر $houseNum'),
                      selected: _selectedHouse == houseNum,
                      onSelected: (selected) {
                        setState(() {
                          if (selected) _selectedHouse = houseNum;
                        });
                      },
                      selectedColor: Colors.green[100],
                      backgroundColor: Colors.grey[50],
                      checkmarkColor: Colors.green[800],
                      labelStyle: TextStyle(
                        color: _selectedHouse == houseNum
                            ? Colors.green[900]
                            : Colors.black87,
                        fontWeight: _selectedHouse == houseNum
                            ? FontWeight.bold
                            : FontWeight.normal,
                      ),
                    ),
                  );
                }),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(LucideIcons.pill, size: 64, color: Colors.grey[400]),
          const SizedBox(height: 16),
          Text(
            'لا توجد أدوية مسجلة في هذا العنبر',
            style: TextStyle(fontSize: 16, color: Colors.grey[600]),
          ),
        ],
      ),
    );
  }

  Widget _buildMedicationCard(Map<String, dynamic> med) {
    String tradeName = med['tradeName']?.toString() ?? med['name']?.toString() ?? '';
    String activeIngredient = med['activeIngredient']?.toString() ?? '';
    
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.teal.withOpacity(0.2)),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // اسم الدواء وعنبر
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.teal[50],
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(
                  LucideIcons.pill,
                  color: Colors.teal[700],
                  size: 18,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      tradeName.isNotEmpty ? tradeName : (activeIngredient.isNotEmpty ? activeIngredient : 'بدون اسم'),
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 15,
                      ),
                    ),
                    if (activeIngredient.isNotEmpty && tradeName.isNotEmpty)
                      Text(
                        activeIngredient,
                        style: TextStyle(
                            fontSize: 12, color: Colors.teal[800], fontWeight: FontWeight.w500),
                      ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.blue[50],
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(LucideIcons.calendar, size: 12, color: Colors.blue[700]),
                    const SizedBox(width: 4),
                    Text(
                      DateFormat('yyyy-MM-dd').format(med['date'] as DateTime),
                      style: TextStyle(fontSize: 11, color: Colors.blue[700]),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              // Edit Button
              InkWell(
                onTap: () => _showEditMedsDialog(med),
                borderRadius: BorderRadius.circular(20),
                child: Padding(
                  padding: const EdgeInsets.all(4),
                  child: Icon(
                    LucideIcons.edit3,
                    size: 20,
                    color: Colors.blue[400],
                  ),
                ),
              ),
              const SizedBox(width: 4),
              // Delete Button
              InkWell(
                onTap: () => _deleteMedication(med),
                borderRadius: BorderRadius.circular(20),
                child: Padding(
                  padding: const EdgeInsets.all(4),
                  child: Icon(
                    Icons.delete_outline,
                    size: 20,
                    color: Colors.red[300],
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 10),

          // تفاصيل الدواء
          Wrap(
            spacing: 12,
            runSpacing: 8,
            children: [
              if (med['dose'] != null && med['dose'].toString().isNotEmpty)
                _infoChip(LucideIcons.beaker, 'الجرعة', med['dose'].toString()),
              if (med['duration'] != null &&
                  med['duration'].toString().isNotEmpty)
                _infoChip(LucideIcons.clock, 'المدة', '${med['duration']} يوم'),
              if (med['reason'] != null && med['reason'].toString().isNotEmpty)
                _infoChip(
                  LucideIcons.helpCircle,
                  'السبب',
                  med['reason'].toString(),
                ),
              if (med['category'] != null &&
                  med['category'].toString().isNotEmpty)
                _infoChip(
                  LucideIcons.tag,
                  'التصنيف',
                  med['category'].toString(),
                ),
            ],
          ),

          // الصور إن وجدت
          if (med['images'] != null && (med['images'] as List).isNotEmpty) ...[
            const SizedBox(height: 10),
            SizedBox(
              height: 60,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: (med['images'] as List).length,
                itemBuilder: (_, idx) {
                  final imgPath = med['images'][idx];
                  return Padding(
                    padding: const EdgeInsets.only(left: 8),
                    child: GestureDetector(
                      onTap: () => _showImagePreview(imgPath),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: Image.file(
                          File(imgPath),
                          width: 60,
                          height: 60,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) =>
                              Container(
                                width: 60,
                                height: 60,
                                color: Colors.grey[200],
                                child: const Icon(Icons.broken_image, size: 20),
                              ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _infoChip(IconData icon, String label, String value) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.grey[100],
        borderRadius: BorderRadius.circular(6),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: Colors.grey[600]),
          const SizedBox(width: 4),
          Text(
            '$label: $value',
            style: TextStyle(fontSize: 12, color: Colors.grey[700]),
          ),
        ],
      ),
    );
  }

  void _showImagePreview(String path) {
    showDialog(
      context: context,
      builder: (_) => Dialog(
        child: ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: Image.file(File(path)),
        ),
      ),
    );
  }

  void _showAddMedsDialog() {
    DateTime selectedDate = DateTime.now();
    int houseCount = widget.numberOfHouses > 0 ? widget.numberOfHouses : 1;
    List<bool> selectedHouses = List.generate(houseCount, (i) => true);
    TextEditingController tradeNameCtrl = TextEditingController();
    TextEditingController activeIngredientCtrl = TextEditingController();
    TextEditingController doseCtrl = TextEditingController();
    TextEditingController durationCtrl = TextEditingController(); // مدة الإعطاء
    TextEditingController reasonCtrl = TextEditingController(); // سبب الإعطاء
    String selectedCategory = _categories[0]; // التصنيف الافتراضي
    List<String> imagePaths = [];
    final picker = ImagePicker();

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          title: Row(
            children: [
              Icon(LucideIcons.pill, color: Colors.teal[700]),
              const SizedBox(width: 8),
              const Text('إضافة دواء / لقاح'),
            ],
          ),
          content: SizedBox(
            width: double.maxFinite,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // 1. الاسم التجاري
                  TextField(
                    controller: tradeNameCtrl,
                    decoration: InputDecoration(
                      labelText: 'الاسم التجاري للدواء',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      prefixIcon: const Icon(LucideIcons.pill),
                    ),
                  ),
                  const SizedBox(height: 12),

                  // 1.5. المادة الفعالة
                  TextField(
                    controller: activeIngredientCtrl,
                    decoration: InputDecoration(
                      labelText: 'المادة الفعالة (اختياري)',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      prefixIcon: const Icon(LucideIcons.flaskConical),
                    ),
                  ),
                  const SizedBox(height: 12),

                  // 2. الجرعة
                  TextField(
                    controller: doseCtrl,
                    decoration: InputDecoration(
                      labelText: 'الجرعة (مثال: 1سم/لتر)',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      prefixIcon: const Icon(LucideIcons.beaker),
                    ),
                  ),
                  const SizedBox(height: 12),

                  // 3. مدة الإعطاء (جديد)
                  TextField(
                    controller: durationCtrl,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      labelText: 'مدة الإعطاء (بالأيام)',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      prefixIcon: const Icon(LucideIcons.clock),
                      suffixText: 'يوم',
                    ),
                  ),
                  const SizedBox(height: 12),

                  // 4. سبب الإعطاء (جديد)
                  TextField(
                    controller: reasonCtrl,
                    decoration: InputDecoration(
                      labelText: 'سبب الإعطاء',
                      hintText: 'مثال: وقائي، علاجي، تحفيز...',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      prefixIcon: const Icon(LucideIcons.helpCircle),
                    ),
                  ),
                  // 5. التصنيف (جديد)
                  const Text(
                    'تصنيف الدواء:',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    children: _categories.map((cat) {
                      return ChoiceChip(
                        label: Text(cat),
                        selected: selectedCategory == cat,
                        selectedColor: Colors.teal[200],
                        onSelected: (selected) {
                          if (selected) {
                            setDialogState(() => selectedCategory = cat);
                          }
                        },
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 12),

                  // 6. تاريخ البدء

                  // 5. تاريخ البدء
                  Card(
                    child: ListTile(
                      title: Text(
                        DateFormat('yyyy-MM-dd').format(selectedDate),
                      ),
                      subtitle: const Text('تاريخ البدء'),
                      leading: Icon(
                        Icons.calendar_month,
                        color: Colors.teal[600],
                      ),
                      onTap: () async {
                        final p = await showDatePicker(
                          context: context,
                          initialDate: selectedDate,
                          firstDate: DateTime(2000),
                          lastDate: DateTime(2100),
                        );
                        if (p != null) setDialogState(() => selectedDate = p);
                      },
                    ),
                  ),
                  const SizedBox(height: 12),

                  // الصور
                  Row(
                    children: [
                      OutlinedButton.icon(
                        onPressed: () async {
                          final images = await picker.pickMultiImage();
                          if (images.isNotEmpty) {
                            setDialogState(
                              () =>
                                  imagePaths.addAll(images.map((e) => e.path)),
                            );
                          }
                        },
                        icon: const Icon(Icons.photo_library),
                        label: const Text('إضافة صور'),
                      ),
                      const SizedBox(width: 8),
                      if (imagePaths.isNotEmpty)
                        Text(
                          '${imagePaths.length} صورة',
                          style: TextStyle(color: Colors.teal[700]),
                        ),
                    ],
                  ),
                  if (imagePaths.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    SizedBox(
                      height: 80,
                      child: ListView.builder(
                        scrollDirection: Axis.horizontal,
                        itemCount: imagePaths.length,
                        itemBuilder: (_, idx) => Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: Stack(
                            children: [
                              ClipRRect(
                                borderRadius: BorderRadius.circular(8),
                                child: Image.file(
                                  File(imagePaths[idx]),
                                  width: 80,
                                  height: 80,
                                  fit: BoxFit.cover,
                                ),
                              ),
                              Positioned(
                                top: 2,
                                right: 2,
                                child: GestureDetector(
                                  onTap: () => setDialogState(
                                    () => imagePaths.removeAt(idx),
                                  ),
                                  child: Container(
                                    padding: const EdgeInsets.all(2),
                                    decoration: const BoxDecoration(
                                      color: Colors.red,
                                      shape: BoxShape.circle,
                                    ),
                                    child: const Icon(
                                      Icons.close,
                                      size: 14,
                                      color: Colors.white,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],

                  const Divider(height: 24),
                  const Text(
                    'تحديد العنابر:',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    children: List.generate(
                      houseCount,
                      (i) => FilterChip(
                        label: Text('عنبر ${i + 1}'),
                        selected: selectedHouses[i],
                        selectedColor: Colors.teal[200],
                        onSelected: (v) =>
                            setDialogState(() => selectedHouses[i] = v),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('إلغاء'),
            ),
            ElevatedButton(
              onPressed: () => _saveMedication(
                ctx,
                tradeNameCtrl.text,
                activeIngredientCtrl.text,
                doseCtrl.text,
                durationCtrl.text,
                reasonCtrl.text,
                selectedCategory,
                imagePaths,
                selectedDate,
                selectedHouses,
              ),
              style: ElevatedButton.styleFrom(backgroundColor: Colors.teal),
              child: const Text('حفظ'),
            ),
          ],
        ),
      ),
    );
  }

  /// حفظ الدواء
  Future<void> _saveMedication(
    BuildContext ctx,
    String tradeName,
    String activeIngredient,
    String dose,
    String duration,
    String reason,
    String category,
    List<String> imagePaths,
    DateTime selectedDate,
    List<bool> selectedHouses,
  ) async {
    if (tradeName.isEmpty && activeIngredient.isEmpty) return;

    final medData = {
      'tradeName': tradeName,
      'activeIngredient': activeIngredient,
      'dose': dose,
      'duration': int.tryParse(duration),
      'reason': reason,
      'category': category,
      'images': imagePaths,
    };

    final db = IsarService();
    bool saved = false;

    for (int i = 0; i < selectedHouses.length; i++) {
      if (!selectedHouses[i]) continue;

      var existingList = await db.getHouseStatsForCycle(widget.cycle.id);

      DailyHouseStats? existing;
      try {
        existing = existingList.firstWhere(
          (e) =>
              e.date.year == selectedDate.year &&
              e.date.month == selectedDate.month &&
              e.date.day == selectedDate.day &&
              e.houseNumber == (i + 1),
        );
      } catch (_) {
        existing = null;
      }

      List<Map<String, dynamic>> medsList = [];
      if (existing?.medications != null && existing!.medications!.isNotEmpty) {
        try {
          final existingMeds = jsonDecode(existing.medications!);
          if (existingMeds is List) {
            medsList = List<Map<String, dynamic>>.from(existingMeds);
          } else if (existingMeds is Map) {
            medsList.add(Map<String, dynamic>.from(existingMeds));
          }
        } catch (_) {}
      }
      medsList.add(medData);

      final newStats = existing != null
          ? existing.copyWith(medications: jsonEncode(medsList))
          : DailyHouseStats(
              houseNumber: i + 1,
              date: selectedDate,
              medications: jsonEncode(medsList),
            );

      await db.saveDailyHouseStatsWithDate(
        newStats,
        widget.cycle.id,
        selectedDate,
      );
      saved = true;
    }

    if (saved) {
      if (ctx.mounted) Navigator.pop(ctx);
      _loadData(); // Reload data to update UI
    }
  }

  void _showEditMedsDialog(Map<String, dynamic> med) {
    TextEditingController tradeNameCtrl = TextEditingController(text: med['tradeName']?.toString() ?? '');
    TextEditingController activeIngredientCtrl = TextEditingController(text: med['activeIngredient']?.toString() ?? '');
    TextEditingController doseCtrl = TextEditingController(text: med['dose']?.toString() ?? '');
    TextEditingController durationCtrl = TextEditingController(text: med['duration']?.toString() ?? '');
    TextEditingController reasonCtrl = TextEditingController(text: med['reason']?.toString() ?? '');
    
    String selectedCategory = med['category']?.toString() ?? _categories[0];
    if (!_categories.contains(selectedCategory)) {
        selectedCategory = _categories[0];
    }
    
    List<String> imagePaths = [];
    if (med['images'] != null && med['images'] is List) {
       imagePaths = List<String>.from(med['images']);
    }
    
    final picker = ImagePicker();

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          title: Row(
            children: [
              Icon(LucideIcons.edit3, color: Colors.blue[700]),
              const SizedBox(width: 8),
              const Text('تعديل الدواء'),
            ],
          ),
          content: SizedBox(
            width: double.maxFinite,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // 1. الاسم التجاري
                  TextField(
                    controller: tradeNameCtrl,
                    decoration: InputDecoration(
                      labelText: 'الاسم التجاري للدواء',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      prefixIcon: const Icon(LucideIcons.pill),
                    ),
                  ),
                  const SizedBox(height: 12),

                  // 1.5. المادة الفعالة
                  TextField(
                    controller: activeIngredientCtrl,
                    decoration: InputDecoration(
                      labelText: 'المادة الفعالة (اختياري)',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      prefixIcon: const Icon(LucideIcons.flaskConical),
                    ),
                  ),
                  const SizedBox(height: 12),

                  // 2. الجرعة
                  TextField(
                    controller: doseCtrl,
                    decoration: InputDecoration(
                      labelText: 'الجرعة (مثال: 1سم/لتر)',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      prefixIcon: const Icon(LucideIcons.beaker),
                    ),
                  ),
                  const SizedBox(height: 12),

                  // 3. مدة الإعطاء
                  TextField(
                    controller: durationCtrl,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      labelText: 'مدة الإعطاء (بالأيام)',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      prefixIcon: const Icon(LucideIcons.clock),
                      suffixText: 'يوم',
                    ),
                  ),
                  const SizedBox(height: 12),

                  // 4. سبب الإعطاء
                  TextField(
                    controller: reasonCtrl,
                    decoration: InputDecoration(
                      labelText: 'سبب الإعطاء',
                      hintText: 'مثال: وقائي، علاجي، تحفيز...',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      prefixIcon: const Icon(LucideIcons.helpCircle),
                    ),
                  ),
                  const SizedBox(height: 12),

                  // 5. التصنيف
                  const Text(
                    'تصنيف الدواء:',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    children: _categories.map((cat) {
                      return ChoiceChip(
                        label: Text(cat),
                        selected: selectedCategory == cat,
                        selectedColor: Colors.blue[200],
                        onSelected: (selected) {
                          if (selected) {
                            setDialogState(() => selectedCategory = cat);
                          }
                        },
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 12),
                  
                  // الصور
                  Row(
                    children: [
                      OutlinedButton.icon(
                        onPressed: () async {
                          final images = await picker.pickMultiImage();
                          if (images.isNotEmpty) {
                            setDialogState(
                              () => imagePaths.addAll(images.map((e) => e.path)),
                            );
                          }
                        },
                        icon: const Icon(Icons.photo_library),
                        label: const Text('إضافة صور'),
                      ),
                      const SizedBox(width: 8),
                      if (imagePaths.isNotEmpty)
                        Text(
                          '${imagePaths.length} صورة',
                          style: TextStyle(color: Colors.blue[700]),
                        ),
                    ],
                  ),
                  if (imagePaths.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    SizedBox(
                      height: 80,
                      child: ListView.builder(
                        scrollDirection: Axis.horizontal,
                        itemCount: imagePaths.length,
                        itemBuilder: (_, idx) => Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: Stack(
                            children: [
                              ClipRRect(
                                borderRadius: BorderRadius.circular(8),
                                child: Image.file(
                                  File(imagePaths[idx]),
                                  width: 80,
                                  height: 80,
                                  fit: BoxFit.cover,
                                ),
                              ),
                              Positioned(
                                top: 2,
                                right: 2,
                                child: GestureDetector(
                                  onTap: () => setDialogState(
                                    () => imagePaths.removeAt(idx),
                                  ),
                                  child: Container(
                                    padding: const EdgeInsets.all(2),
                                    decoration: const BoxDecoration(
                                      color: Colors.red,
                                      shape: BoxShape.circle,
                                    ),
                                    child: const Icon(
                                      Icons.close,
                                      size: 14,
                                      color: Colors.white,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('إلغاء'),
            ),
            ElevatedButton(
              onPressed: () => _updateMedication(
                ctx,
                med,
                tradeNameCtrl.text,
                activeIngredientCtrl.text,
                doseCtrl.text,
                durationCtrl.text,
                reasonCtrl.text,
                selectedCategory,
                imagePaths,
              ),
              style: ElevatedButton.styleFrom(backgroundColor: Colors.blue),
              child: const Text('حفظ التعديلات'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _updateMedication(
    BuildContext ctx,
    Map<String, dynamic> oldMed,
    String tradeName,
    String activeIngredient,
    String dose,
    String duration,
    String reason,
    String category,
    List<String> imagePaths,
  ) async {
    if (tradeName.isEmpty && activeIngredient.isEmpty) return;

    final statId = oldMed['statId'];
    final originalIndex = oldMed['originalIndex'] as int;
    final statIndex = _stats.indexWhere((s) => s.id == statId);

    if (statIndex != -1) {
      final stat = _stats[statIndex];
      if (stat.medications != null) {
        try {
          final json = jsonDecode(stat.medications!);
          if (json is List) {
            final List<dynamic> newList = List.from(json);
            if (originalIndex >= 0 && originalIndex < newList.length) {
              
              // update data
              Map<String, dynamic> updatedMed = Map<String, dynamic>.from(newList[originalIndex] as Map);
              updatedMed['tradeName'] = tradeName;
              updatedMed['activeIngredient'] = activeIngredient;
              updatedMed['dose'] = dose;
              updatedMed['duration'] = int.tryParse(duration);
              updatedMed['reason'] = reason;
              updatedMed['category'] = category;
              updatedMed['images'] = imagePaths;
              
              newList[originalIndex] = updatedMed;

              final updatedStat = stat.copyWith(
                medications: jsonEncode(newList),
              );

              // Update DB
              await IsarService().saveDailyHouseStats(updatedStat);
              
              if (ctx.mounted) {
                  Navigator.pop(ctx);
              }
              if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('تم التعديل بنجاح'),
                      backgroundColor: Colors.green,
                      duration: Duration(seconds: 1),
                    ),
                  );
              }
              _loadData();
              return;
            }
          }
        } catch (_) {}
      }
    }
  }

  Future<void> _deleteMedication(Map<String, dynamic> med) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('حذف الدواء'),
        content: Text('هل تريد حذف "${med['tradeName'] ?? med['name'] ?? med['activeIngredient']}"؟'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('إلغاء'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            child: const Text('حذف'),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    // Optimistic UI Update
    final statId = med['statId'];
    final originalIndex = med['originalIndex'] as int;
    final statIndex = _stats.indexWhere((s) => s.id == statId);

    if (statIndex != -1) {
      final stat = _stats[statIndex];
      if (stat.medications != null) {
        try {
          final json = jsonDecode(stat.medications!);
          if (json is List) {
            final List<dynamic> newList = List.from(json);
            if (originalIndex >= 0 && originalIndex < newList.length) {
              // Delete locally
              newList.removeAt(originalIndex);
              final updatedStat = stat.copyWith(
                medications: jsonEncode(newList),
              );

              setState(() {
                _stats[statIndex] = updatedStat;
              });

              // Update DB in background
              try {
                await IsarService().saveDailyHouseStats(updatedStat);
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('تم حذف الدواء بنجاح'),
                      backgroundColor: Colors.green,
                      duration: Duration(seconds: 1),
                    ),
                  );
                }
              } catch (e) {
                // Revert on error
                _loadData();
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('فشل الحذف - حدث خطأ'),
                      backgroundColor: Colors.red,
                    ),
                  );
                }
              }
              return;
            }
          }
        } catch (_) {}
      }
    }

    // Fallback
    await _loadData();
  }
}
