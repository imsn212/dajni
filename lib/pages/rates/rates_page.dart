// rates_page.dart — الصفحة الرئيسية للمعادلات والحسابات
// تصميم نظيف احترافي مع تبويبات وبحث

import 'package:flutter/material.dart';
import 'package:dajn/pages/rates/widgets/shared_calculator_widgets.dart';

// ─── بيانات كل حاسبة ───────────────────────────────────────────────
class _CalcItem {
  final String id;
  final String title;
  final String subtitle;
  final IconData icon;
  final String category;
  final String route;
  final int tabIndex;

  const _CalcItem({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.category,
    required this.route,
    required this.tabIndex,
  });
}

const List<_CalcItem> _allCalculators = [
  // ─── رعاية ──────────────────────────────────────────
  _CalcItem(id: 'feedwater', title: 'مياه وعلف',                    subtitle: 'تحليل ذكي: علف وماء وتهوية وأداء', icon: Icons.water_drop_rounded,          category: 'رعاية',   route: '/rates/husbandry', tabIndex: 0),
  _CalcItem(id: 'temp',     title: 'درجة الحرارة والرطوبة',         subtitle: 'النطاق المثالي حسب العمر',     icon: Icons.thermostat_rounded,          category: 'رعاية',   route: '/rates/husbandry', tabIndex: 1),
  _CalcItem(id: 'vaccine',  title: 'ماء التحصين',                   subtitle: 'حسب طريقة التحصين والعمر',    icon: Icons.vaccines_rounded,            category: 'رعاية',   route: '/rates/husbandry', tabIndex: 2),
  _CalcItem(id: 'lighting', title: 'برنامج الإضاءة',                subtitle: 'ساعات ولوكس حسب المرحلة',     icon: Icons.lightbulb_rounded,           category: 'رعاية',   route: '/rates/husbandry', tabIndex: 3),
  // ─── تهوية ──────────────────────────────────────────
  _CalcItem(id: 'ventdss',  title: 'التحليل الشامل للتهوية',       subtitle: 'تقييم ذكي: بيئة + مراوح + توصيات', icon: Icons.bar_chart_rounded,             category: 'تهوية',   route: '/rates/ventilation', tabIndex: 0),
  _CalcItem(id: 'cfm',      title: 'احتياجات التهوية',              subtitle: 'الأدنى والأقصى حسب الوزن والحرارة', icon: Icons.air_rounded,                 category: 'تهوية',   route: '/rates/ventilation', tabIndex: 1),
  _CalcItem(id: 'heating',  title: 'احتياج التدفئة (BTU)',           subtitle: 'قدرة التسخين للتحضين',        icon: Icons.local_fire_department_rounded, category: 'تهوية', route: '/rates/ventilation', tabIndex: 2),
  // ─── معدات ──────────────────────────────────────────
  _CalcItem(id: 'density',  title: 'كثافة التسكين',                 subtitle: 'طائر/م² وكجم/م²',             icon: Icons.grid_4x4_rounded,            category: 'معدات',   route: '/rates/equipment', tabIndex: 0),
  _CalcItem(id: 'feeders',  title: 'عدد العلافات والمساقي',         subtitle: 'حسب عدد الطيور والعمر',       icon: Icons.countertops_rounded,         category: 'معدات',   route: '/rates/equipment', tabIndex: 1),
  _CalcItem(id: 'pad',      title: 'خلايا التبريد (Cooling Pad)',   subtitle: 'المساحة المطلوبة للتبريد',    icon: Icons.ac_unit_rounded,             category: 'معدات',   route: '/rates/equipment', tabIndex: 2),
  _CalcItem(id: 'litter',   title: 'كمية الفرشة',                   subtitle: 'طن فرشة حسب المساحة',         icon: Icons.layers_rounded,              category: 'معدات',   route: '/rates/equipment', tabIndex: 3),
  // ─── تطهير ──────────────────────────────────────────
  _CalcItem(id: 'washwater', title: 'مياه الغسيل',                  subtitle: 'لتر حسب مساحة العنبر',        icon: Icons.water_rounded,               category: 'تطهير',   route: '/rates/disinfection', tabIndex: 0),
  _CalcItem(id: 'disinfect', title: 'محلول المطهر',                 subtitle: 'كمية ونسبة التخفيف',          icon: Icons.sanitizer_rounded,           category: 'تطهير',   route: '/rates/disinfection', tabIndex: 1),
  _CalcItem(id: 'chlorine',  title: 'تكلور خطوط المياه',            subtitle: 'ppm بمعادلة C1V1=C2V2',       icon: Icons.science_rounded,             category: 'تطهير',   route: '/rates/disinfection', tabIndex: 2),
  _CalcItem(id: 'downtime',  title: 'فترة الراحة الصحية',           subtitle: 'جدول التطهير الكامل',         icon: Icons.schedule_rounded,            category: 'تطهير',   route: '/rates/disinfection', tabIndex: 3),
  // ─── أداء ───────────────────────────────────────────
  _CalcItem(id: 'fcr',      title: 'FCR — معدل التحويل الغذائي',    subtitle: 'كفاءة استهلاك العلف',           icon: Icons.trending_down_rounded,      category: 'أداء',    route: '/rates/performance', tabIndex: 0),
  _CalcItem(id: 'epef',     title: 'EPEF — مؤشر الكفاءة الأوروبي',  subtitle: 'تقييم أداء الدورة بالكامل',    icon: Icons.bar_chart_rounded,           category: 'أداء',    route: '/rates/performance', tabIndex: 1),
  _CalcItem(id: 'adg',      title: 'ADG — معدل النمو اليومي',       subtitle: 'جرام/يوم لكل طائر',            icon: Icons.show_chart_rounded,          category: 'أداء',    route: '/rates/performance', tabIndex: 2),
  _CalcItem(id: 'mortality', title: 'نسبة النفوق والبقاء',          subtitle: 'متابعة الصحة العامة',          icon: Icons.monitor_heart_rounded,       category: 'أداء',    route: '/rates/performance', tabIndex: 3),
  // ─── اقتصاديات ──────────────────────────────────────
  _CalcItem(id: 'costkg',   title: 'تكلفة الكيلو لحم',             subtitle: 'تكلفة الإنتاج الكاملة',       icon: Icons.price_change_rounded,        category: 'اقتصاد',  route: '/rates/economics', tabIndex: 0),
  _CalcItem(id: 'profit',   title: 'هامش الربح والإيرادات',         subtitle: 'صافي الربح لكل طائر',         icon: Icons.attach_money_rounded,        category: 'اقتصاد',  route: '/rates/economics', tabIndex: 1),
  _CalcItem(id: 'roi',      title: 'العائد على الاستثمار (ROI)',     subtitle: 'نسبة العائد مقارنة بالتكلفة', icon: Icons.trending_up_rounded,         category: 'اقتصاد',  route: '/rates/economics', tabIndex: 2),
  _CalcItem(id: 'breakeven', title: 'نقطة التعادل',                 subtitle: 'الوزن وسعر البيع للتعادل',    icon: Icons.balance_rounded,             category: 'اقتصاد',  route: '/rates/economics', tabIndex: 3), // Actually Breakeven is tab 2 in economics page
  // ─── إنتاج البيض ─────────────────────────────────────
  _CalcItem(id: 'hdep',     title: 'نسبة الإنتاج (HDEP)',           subtitle: 'Hen-Day Egg Production %',    icon: Icons.egg_rounded,                 category: 'بيض',     route: '/rates/egg_production', tabIndex: 0),
  _CalcItem(id: 'eggmass',  title: 'كتلة البيض (Egg Mass)',         subtitle: 'جرام/دجاجة/يوم',              icon: Icons.category_rounded,            category: 'بيض',     route: '/rates/egg_production', tabIndex: 1),
  _CalcItem(id: 'eggfcr',   title: 'FCR البيض',                     subtitle: 'كجم علف ÷ كجم بيض',          icon: Icons.swap_vert_rounded,           category: 'بيض',     route: '/rates/egg_production', tabIndex: 1), // It is combined with Egg Mass
  _CalcItem(id: 'layerlight', title: 'برنامج الإضاءة',              subtitle: 'البياض',                      icon: Icons.lightbulb_rounded,           category: 'بيض',     route: '/rates/egg_production', tabIndex: 2),
];

