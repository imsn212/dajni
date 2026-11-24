import 'dart:convert';
import 'package:isar/isar.dart';
import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'dart:io';
import '../../../../isar_database/cycles/models/disease.dart';
import '../../../../isar_database/cycles/models/cycle.dart';
import 'package:dajn/isar_database/isar_service.dart';

class DiseasesTab extends StatefulWidget {
  final Cycle cycle;
  final int numberOfHouses;

  const DiseasesTab({
    super.key,
    required this.cycle,
    required this.numberOfHouses,
  });

  @override
  State<DiseasesTab> createState() => _DiseasesTabState();
}

class _DiseasesTabState extends State<DiseasesTab> {
  // التصفية
  String? _selectedCategory;
  String _searchQuery = '';
  final TextEditingController _searchController = TextEditingController();

  // قائمة تصنيفات الأمراض
  final List<String> _categories = [
    'امراض فيروسيه',
    'امراض بكتيريه',
    'امراض نقص مناعه',
    'امراض نقص فيتامينات',
    'امراض سوء التغذيه',
    'امراض سوء رعايه',
    'امراض متوارثه',
    'أخرى',
  ];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.numberOfHouses == 0) {
      return const Center(
        child: Text(
          'يرجى إضافة عنابر أولاً من التبويب العام',
          style: TextStyle(fontSize: 16, color: Colors.grey),
        ),
      );
    }

    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showAddDiseaseDialog(),
        label: const Text('إضافة مرض'),
        icon: const Icon(Icons.add),
        backgroundColor: Colors.red[400],
      ),
      body: Column(
        children: [
          // شريط التصفية بالتصنيفات
          _buildCategoryFilters(),

          // شريط البحث
          _buildSearchBar(),

          // قائمة الأمراض
          Expanded(child: _buildDiseasesList()),
        ],
      ),
    );
  }

  /// شريط فلاتر التصنيفات
  Widget _buildCategoryFilters() {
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
            'تصفية حسب نوع المرض:',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: Colors.grey,
            ),
          ),
          const SizedBox(height: 8),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                // زر "الكل"
                Padding(
                  padding: const EdgeInsets.only(left: 8),
                  child: FilterChip(
                    label: const Text('الكل'),
                    selected: _selectedCategory == null,
                    onSelected: (_) => setState(() => _selectedCategory = null),
                    selectedColor: Colors.red[100],
                    checkmarkColor: Colors.red[800],
                    labelStyle: TextStyle(
                      color: _selectedCategory == null
                          ? Colors.red[900]
                          : Colors.black87,
                      fontWeight: _selectedCategory == null
                          ? FontWeight.bold
                          : FontWeight.normal,
                    ),
                  ),
                ),
                // باقي التصنيفات
                ..._categories.map((cat) {
                  return Padding(
                    padding: const EdgeInsets.only(left: 8),
                    child: FilterChip(
                      label: Text(cat),
                      selected: _selectedCategory == cat,
                      onSelected: (selected) {
                        setState(() {
                          _selectedCategory = selected ? cat : null;
                        });
                      },
                      selectedColor: Colors.red[100],
                      backgroundColor: Colors.grey[50],
                      checkmarkColor: Colors.red[800],
                      labelStyle: TextStyle(
                        color: _selectedCategory == cat
                            ? Colors.red[900]
                            : Colors.black87,
                        fontWeight: _selectedCategory == cat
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

  Widget _buildSearchBar() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      color: Colors.white,
      child: TextField(
        controller: _searchController,
        onChanged: (value) => setState(() => _searchQuery = value),
        decoration: InputDecoration(
          hintText: 'بحث باسم المرض...',
          prefixIcon: const Icon(
            LucideIcons.search,
            size: 20,
            color: Colors.grey,
          ),
          suffixIcon: _searchQuery.isNotEmpty
              ? IconButton(
                  icon: const Icon(Icons.clear, size: 18),
                  onPressed: () {
                    _searchController.clear();
                    setState(() => _searchQuery = '');
                  },
                )
              : null,
          filled: true,
          fillColor: Colors.grey[100],
          contentPadding: const EdgeInsets.symmetric(horizontal: 16),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(30),
            borderSide: BorderSide.none,
          ),
        ),
      ),
    );
  }

  Widget _buildDiseasesList() {
    return FutureBuilder<List<Disease>>(
      future: IsarService().getDiseasesForCycle(widget.cycle.id),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        var diseases = snapshot.data ?? [];

        // تصفية حسب الفئة
        if (_selectedCategory != null) {
          diseases = diseases
              .where((d) => d.category == _selectedCategory)
              .toList();
        }

        // تصفية البحث
        if (_searchQuery.isNotEmpty) {
          diseases = diseases.where((d) {
            return d.name.toLowerCase().contains(_searchQuery.toLowerCase());
          }).toList();
        }

        // ترتيب الأحدث
        // (Isar IDs are auto-increment, so higher ID = newer)
        diseases.sort((a, b) => b.id.compareTo(a.id));

        if (diseases.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(LucideIcons.heartPulse, size: 64, color: Colors.grey[300]),
                const SizedBox(height: 16),
                Text(
                  _selectedCategory == null
                      ? 'لا توجد أمراض مسجلة'
                      : 'لا توجد أمراض في قسم "$_selectedCategory"',
                  style: TextStyle(fontSize: 16, color: Colors.grey[500]),
                ),
              ],
            ),
          );
        }

        return ListView.separated(
          padding: const EdgeInsets.all(16),
          itemCount: diseases.length,
          separatorBuilder: (_, _) => const SizedBox(height: 16),
          itemBuilder: (context, index) {
            return _buildDiseaseCard(diseases[index], index);
          },
        );
      },
    );
  }

  Widget _buildDiseaseCard(Disease disease, int index) {
    final responseColors = {
      'success': Colors.green,
      'medium': Colors.orange,
      'failed': Colors.red,
    };
    final responseLabels = {
      'success': 'نجح العلاج',
      'medium': 'استجابة متوسطة',
      'failed': 'فشل العلاج',
    };

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
        border: Border.all(color: Colors.red.withOpacity(0.1)),
      ),
      child: InkWell(
        onTap: () => _showDiseaseDetailsDialog(disease), // Opens viewing dialog
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header: House & Category
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.blue[50],
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: Colors.blue[100]!),
                    ),
                    child: Text(
                      'عنبر ${disease.houseNumber}',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: Colors.blue[800],
                      ),
                    ),
                  ),
                  if (disease.category != null)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.red[50],
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: Colors.red[100]!),
                      ),
                      child: Text(
                        disease.category!,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: Colors.red[800],
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 12),

              // Name and Age
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: Colors.red[50],
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      LucideIcons.bug,
                      color: Colors.red[700],
                      size: 24,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          disease.name,
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Colors.black87,
                          ),
                        ),
                        Text(
                          'عمر الإصابة: ${disease.infectionAge ?? '?'} يوم',
                          style: TextStyle(
                            fontSize: 13,
                            color: Colors.grey[600],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),

              const Divider(height: 24),

              // Details Grid
              Wrap(
                spacing: 16,
                runSpacing: 8,
                children: [
                  if (disease.treatment != null &&
                      disease.treatment!.isNotEmpty)
                    _detailChip(
                      LucideIcons.pill,
                      'العلاج: ${disease.treatment}',
                    ),
                  if (disease.treatmentDays != null)
                    _detailChip(
                      LucideIcons.clock,
                      'المدة: ${disease.treatmentDays} يوم',
                    ),
                  if (disease.response != null)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: responseColors[disease.response]?.withOpacity(
                          0.1,
                        ),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color:
                              responseColors[disease.response]?.withOpacity(
                                0.3,
                              ) ??
                              Colors.transparent,
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            LucideIcons.activity,
                            size: 14,
                            color: responseColors[disease.response],
                          ),
                          const SizedBox(width: 4),
                          Text(
                            responseLabels[disease.response] ?? '',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              color: responseColors[disease.response],
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),

              if (disease.description != null &&
                  disease.description!.isNotEmpty) ...[
                const SizedBox(height: 12),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: Colors.grey[50],
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    disease.description!,
                    style: TextStyle(fontSize: 13, color: Colors.grey[800]),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],

              if (disease.imagePath != null &&
                  disease.imagePath!.isNotEmpty) ...[
                const SizedBox(height: 12),
                Row(
                  children: [
                    Icon(Icons.image, size: 16, color: Colors.grey[500]),
                    const SizedBox(width: 4),
                    Text(
                      'يوجد مرفقات صور',
                      style: TextStyle(fontSize: 12, color: Colors.grey[500]),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _detailChip(IconData icon, String label) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 14, color: Colors.grey[500]),
        const SizedBox(width: 4),
        Text(label, style: TextStyle(fontSize: 13, color: Colors.grey[700])),
      ],
    );
  }

  void _showDiseaseDetailsDialog(Disease disease) {
    showDialog(
      context: context,
      builder: (ctx) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Header
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                color: Colors.red[50],
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(20),
                  topRight: Radius.circular(20),
                ),
              ),
              child: Row(
                children: [
                  Icon(
                    LucideIcons.stethoscope,
                    color: Colors.red[800],
                    size: 20,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      disease.name,
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.red[900],
                      ),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close, color: Colors.red),
                    onPressed: () => Navigator.pop(ctx),
                  ),
                ],
              ),
            ),

            // Body
            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Info Row (House, Age, Category)
                    Row(
                      children: [
                        _buildInfoBadge(
                          LucideIcons.home,
                          'عنبر ${disease.houseNumber}',
                          Colors.blue,
                        ),
                        const SizedBox(width: 8),
                        if (disease.category != null)
                          _buildInfoBadge(
                            LucideIcons.tag,
                            disease.category!,
                            Colors.purple,
                          ),
                        const SizedBox(width: 8),
                        _buildInfoBadge(
                          LucideIcons.calendar,
                          '${disease.infectionAge ?? "?"} يوم',
                          Colors.orange,
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),

                    // Description
                    if (disease.description != null &&
                        disease.description!.isNotEmpty) ...[
                      const Text(
                        'الأعراض / الملاحظات:',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: Colors.grey,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.grey[50],
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: Colors.grey[200]!),
                        ),
                        child: Text(
                          disease.description!,
                          style: const TextStyle(height: 1.5),
                        ),
                      ),
                      const SizedBox(height: 16),
                    ],

                    // Treatment
                    if (disease.treatment != null &&
                        disease.treatment!.isNotEmpty) ...[
                      const Text(
                        'العلاج:',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: Colors.grey,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          Icon(
                            LucideIcons.pill,
                            size: 16,
                            color: Colors.red[400],
                          ),
                          const SizedBox(width: 8),
                          Text(
                            disease.treatment!,
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                      if (disease.treatmentDays != null)
                        Padding(
                          padding: const EdgeInsets.only(top: 4, right: 24),
                          child: Text(
                            'لمدة ${disease.treatmentDays} يوم',
                            style: TextStyle(
                              color: Colors.grey[600],
                              fontSize: 12,
                            ),
                          ),
                        ),
                      const SizedBox(height: 16),
                    ],

                    // Response
                    if (disease.response != null) ...[
                      const Divider(),
                      Row(
                        children: [
                          const Text(
                            'النتيجة: ',
                            style: TextStyle(fontWeight: FontWeight.bold),
                          ),
                          const Spacer(),
                          _buildResponseBadge(disease.response!),
                        ],
                      ),
                    ],

                    // Images
                    if (disease.imagePath != null &&
                        disease.imagePath!.isNotEmpty) ...[
                      const Divider(height: 32),
                      const Text(
                        'المرفقات:',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: Colors.grey,
                        ),
                      ),
                      const SizedBox(height: 8),
                      _buildImagesList(disease.imagePath!),
                    ],
                  ],
                ),
              ),
            ),

            // Footer Actions
            Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () {
                        Navigator.pop(ctx);
                        _showAddDiseaseDialog(disease: disease);
                      },
                      icon: const Icon(Icons.edit, size: 18),
                      label: const Text('تعديل'),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoBadge(IconData icon, String text, MaterialColor color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color[50],
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color[100]!),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: color[700]),
          const SizedBox(width: 4),
          Text(
            text,
            style: TextStyle(
              fontSize: 11,
              color: color[800],
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildResponseBadge(String response) {
    Color color;
    String text;
    switch (response) {
      case 'success':
        color = Colors.green;
        text = 'نجح العلاج ✅';
        break;
      case 'medium':
        color = Colors.orange;
        text = 'تحسن جزئي ⚠️';
        break;
      case 'failed':
        color = Colors.red;
        text = 'فشل العلاج ❌';
        break;
      default:
        color = Colors.grey;
        text = response;
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        text,
        style: TextStyle(color: color, fontWeight: FontWeight.bold),
      ),
    );
  }

  Widget _buildImagesList(String jsonPath) {
    List<String> paths = [];
    try {
      final decoded = jsonDecode(jsonPath);
      if (decoded is List) paths = List<String>.from(decoded);
    } catch (e) {
      paths = [jsonPath];
    }

    return SizedBox(
      height: 80,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: paths.length,
        separatorBuilder: (_, _) => const SizedBox(width: 8),
        itemBuilder: (_, i) => GestureDetector(
          onTap: () => showDialog(
            context: context,
            builder: (_) => Dialog(child: Image.file(File(paths[i]))),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: Image.file(
              File(paths[i]),
              width: 80,
              height: 80,
              fit: BoxFit.cover,
            ),
          ),
        ),
      ),
    );
  }

  void _showAddDiseaseDialog({Disease? disease}) {
    final nameController = TextEditingController(text: disease?.name);
    final ageController = TextEditingController(
      text: disease?.infectionAge?.toString() ?? '',
    );
    final descController = TextEditingController(text: disease?.description);
    final treatmentController = TextEditingController(text: disease?.treatment);
    final daysController = TextEditingController(
      text: disease?.treatmentDays?.toString() ?? '',
    );
    final notesController = TextEditingController(text: disease?.notes);

    String? selectedResponse = disease?.response;
    String selectedCategory = disease?.category ?? _categories[0];
    int selectedHouse = disease?.houseNumber ?? 1;

    // Parse images
    List<String> imagePaths = [];
    if (disease?.imagePath != null && disease!.imagePath!.isNotEmpty) {
      try {
        final decoded = jsonDecode(disease.imagePath!);
        if (decoded is List) imagePaths = List<String>.from(decoded);
      } catch (e) {
        imagePaths = [disease.imagePath!];
      }
    }

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          title: Row(
            children: [
              Icon(LucideIcons.stethoscope, color: Colors.red[400]),
              const SizedBox(width: 8),
              Text(disease == null ? 'إضافة مرض جديد' : 'تعديل مرض'),
            ],
          ),
          content: SizedBox(
            width: double.maxFinite,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // 1. House Selection
                  DropdownButtonFormField<int>(
                    value: selectedHouse,
                    decoration: InputDecoration(
                      labelText: 'العنبر',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      prefixIcon: const Icon(LucideIcons.home),
                    ),
                    items: List.generate(
                      widget.numberOfHouses,
                      (i) => DropdownMenuItem(
                        value: i + 1,
                        child: Text('عنبر ${i + 1}'),
                      ),
                    ),
                    onChanged: (val) =>
                        setDialogState(() => selectedHouse = val!),
                  ),
                  const SizedBox(height: 16),

                  // 3. Basic Info (Category removed from here)
                  TextField(
                    controller: nameController,
                    decoration: InputDecoration(
                      labelText: 'اسم المرض *',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      prefixIcon: const Icon(LucideIcons.tag),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: ageController,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      labelText: 'عمر الطيور (يوم) *',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      prefixIcon: const Icon(LucideIcons.calendar),
                    ),
                  ),
                  const SizedBox(height: 12),

                  // 4. Details
                  TextField(
                    controller: descController,
                    maxLines: 2,
                    decoration: InputDecoration(
                      labelText: 'الأعراض والملاحظات',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      prefixIcon: const Icon(LucideIcons.activity),
                    ),
                  ),
                  const SizedBox(height: 12),

                  // 5. Treatment
                  TextField(
                    controller: treatmentController,
                    decoration: InputDecoration(
                      labelText: 'العلاج المستخدم',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      prefixIcon: const Icon(LucideIcons.pill),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: daysController,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      labelText: 'مدة العلاج (يوم)',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      prefixIcon: const Icon(LucideIcons.clock),
                    ),
                  ),
                  const SizedBox(height: 12),

                  // 6. Response
                  DropdownButtonFormField<String>(
                    value: selectedResponse,
                    decoration: InputDecoration(
                      labelText: 'الاستجابة للعلاج',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      prefixIcon: const Icon(LucideIcons.barChart2),
                    ),
                    items: const [
                      DropdownMenuItem(value: 'success', child: Text('نجح ✅')),
                      DropdownMenuItem(
                        value: 'medium',
                        child: Text('متوسط ⚠️'),
                      ),
                      DropdownMenuItem(value: 'failed', child: Text('فشل ❌')),
                    ],
                    onChanged: (val) =>
                        setDialogState(() => selectedResponse = val),
                  ),
                  const SizedBox(height: 16),

                  const SizedBox(height: 16),

                  // Category Selection (Moved to bottom)
                  const Text(
                    'نوع المرض:',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: _categories.map((cat) {
                      final isSelected = selectedCategory == cat;
                      return ChoiceChip(
                        label: Text(cat),
                        selected: isSelected,
                        onSelected: (selected) {
                          if (selected) {
                            setDialogState(() => selectedCategory = cat);
                          }
                        },
                        selectedColor: Colors.red[100],
                        labelStyle: TextStyle(
                          color: isSelected ? Colors.red[900] : Colors.black87,
                          fontWeight: isSelected
                              ? FontWeight.bold
                              : FontWeight.normal,
                        ),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 16),

                  // 7. Images
                  Row(
                    children: [
                      OutlinedButton.icon(
                        onPressed: () async {
                          final picker = ImagePicker();
                          final images = await picker.pickMultiImage();
                          if (images.isNotEmpty) {
                            setDialogState(
                              () =>
                                  imagePaths.addAll(images.map((e) => e.path)),
                            );
                          }
                        },
                        icon: const Icon(Icons.add_a_photo),
                        label: const Text('إضافة صور'),
                      ),
                    ],
                  ),
                  if (imagePaths.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    SizedBox(
                      height: 70,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        itemCount: imagePaths.length,
                        separatorBuilder: (_, _) => const SizedBox(width: 8),
                        itemBuilder: (_, idx) => Stack(
                          children: [
                            ClipRRect(
                              borderRadius: BorderRadius.circular(8),
                              child: Image.file(
                                File(imagePaths[idx]),
                                width: 70,
                                height: 70,
                                fit: BoxFit.cover,
                              ),
                            ),
                            Positioned(
                              top: 0,
                              right: 0,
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
                                    size: 12,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
          actions: [
            if (disease != null)
              TextButton(
                onPressed: () async {
                  final confirm = await showDialog<bool>(
                    context: context,
                    builder: (c) => AlertDialog(
                      title: const Text('حذف'),
                      content: const Text('هل أنت متأكد من الحذف؟'),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.pop(c, false),
                          child: const Text('إلغاء'),
                        ),
                        ElevatedButton(
                          onPressed: () => Navigator.pop(c, true),
                          child: const Text('حذف'),
                        ),
                      ],
                    ),
                  );
                  if (confirm == true) {
                    await IsarService().deleteDisease(disease.id);
                    if (ctx.mounted) Navigator.pop(ctx);
                    setState(() {});
                  }
                },
                child: const Text('حذف', style: TextStyle(color: Colors.red)),
              ),
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('إلغاء'),
            ),
            ElevatedButton(
              onPressed: () async {
                if (nameController.text.isEmpty || ageController.text.isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('يرجى إدخال الاسم والعمر')),
                  );
                  return;
                }

                // Create Object
                final newDisease = Disease(
                  id:
                      disease?.id ??
                      Isar.autoIncrement, // Preserve ID if editing
                  name: nameController.text,
                  houseNumber: selectedHouse,
                  category: selectedCategory, // Save Category
                  infectionAge: int.tryParse(ageController.text),
                  description: descController.text.isNotEmpty
                      ? descController.text
                      : null,
                  treatment: treatmentController.text.isNotEmpty
                      ? treatmentController.text
                      : null,
                  treatmentDays: int.tryParse(daysController.text),
                  response: selectedResponse,
                  notes: notesController.text.isNotEmpty
                      ? notesController.text
                      : null,
                  imagePath: imagePaths.isNotEmpty
                      ? jsonEncode(imagePaths)
                      : null,
                );

                // Save
                // Use saveDiseaseWithLinking if it's new, or just saveDisease if updating?
                // saveDiseaseWithLinking ensures CycleDay exists.
                await IsarService().saveDiseaseWithLinking(
                  newDisease,
                  widget.cycle.id,
                );

                if (ctx.mounted) Navigator.pop(ctx);
                setState(() {});
              },
              style: ElevatedButton.styleFrom(backgroundColor: Colors.red[400]),
              child: const Text('حفظ'),
            ),
          ],
        ),
      ),
    );
  }
}
