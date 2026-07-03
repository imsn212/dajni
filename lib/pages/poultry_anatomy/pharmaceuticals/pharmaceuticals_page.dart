import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'controllers/pharmaceuticals_controller.dart';
import 'widgets/pharmaceutical_card_widget.dart';

class PharmaceuticalsPage extends StatefulWidget {
  const PharmaceuticalsPage({super.key});

  @override
  State<PharmaceuticalsPage> createState() => _PharmaceuticalsPageState();
}

class _PharmaceuticalsPageState extends State<PharmaceuticalsPage> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    // تحميل البيانات عند فتح الصفحة
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<PharmaceuticalsController>().loadPharmaceuticals();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FD),
      appBar: AppBar(
        title: const Text(
          'أدوية الدواجن',
          style: TextStyle(
            fontFamily: 'Cairo',
            fontWeight: FontWeight.bold,
            fontSize: 22,
            color: Colors.white,
          ),
        ),
        centerTitle: true,
        flexibleSpace: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Colors.indigo.shade600,
                Colors.purple.shade600,
              ],
            ),
          ),
        ),
        elevation: 4,
        automaticallyImplyLeading: false,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.info_outline, color: Colors.white),
            onPressed: () => _showInfoDialog(context),
          ),
        ],
      ),
      body: Consumer<PharmaceuticalsController>(
        builder: (context, controller, child) {
          if (controller.isLoading) {
            return const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircularProgressIndicator(
                    color: Colors.purple,
                  ),
                  SizedBox(height: 16),
                  Text(
                    'جاري تحميل الأدوية...',
                    style: TextStyle(
                      fontFamily: 'Cairo',
                      fontSize: 16,
                    ),
                  ),
                ],
              ),
            );
          }

          if (controller.errorMessage != null) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(
                      Icons.error_outline,
                      size: 64,
                      color: Colors.red,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      controller.errorMessage!,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontFamily: 'Cairo',
                        fontSize: 16,
                        color: Colors.red,
                      ),
                    ),
                    const SizedBox(height: 24),
                    ElevatedButton.icon(
                      onPressed: () => controller.refresh(),
                      icon: const Icon(Icons.refresh),
                      label: const Text(
                        'إعادة المحاولة',
                        style: TextStyle(fontFamily: 'Cairo'),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.purple,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 24,
                          vertical: 12,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          }

          return Column(
            children: [
              // رأس الصفحة مع البحث والفلاتر
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      Colors.indigo.shade600,
                      Colors.purple.shade600,
                    ],
                  ),
                  borderRadius: const BorderRadius.only(
                    bottomLeft: Radius.circular(30),
                    bottomRight: Radius.circular(30),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.purple.shade600.withOpacity(0.3),
                      blurRadius: 10,
                      offset: const Offset(0, 5),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    // شريط البحث
                    Container(
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: TextField(
                        controller: _searchController,
                        onChanged: controller.searchPharmaceuticals,
                        decoration: InputDecoration(
                          hintText: 'ابحث عن دواء...',
                          hintStyle: TextStyle(
                            fontFamily: 'Cairo',
                            color: Colors.grey.shade600,
                          ),
                          prefixIcon: Icon(
                            Icons.search,
                            color: Colors.purple.shade600,
                          ),
                          suffixIcon: _searchController.text.isNotEmpty
                              ? IconButton(
                                  icon: const Icon(Icons.clear),
                                  onPressed: () {
                                    _searchController.clear();
                                    controller.searchPharmaceuticals('');
                                  },
                                )
                              : null,
                          border: InputBorder.none,
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 12,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    // فلتر الفئات
                    SizedBox(
                      height: 40,
                      child: ListView.builder(
                        scrollDirection: Axis.horizontal,
                        itemCount: controller.categories.length,
                        itemBuilder: (context, index) {
                          final category = controller.categories[index];
                          final isSelected = category == 'جميع الأدوية' 
                              ? controller.selectedCategory == null
                              : controller.selectedCategory == category;
                              
                          return Padding(
                            padding: const EdgeInsets.only(left: 8),
                            child: ChoiceChip(
                              label: Text(
                                category,
                                style: TextStyle(
                                  fontFamily: 'Cairo',
                                  fontSize: 13,
                                  color: isSelected 
                                      ? Colors.white 
                                      : Colors.indigo.shade700,
                                  fontWeight: isSelected 
                                      ? FontWeight.bold 
                                      : FontWeight.w600,
                                ),
                              ),
                              selected: isSelected,
                              onSelected: (_) {
                                controller.filterByCategory(category);
                              },
                              selectedColor: Colors.indigo.shade600,
                              backgroundColor: Colors.white.withOpacity(0.95),
                              side: BorderSide(
                                color: isSelected 
                                    ? Colors.indigo.shade600 
                                    : Colors.white.withOpacity(0.8),
                                width: 1.5,
                              ),
                              elevation: isSelected ? 3 : 0,
                              pressElevation: 5,
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),

              // إحصائيات
              if (controller.pharmaceuticals.isNotEmpty)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [Colors.indigo.shade50, Colors.purple.shade50],
                          ),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          'إجمالي الأدوية: ${controller.pharmaceuticals.length}',
                          style: TextStyle(
                            fontFamily: 'Cairo',
                            fontSize: 14,
                            color: Colors.indigo.shade700,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      if (controller.searchQuery.isNotEmpty || 
                          controller.selectedCategory != null)
                        TextButton.icon(
                          onPressed: () {
                            _searchController.clear();
                            controller.reset();
                          },
                          icon: Icon(Icons.clear, size: 18, color: Colors.indigo.shade600),
                          label: const Text(
                            'إلغاء الفلاتر',
                            style: TextStyle(
                              fontFamily: 'Cairo',
                              color: Colors.indigo,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),

              // قائمة الأدوية
              Expanded(
                child: controller.pharmaceuticals.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.medication_outlined,
                              size: 64,
                              color: Colors.grey.shade400,
                            ),
                            const SizedBox(height: 16),
                            Text(
                              'لا توجد أدوية متطابقة',
                              style: TextStyle(
                                fontFamily: 'Cairo',
                                fontSize: 16,
                                color: Colors.grey.shade600,
                              ),
                            ),
                          ],
                        ),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.all(16),
                        itemCount: controller.pharmaceuticals.length,
                        itemBuilder: (context, index) {
                          final pharmaceutical = controller.pharmaceuticals[index];
                          return PharmaceuticalCardWidget(
                            pharmaceutical: pharmaceutical,
                          );
                        },
                      ),
              ),
            ],
          );
        },
      ),
    );
  }

  void _showInfoDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Row(
          children: [
            Icon(Icons.info_outline, color: Colors.purple.shade600, size: 28),
            const SizedBox(width: 8),
            const Text(
              'معلومات الأدوية',
              style: TextStyle(
                fontFamily: 'Cairo',
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        content: const SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'هذه الصفحة تحتوي على جميع الأدوية المستخدمة في علاج أمراض الدواجن، مجمعة من جميع الأمراض المسجلة في النظام.',
                style: TextStyle(
                  fontFamily: 'Cairo',
                  fontSize: 14,
                ),
              ),
              SizedBox(height: 12),
              Text(
                'الميزات المتاحة:',
                style: TextStyle(
                  fontFamily: 'Cairo',
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                ),
              ),
              SizedBox(height: 8),
              Text(
                '• البحث عن دواء محدد\n• التصفية حسب فئة الدواء\n• عرض الأمراض التي يعالجها كل دواء\n• معلومات الجرعة وطريقة الإعطاء',
                style: TextStyle(
                  fontFamily: 'Cairo',
                  fontSize: 13,
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              'حسناً',
              style: TextStyle(
                fontFamily: 'Cairo',
                color: Colors.purple.shade600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
