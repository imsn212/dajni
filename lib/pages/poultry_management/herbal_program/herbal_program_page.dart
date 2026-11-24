import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

// استيراد صفحة تفاصيل العشبة
import 'herb_details_page.dart';

/// صفحة برنامج الأعشاب الرئيسية
/// تعرض قائمة الأعشاب المستخدمة في رعاية الدواجن مع البحث والتصنيف
class HerbalProgramPage extends StatefulWidget {
  const HerbalProgramPage({super.key});

  @override
  State<HerbalProgramPage> createState() => _HerbalProgramPageState();
}

class _HerbalProgramPageState extends State<HerbalProgramPage> {
  // قائمة الأعشاب الكاملة والمفلترة
  List<dynamic> _allHerbs = [];
  List<dynamic> _filteredHerbs = [];
  Map<String, dynamic> _categories = {};
  Map<String, dynamic> _guidelines = {};
  bool _isLoading = true;

  // البحث والتصفية
  String _searchQuery = '';
  String? _selectedCategory;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  /// تحميل بيانات الأعشاب من ملف JSON
  Future<void> _loadData() async {
    try {
      final jsonString = await rootBundle.loadString(
        'assets/herbal_data/herbs.json',
      );
      final data = json.decode(jsonString);
      setState(() {
        _allHerbs = data['herbs'] ?? [];
        _filteredHerbs = List.from(_allHerbs);
        _categories = data['categories'] ?? {};
        _guidelines = data['general_guidelines'] ?? {};
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
    }
  }

  /// تصفية الأعشاب حسب البحث والفئة
  void _filterHerbs() {
    setState(() {
      _filteredHerbs = _allHerbs.where((herb) {
        // فلترة البحث
        final matchesSearch =
            _searchQuery.isEmpty ||
            herb['name'].toString().contains(_searchQuery) ||
            herb['english_name'].toString().toLowerCase().contains(
              _searchQuery.toLowerCase(),
            ) ||
            herb['description'].toString().contains(_searchQuery);
        // فلترة الفئة
        final matchesCategory =
            _selectedCategory == null || herb['category'] == _selectedCategory;
        return matchesSearch && matchesCategory;
      }).toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        title: const Text(
          'برنامج الأعشاب',
          style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        backgroundColor: Colors.white,
        elevation: 0,
        leading: const BackButton(color: Colors.black),
        actions: [
          // زر الإرشادات العامة
          IconButton(
            icon: const Icon(LucideIcons.info, color: Color(0xFF2ECC71)),
            onPressed: () => _showGuidelinesDialog(),
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                // شريط البحث
                _buildSearchBar(),
                // شرائح الفئات
                _buildCategoryChips(),
                // عدد النتائج
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Row(
                    children: [
                      Icon(LucideIcons.leaf, size: 16, color: Colors.grey[500]),
                      const SizedBox(width: 6),
                      Text(
                        '${_filteredHerbs.length} عشبة',
                        style: TextStyle(fontSize: 13, color: Colors.grey[500]),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 8),
                // قائمة الأعشاب
                Expanded(
                  child: ListView.builder(
                    physics: const BouncingScrollPhysics(),
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: _filteredHerbs.length,
                    itemBuilder: (context, index) {
                      return _buildHerbCard(_filteredHerbs[index]);
                    },
                  ),
                ),
              ],
            ),
    );
  }

  /// شريط البحث
  Widget _buildSearchBar() {
    return Container(
      margin: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.08),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: TextField(
        decoration: InputDecoration(
          hintText: 'ابحث عن عشبة...',
          hintStyle: TextStyle(color: Colors.grey[400]),
          prefixIcon: Icon(LucideIcons.search, color: Colors.grey[400]),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 14,
          ),
        ),
        textAlign: TextAlign.right,
        onChanged: (value) {
          _searchQuery = value;
          _filterHerbs();
        },
      ),
    );
  }

  /// شرائح تصفية الفئات
  Widget _buildCategoryChips() {
    final uniqueCategories = _allHerbs
        .map((h) => h['category'].toString())
        .toSet()
        .toList();

    return Container(
      height: 42,
      margin: const EdgeInsets.only(bottom: 12),
      child: ListView(
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: 16),
        children: [
          // زر الكل
          Padding(
            padding: const EdgeInsets.only(left: 8),
            child: FilterChip(
              label: const Text('الكل', style: TextStyle(fontSize: 12)),
              selected: _selectedCategory == null,
              selectedColor: const Color(0xFF2ECC71).withOpacity(0.2),
              onSelected: (_) {
                _selectedCategory = null;
                _filterHerbs();
              },
            ),
          ),
          // شرائح الفئات
          ...uniqueCategories.map((cat) {
            final catInfo = _categories[cat];
            final colorHex = catInfo?['color'] ?? '#2ECC71';
            final color = Color(int.parse(colorHex.replaceFirst('#', '0xFF')));
            return Padding(
              padding: const EdgeInsets.only(left: 8),
              child: FilterChip(
                label: Text(cat, style: const TextStyle(fontSize: 11)),
                selected: _selectedCategory == cat,
                selectedColor: color.withOpacity(0.2),
                onSelected: (_) {
                  _selectedCategory = _selectedCategory == cat ? null : cat;
                  _filterHerbs();
                },
              ),
            );
          }),
        ],
      ),
    );
  }

  /// بطاقة عشبة واحدة
  Widget _buildHerbCard(Map<String, dynamic> herb) {
    final category = herb['category'] ?? '';
    final catInfo = _categories[category];
    final colorHex = catInfo?['color'] ?? '#2ECC71';
    final color = Color(int.parse(colorHex.replaceFirst('#', '0xFF')));

    return GestureDetector(
      onTap: () {
        // الانتقال لصفحة تفاصيل العشبة
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => HerbDetailsPage(herb: herb, categoryColor: color),
          ),
        );
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: color.withOpacity(0.08),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          children: [
            // إيموجي العشبة
            Container(
              width: 50,
              height: 50,
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Center(
                child: Text(
                  herb['image_emoji'] ?? '🌿',
                  style: const TextStyle(fontSize: 26),
                ),
              ),
            ),
            const SizedBox(width: 14),
            // معلومات العشبة
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    herb['name'] ?? '',
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF2C3E50),
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    herb['english_name'] ?? '',
                    style: const TextStyle(
                      fontSize: 11,
                      color: Color(0xFF95A5A6),
                    ),
                  ),
                  const SizedBox(height: 6),
                  // تصنيف العشبة
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: color.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      category,
                      style: TextStyle(
                        fontSize: 10,
                        color: color,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            // سهم التفاصيل
            Icon(Icons.arrow_forward_ios, color: Colors.grey[400], size: 16),
          ],
        ),
      ),
    );
  }

  /// حوار الإرشادات العامة
  void _showGuidelinesDialog() {
    final tips = _guidelines['tips'] as List<dynamic>? ?? [];
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Row(
          children: [
            Icon(
              LucideIcons.bookOpen,
              color: const Color(0xFF2ECC71),
              size: 22,
            ),
            const SizedBox(width: 8),
            const Text(
              'إرشادات عامة',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
          ],
        ),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: tips
                .map(
                  (tip) => Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('✅ ', style: TextStyle(fontSize: 13)),
                        Expanded(
                          child: Text(
                            tip.toString(),
                            style: const TextStyle(
                              fontSize: 13,
                              color: Color(0xFF7F8C8D),
                              height: 1.4,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                )
                .toList(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('حسنًا'),
          ),
        ],
      ),
    );
  }
}
