import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../models/feed_item.dart';
import '../controllers/feeding_controller.dart';
import 'feed_calculator_widget.dart';
import '../../herbal_program/herbal_program_page.dart';

class FeedingProgramPage extends StatefulWidget {
  const FeedingProgramPage({super.key});

  @override
  State<FeedingProgramPage> createState() => _FeedingProgramPageState();
}

class _FeedingProgramPageState extends State<FeedingProgramPage> {
  final FeedingController _controller = FeedingController();
  final TextEditingController _searchController = TextEditingController();

  // الفئة الافتراضية هي جدول التغذية
  String _selectedCategory = 'جدول التغذية';
  bool _isLoading = true;
  List<FeedItem> _filteredItems = [];

  // الفئات الثابتة حسب طلب المستخدم
  final List<String> _categories = [
    'جدول التغذية',
    'أنواع العلف',
    'الأحماض الأمينية',
    'الفيتامينات',
    'الأعشاب 🌿',
  ];

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    await _controller.loadData();
    _filterItems();
    setState(() {
      _isLoading = false;
    });
  }

  void _filterItems() {
    // إذا كان المختار هو الجدول أو الأعشاب، لا نحتاج لفلترة العناصر
    if (_selectedCategory == 'جدول التغذية' || _selectedCategory == 'الأعشاب 🌿') return;

    setState(() {
      _filteredItems = _controller.filter(
        _searchController.text,
        _selectedCategory,
      );
    });
  }

  void _showCalculator() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom,
        ),
        child: FeedCalculatorWidget(controller: _controller),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        title: const Text(
          'برنامج التغذية',
          style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        backgroundColor: Colors.white,
        elevation: 0,
        leading: const BackButton(color: Colors.black),
      ),
      body: _isLoading
          ? const Center(
              child: CircularProgressIndicator(color: Color(0xFFF39C12)),
            )
          : Column(
              children: [
                // شريط البحث (يظهر فقط إذا لم نكن في وضع الجدول أو الأعشاب)
                if (_selectedCategory != 'جدول التغذية' && _selectedCategory != 'الأعشاب 🌿')
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: TextField(
                      controller: _searchController,
                      onChanged: (val) => _filterItems(),
                      decoration: InputDecoration(
                        hintText: 'ابحث عن نوع علف، فيتامين، أو حمض أميني...',
                        prefixIcon: const Icon(
                          LucideIcons.search,
                          color: Colors.grey,
                        ),
                        filled: true,
                        fillColor: Colors.white,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide.none,
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),
                  ),

                // تصنيفات (فلاتر)
                Container(
                  height: 40,
                  margin: EdgeInsets.symmetric(
                    vertical: _selectedCategory == 'جدول التغذية' ? 16 : 0,
                  ),
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: _categories.length,
                    itemBuilder: (context, index) {
                      return _buildCategoryChip(_categories[index]);
                    },
                  ),
                ),

                const SizedBox(height: 16),

                // المحتوى
                Expanded(
                  child: _selectedCategory == 'جدول التغذية'
                      ? _buildScheduleView()
                      : _selectedCategory == 'الأعشاب 🌿'
                          ? _buildHerbsShortcut()
                          : _buildItemsList(),
                ),
              ],
            ),
    );
  }

  Widget _buildCategoryChip(String label) {
    final isSelected = _selectedCategory == label;
    return Padding(
      padding: const EdgeInsets.only(left: 8),
      child: ChoiceChip(
        label: Text(label),
        selected: isSelected,
        onSelected: (selected) {
          if (selected) {
            setState(() {
              _selectedCategory = label;
              _filterItems();
            });
          }
        },
        selectedColor: const Color(0xFFF39C12),
        labelStyle: TextStyle(
          color: isSelected ? Colors.white : Colors.black87,
          fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
        ),
        backgroundColor: Colors.white,
        side: BorderSide(color: Colors.grey.shade200),
      ),
    );
  }

  /// عرض واجهة الأعشاب — بطاقة تحويلية تفتح صفحة الأعشاب الكاملة
  Widget _buildHerbsShortcut() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 80, height: 80,
              decoration: BoxDecoration(
                color: const Color(0xFFA18CD1).withOpacity(0.15),
                shape: BoxShape.circle,
              ),
              child: const Center(child: Text('🌿', style: TextStyle(fontSize: 40))),
            ),
            const SizedBox(height: 20),
            const Text('برنامج الأعشاب الطبيعية',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF2C3E50))),
            const SizedBox(height: 8),
            const Text(
              'تصفح مكتبة الأعشاب الطبيعية المفيدة للدواجن مع الجرعات والفوائد والتحذيرات',
              style: TextStyle(fontSize: 14, color: Color(0xFF7F8C8D)),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const HerbalProgramPage()),
              ),
              icon: const Icon(LucideIcons.leaf, size: 18),
              label: const Text('فتح برنامج الأعشاب'),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFA18CD1),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 14),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                elevation: 0,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // عرض قائمة العناصر
  Widget _buildItemsList() {
    if (_filteredItems.isEmpty) {
      return _buildEmptyState();
    }
    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: _filteredItems.length,
      separatorBuilder: (context, index) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        return _buildFeedItemCard(_filteredItems[index]);
      },
    );
  }

  // عرض جدول التغذية والحاسبة
  Widget _buildScheduleView() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          // زر الحاسبة الكبير
          GestureDetector(
            onTap: _showCalculator,
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFFF39C12), Color(0xFFFFB74D)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFFF39C12).withOpacity(0.3),
                    blurRadius: 10,
                    offset: const Offset(0, 5),
                  ),
                ],
              ),
              child: const Row(
                children: [
                  Icon(LucideIcons.calculator, color: Colors.white, size: 32),
                  SizedBox(width: 16),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'حاسبة استهلاك العلف',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      SizedBox(height: 4),
                      Text(
                        'احسب الكمية المطلوبة بدقة',
                        style: TextStyle(color: Colors.white70, fontSize: 14),
                      ),
                    ],
                  ),
                  Spacer(),
                  Icon(Icons.arrow_forward_ios, color: Colors.white, size: 20),
                ],
              ),
            ),
          ),

          const SizedBox(height: 24),

          // جدول التغذية
          const Row(
            children: [
              Icon(LucideIcons.table, color: Color(0xFF2C3E50), size: 20),
              SizedBox(width: 8),
              Text(
                'جدول الاستهلاك اليومي',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF2C3E50),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // الجدول
          Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.grey.shade200),
              boxShadow: [
                BoxShadow(color: Colors.grey.withOpacity(0.05), blurRadius: 5),
              ],
            ),
            child: Column(
              children: [
                // رأس الجدول
                Container(
                  padding: const EdgeInsets.symmetric(
                    vertical: 12,
                    horizontal: 8,
                  ),
                  decoration: const BoxDecoration(
                    color: Color(0xFFF8F9FA),
                    borderRadius: BorderRadius.vertical(
                      top: Radius.circular(12),
                    ),
                  ),
                  child: const Row(
                    children: [
                      Expanded(
                        flex: 2,
                        child: Text(
                          'العمر',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 12,
                          ),
                        ),
                      ),
                      Expanded(
                        flex: 3,
                        child: Text(
                          'النوع',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 12,
                          ),
                        ),
                      ),
                      Expanded(
                        flex: 2,
                        child: Text(
                          'علف (جم)',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 12,
                          ),
                        ),
                      ),
                      Expanded(
                        flex: 2,
                        child: Text(
                          'ماء (مل)',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 12,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const Divider(height: 1),
                // الصفوف
                ..._controller.consumptionSchedule.map((row) {
                  return Container(
                    padding: const EdgeInsets.symmetric(
                      vertical: 12,
                      horizontal: 8,
                    ),
                    decoration: BoxDecoration(
                      border: Border(
                        bottom: BorderSide(color: Colors.grey.shade100),
                      ),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          flex: 2,
                          child: Text(
                            '${row['minAge']}-${row['maxAge']}',
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 12,
                            ),
                          ),
                        ),
                        Expanded(
                          flex: 3,
                          child: Text(
                            row['type'] ?? '',
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontSize: 11,
                              color: Color(0xFF7F8C8D),
                            ),
                          ),
                        ),
                        Expanded(
                          flex: 2,
                          child: Text(
                            '${row['minFeed']}-${row['maxFeed']}',
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              color: Color(0xFFE67E22),
                              fontWeight: FontWeight.bold,
                              fontSize: 12,
                            ),
                          ),
                        ),
                        Expanded(
                          flex: 2,
                          child: Text(
                            row['water'] ?? '',
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              color: Color(0xFF3498DB),
                              fontSize: 12,
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                }),
              ],
            ),
          ),
          const SizedBox(height: 30),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(LucideIcons.wheat, size: 64, color: Colors.grey.shade300),
          const SizedBox(height: 16),
          Text(
            'لا توجد نتائج مطابقة',
            style: TextStyle(color: Colors.grey.shade500),
          ),
        ],
      ),
    );
  }

  Widget _buildFeedItemCard(FeedItem item) {
    final categoryColor = _getCategoryColor(item.category);

    return GestureDetector(
      onTap: () => _showItemDetails(item),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: IntrinsicHeight(
          child: Row(
            children: [
              Container(
                width: 6,
                decoration: BoxDecoration(
                  color: categoryColor,
                  borderRadius: const BorderRadius.only(
                    topRight: Radius.circular(16),
                    bottomRight: Radius.circular(16),
                  ),
                ),
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: categoryColor.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              item.imageEmoji,
                              style: const TextStyle(fontSize: 20),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  item.name,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 16,
                                  ),
                                ),
                                if (item.englishName.isNotEmpty)
                                  Text(
                                    item.englishName,
                                    style: TextStyle(
                                      color: Colors.grey.shade500,
                                      fontSize: 12,
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Text(
                        item.description,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: Colors.grey.shade700,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Color _getCategoryColor(String category) {
    switch (category) {
      case 'أنواع العلف':
        return const Color(0xFFF39C12);
      case 'مكونات العلف':
        return const Color(0xFFE67E22);
      case 'الأحماض الأمينية':
        return const Color(0xFF9B59B6);
      case 'الفيتامينات':
        return const Color(0xFF2ECC71);
      default:
        return Colors.grey;
    }
  }

  void _showItemDetails(FeedItem item) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        height: MediaQuery.of(context).size.height * 0.7,
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: Column(
          children: [
            Center(
              child: Container(
                margin: const EdgeInsets.only(top: 12),
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey.shade300,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),

            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(24),
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: _getCategoryColor(
                            item.category,
                          ).withOpacity(0.1),
                          shape: BoxShape.circle,
                        ),
                        child: Text(
                          item.imageEmoji,
                          style: const TextStyle(fontSize: 32),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              item.name,
                              style: const TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Text(
                              item.category,
                              style: TextStyle(
                                color: _getCategoryColor(item.category),
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),

                  const Divider(height: 40),

                  _buildDetailSection('الوصف', item.description),

                  if (item.extraData.containsKey('protein_percentage'))
                    _buildDetailSection(
                      'نسبة البروتين',
                      item.extraData['protein_percentage'],
                    ),

                  if (item.extraData.containsKey('energy'))
                    _buildDetailSection('الطاقة', item.extraData['energy']),

                  if (item.extraData.containsKey('age_range'))
                    _buildDetailSection(
                      'العمر المناسب',
                      item.extraData['age_range'],
                    ),

                  if (item.extraData.containsKey('sources'))
                    _buildSourcesSection(item.extraData['sources']),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailSection(String title, String content) {
    if (content.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(bottom: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Color(0xFF2C3E50),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            content,
            style: const TextStyle(
              fontSize: 14,
              color: Color(0xFF7F8C8D),
              height: 1.6,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSourcesSection(List<dynamic> sources) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'المصادر الغذائية',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: Color(0xFF2C3E50),
          ),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: sources
              .map(
                (source) => Chip(
                  label: Text(source.toString()),
                  backgroundColor: const Color(0xFFF8F9FA),
                  side: BorderSide(color: Colors.grey.shade300),
                ),
              )
              .toList(),
        ),
      ],
    );
  }
}