const _categories = ['الكل', 'رعاية', 'تهوية', 'معدات', 'تطهير', 'أداء', 'اقتصاد', 'بيض'];

final Map<String, Color> _catColors = {
  'أداء':    Color(0xFF1565C0),
  'رعاية':   Color(0xFF2E7D32),
  'تهوية':   Color(0xFF00838F),
  'معدات':   Color(0xFF6A1B9A),
  'تطهير':   Color(0xFFC62828),
  'اقتصاد':  Color(0xFFE65100),
  'بيض':     Color(0xFF827717),
};

// ══════════════════════════════════════════
// الصفحة الرئيسية
// ══════════════════════════════════════════
class RatesPage extends StatefulWidget {
  const RatesPage({super.key});

  @override
  State<RatesPage> createState() => _RatesPageState();
}

class _RatesPageState extends State<RatesPage> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  String _searchQuery = '';
  final _searchController = TextEditingController();
  bool _isSearching = false;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: _categories.length, vsync: this);
    _searchController.addListener(() {
      setState(() {
        _searchQuery = _searchController.text.toLowerCase().trim();
        _isSearching = _searchQuery.isNotEmpty;
      });
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  List<_CalcItem> _filteredItems(String category) {
    return _allCalculators.where((item) {
      final matchCat = category == 'الكل' || item.category == category;
      final matchSearch = _searchQuery.isEmpty ||
          item.title.toLowerCase().contains(_searchQuery) ||
          item.subtitle.toLowerCase().contains(_searchQuery) ||
          item.category.toLowerCase().contains(_searchQuery);
      return matchCat && matchSearch;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppCalcColors.background,
      body: NestedScrollView(
        headerSliverBuilder: (ctx, _) => [
          SliverAppBar(
            title: _isSearching
                ? null
                : const Text('الحاسبات والمعادلات',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
            backgroundColor: AppCalcColors.cardBg,
            foregroundColor: AppCalcColors.textPrimary,
            elevation: 0,
            pinned: true,
            floating: true,
            snap: true,
            bottom: PreferredSize(
              preferredSize: const Size.fromHeight(110),
              child: Column(
                children: [
                  // ─── شريط البحث ──────────────────────────
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
                    child: TextField(
                      controller: _searchController,
                      decoration: InputDecoration(
                        hintText: 'ابحث في الحاسبات...',
                        prefixIcon: const Icon(Icons.search_rounded, size: 22),
                        suffixIcon: _isSearching
                            ? IconButton(
                                icon: const Icon(Icons.close_rounded, size: 20),
                                onPressed: () => _searchController.clear(),
                              )
                            : null,
                        filled: true,
                        fillColor: AppCalcColors.background,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: const BorderSide(color: AppCalcColors.divider),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: const BorderSide(color: AppCalcColors.divider),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: const BorderSide(color: AppCalcColors.primary, width: 1.5),
                        ),
                        contentPadding: const EdgeInsets.symmetric(vertical: 12),
                        hintStyle: const TextStyle(color: AppCalcColors.textSecond, fontSize: 14),
                      ),
                    ),
                  ),
                  // ─── التبويبات ────────────────────────────
                  if (!_isSearching)
                    TabBar(
                      controller: _tabController,
                      isScrollable: true,
                      tabAlignment: TabAlignment.start,
                      labelColor: AppCalcColors.primary,
                      unselectedLabelColor: AppCalcColors.textSecond,
                      indicatorColor: AppCalcColors.primary,
                      indicatorWeight: 2.5,
                      labelStyle: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                      unselectedLabelStyle: const TextStyle(fontSize: 13),
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      tabs: _categories.map((c) => Tab(text: c)).toList(),
                    ),
                  Container(height: 1, color: AppCalcColors.divider),
                ],
              ),
            ),
          ),
        ],
        body: _isSearching
            ? _buildSearchResults()
            : TabBarView(
                controller: _tabController,
                children: _categories
                    .map((cat) => _buildCategoryGrid(_filteredItems(cat)))
                    .toList(),
              ),
      ),
    );
  }

  Widget _buildSearchResults() {
    final results = _filteredItems('الكل');
    if (results.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.search_off_rounded, size: 64, color: AppCalcColors.divider),
            const SizedBox(height: 12),
            Text('لم يُعثر على نتائج لـ "$_searchQuery"',
                style: const TextStyle(color: AppCalcColors.textSecond)),
          ],
        ),
      );
    }
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: results.length,
      itemBuilder: (_, i) => _buildListTile(results[i]),
    );
  }

  Widget _buildCategoryGrid(List<_CalcItem> items) {
    if (items.isEmpty) {
      return const Center(
        child: Text('لا توجد حاسبات في هذه الفئة حالياً',
            style: TextStyle(color: AppCalcColors.textSecond)),
      );
    }
    return GridView.builder(
      padding: const EdgeInsets.all(16),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        childAspectRatio: 1.05,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
      ),
      itemCount: items.length,
      itemBuilder: (_, i) => _buildCalcCard(items[i]),
    );
  }

  Widget _buildCalcCard(_CalcItem item) {
    final color = _catColors[item.category] ?? AppCalcColors.primary;
    return GestureDetector(
      onTap: () => _navigate(item),
      child: Container(
        decoration: BoxDecoration(
          color: AppCalcColors.cardBg,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppCalcColors.divider),
          boxShadow: [
            BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 8, offset: const Offset(0, 2)),
          ],
        ),
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(item.icon, color: color, size: 24),
            ),
            const Spacer(),
            Text(
              item.title,
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: AppCalcColors.textPrimary),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 4),
            Text(
              item.subtitle,
              style: const TextStyle(fontSize: 11, color: AppCalcColors.textSecond),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.08),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(item.category,
                      style: TextStyle(color: color, fontSize: 10, fontWeight: FontWeight.w600)),
                ),
                const Spacer(),
                Icon(Icons.arrow_forward_ios_rounded, size: 14, color: color.withOpacity(0.5)),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildListTile(_CalcItem item) {
    final color = _catColors[item.category] ?? AppCalcColors.primary;
    return GestureDetector(
      onTap: () => _navigate(item),
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: AppCalcColors.cardBg,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppCalcColors.divider),
        ),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(color: color.withOpacity(0.1), shape: BoxShape.circle),
              child: Icon(item.icon, color: color, size: 22),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(item.title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                  Text(item.subtitle, style: const TextStyle(fontSize: 12, color: AppCalcColors.textSecond)),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(color: color.withOpacity(0.08), borderRadius: BorderRadius.circular(6)),
              child: Text(item.category, style: TextStyle(color: color, fontSize: 10, fontWeight: FontWeight.w600)),
            ),
          ],
        ),
      ),
    );
  }

  void _navigate(_CalcItem item) {
    if (item.route.isNotEmpty) {
      Navigator.pushNamed(context, item.route, arguments: item.tabIndex);
    }
  }
}
