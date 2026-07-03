// ============================================================
// صفحة بورصة اللحم - Meat Borsa Page
// ============================================================
// تصميم بسيط ونظيف - سهل القراءة
// كل نوع فراخ له بطاقة بسيطة بالسعر + زر سجل الأسعار
// السجل يعرض الأسعار المحفوظة محلياً لآخر 30 يوم
// ============================================================

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../controllers/meat_controller.dart';
import '../models/meat_model.dart';
import '../../../ads/inline_ads_banner.dart';

/// صفحة بورصة اللحم الرئيسية
class MeatBorsaPage extends StatelessWidget {
  const MeatBorsaPage({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => MeatController(),
      child: const _MeatBorsaView(),
    );
  }
}

/// الواجهة الداخلية
class _MeatBorsaView extends StatelessWidget {
  const _MeatBorsaView();

  // ============================================================
  // أيقونات ولون كل نوع فراخ
  // ============================================================

  /// أيقونة نوع الفراخ
  static String _getIcon(String type) {
    final t = type.trim();
    // الفراخ البيضاء
    if (t.contains('ابيض') || t.contains('أبيض')) return '🐔';
    // البلدي والساسو نفس الأيقونة
    if (t.contains('بلدي') || t.contains('ساسو')) return '🐓';
    // البط
    if (t.contains('بط')) return '🦆';
    // الرومي
    if (t.contains('رومي') || t.contains('ديك')) return '🦃';
    return '🐔';
  }

  /// لون نوع الفراخ
  static Color _getColor(String type) {
    final t = type.trim();
    if (t.contains('ابيض') || t.contains('أبيض')) {
      return const Color(0xFF2196F3);
    }
    if (t.contains('بلدي')) return const Color(0xFFFF9800);
    if (t.contains('ساسو')) return const Color(0xFFFF9800);
    if (t.contains('بط')) return const Color(0xFF009688);
    if (t.contains('رومي') || t.contains('ديك')) return const Color(0xFFf44336);
    return const Color(0xFF607D8B);
  }

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<MeatController>();

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        title: const Text(
          'بورصة اللحم',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Color(0xFF1a1a2e),
          ),
        ),
        iconTheme: const IconThemeData(color: Color(0xFF1a1a2e)),
        actions: [
          // زر التحديث: لو بيتحدث يعرض spinner، لو لا يعرض أيقونة تحديث
          if (controller.isRefreshing)
            const Padding(
              padding: EdgeInsets.all(14),
              child: SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: Color(0xFF888888),
                ),
              ),
            )
          else
            IconButton(
              onPressed: () => controller.refresh(),
              icon: const Icon(Icons.refresh_rounded, size: 22),
              tooltip: 'تحديث',
            ),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(height: 1, color: const Color(0xFFF0F0F0)),
        ),
      ),
      body: _buildBody(context, controller),
    );
  }

  /// بناء المحتوى الرئيسي
  Widget _buildBody(BuildContext context, MeatController controller) {
    // حالة التحميل
    if (controller.isLoading && controller.meats.isEmpty) {
      return const Center(child: CircularProgressIndicator(strokeWidth: 2.5));
    }

    // حالة الخطأ
    if (controller.hasError) {
      return _buildError(controller);
    }

    // لا توجد بيانات
    if (controller.isLoaded && controller.meats.isEmpty) {
      return _buildEmpty(controller);
    }

    // عرض البيانات
    return _buildList(context, controller);
  }

  // ============================================================
  // حالة الخطأ
  // ============================================================
  Widget _buildError(MeatController controller) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(40),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.wifi_off_rounded, size: 48, color: Colors.grey.shade300),
            const SizedBox(height: 16),
            Text(
              controller.errorMessage,
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 14, color: Colors.grey.shade500),
            ),
            const SizedBox(height: 20),
            TextButton(
              onPressed: () => controller.refresh(),
              child: const Text('إعادة المحاولة'),
            ),
          ],
        ),
      ),
    );
  }

  // ============================================================
  // حالة فارغة
  // ============================================================
  Widget _buildEmpty(MeatController controller) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.inbox_rounded, size: 48, color: Colors.grey.shade300),
          const SizedBox(height: 12),
          Text(
            'لا توجد أسعار متاحة',
            style: TextStyle(fontSize: 15, color: Colors.grey.shade500),
          ),
          const SizedBox(height: 16),
          TextButton(
            onPressed: () => controller.refresh(),
            child: const Text('تحديث'),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // قائمة الأسعار - مجمعة حسب نوع الفراخ
  // ============================================================
  Widget _buildList(BuildContext context, MeatController controller) {
    // تجميع حسب نوع الفراخ
    final grouped = <String, List<MeatItem>>{};
    for (final item in controller.meats) {
      grouped.putIfAbsent(item.chickenType, () => []).add(item);
    }

    // ترتيب كل مجموعة بالتاريخ (الأحدث أولاً)
    for (final list in grouped.values) {
      list.sort(
        (a, b) =>
            (b.date ?? DateTime(2000)).compareTo(a.date ?? DateTime(2000)),
      );
    }

    return RefreshIndicator(
      onRefresh: () => controller.refresh(),
      child: ListView(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        children: [
          // عرض بطاقة لكل نوع فراخ
          ...grouped.entries.map((entry) {
            final latest = entry.value.first;
            return _buildTypeCard(context, controller, entry.key, latest);
          }),
          // بانر الإعلانات في الأسفل
          const InlineAdsBanner(),
        ],
      ),
    );
  }

  // ============================================================
  // بطاقة نوع فراخ واحد
  // ============================================================
  Widget _buildTypeCard(
    BuildContext context,
    MeatController controller,
    String type,
    MeatItem latest,
  ) {
    final color = _getColor(type);
    final icon = _getIcon(type);

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFF0F0F0)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                // ============================================
                // الصف العلوي: الأيقونة + الاسم + التاريخ
                // ============================================
                Row(
                  children: [
                    // أيقونة نوع الفراخ
                    Text(icon, style: const TextStyle(fontSize: 32)),
                    const SizedBox(width: 12),
                    // اسم النوع
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            type,
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: color,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            _shortDate(latest.date),
                            style: const TextStyle(
                              fontSize: 12,
                              color: Color(0xFFAAAAAA),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 16),

                // ============================================
                // الأسعار
                // ============================================
                Row(
                  children: [
                    // السعر المعلن
                    Expanded(
                      child: _priceColumn(
                        'المعلن',
                        latest.announcedPrice,
                        const Color(0xFF2196F3),
                      ),
                    ),
                    // خط فاصل
                    Container(
                      height: 36,
                      width: 1,
                      color: const Color(0xFFF0F0F0),
                    ),
                    // السعر المنفذ
                    Expanded(
                      child: _priceColumn(
                        'المنفذ',
                        latest.executedPrice,
                        const Color(0xFF4CAF50),
                      ),
                    ),
                    // خط فاصل
                    Container(
                      height: 36,
                      width: 1,
                      color: const Color(0xFFF0F0F0),
                    ),
                    // الفرق
                    Expanded(child: _diffColumn(latest)),
                  ],
                ),
              ],
            ),
          ),

          // ============================================
          // زر سجل الأسعار
          // ============================================
          InkWell(
            onTap: () => _openHistory(context, controller, type),
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 12),
              decoration: const BoxDecoration(
                color: Color(0xFFF8F9FA),
                borderRadius: BorderRadius.only(
                  bottomLeft: Radius.circular(14),
                  bottomRight: Radius.circular(14),
                ),
                border: Border(top: BorderSide(color: Color(0xFFF0F0F0))),
              ),
              child: const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.history, size: 16, color: Color(0xFF888888)),
                  SizedBox(width: 6),
                  Text(
                    'سجل الأسعار',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF888888),
                    ),
                  ),
                  SizedBox(width: 4),
                  Icon(Icons.chevron_left, size: 16, color: Color(0xFFBBBBBB)),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // عمود سعر (المعلن أو المنفذ)
  // ============================================================
  Widget _priceColumn(String label, num price, Color color) {
    return Column(
      children: [
        Text(
          label,
          style: const TextStyle(fontSize: 11, color: Color(0xFFAAAAAA)),
        ),
        const SizedBox(height: 4),
        Text(
          price.toStringAsFixed(0),
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
        const Text(
          'جنيه',
          style: TextStyle(fontSize: 10, color: Color(0xFFCCCCCC)),
        ),
      ],
    );
  }

  // ============================================================
  // عمود الفرق
  // ============================================================
  Widget _diffColumn(MeatItem item) {
    final diff = (item.announcedPrice - item.executedPrice).toDouble();
    if (diff == 0) {
      return const Column(
        children: [
          Text(
            'الفرق',
            style: TextStyle(fontSize: 11, color: Color(0xFFAAAAAA)),
          ),
          SizedBox(height: 4),
          Text(
            '0',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Color(0xFFAAAAAA),
            ),
          ),
          Text(
            'جنيه',
            style: TextStyle(fontSize: 10, color: Color(0xFFCCCCCC)),
          ),
        ],
      );
    }

    final color = diff > 0 ? const Color(0xFF4CAF50) : const Color(0xFFf44336);
    final arrow = diff > 0 ? '↓' : '↑';

    return Column(
      children: [
        const Text(
          'الفرق',
          style: TextStyle(fontSize: 11, color: Color(0xFFAAAAAA)),
        ),
        const SizedBox(height: 4),
        Text(
          '$arrow${diff.abs().toStringAsFixed(0)}',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
        const Text(
          'جنيه',
          style: TextStyle(fontSize: 10, color: Color(0xFFCCCCCC)),
        ),
      ],
    );
  }

  // ============================================================
  // فتح سجل الأسعار (Bottom Sheet)
  // ============================================================
  void _openHistory(
    BuildContext context,
    MeatController controller,
    String type,
  ) {
    // جلب السجل المحفوظ محلياً لهذا النوع
    final history = controller.getHistoryForType(type);
    final color = _getColor(type);
    final icon = _getIcon(type);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => DraggableScrollableSheet(
        initialChildSize: 0.65,
        minChildSize: 0.35,
        maxChildSize: 0.9,
        builder: (_, scrollCtrl) => Container(
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(20),
              topRight: Radius.circular(20),
            ),
          ),
          child: Column(
            children: [
              // المقبض
              Container(
                margin: const EdgeInsets.only(top: 10),
                width: 36,
                height: 4,
                decoration: BoxDecoration(
                  color: const Color(0xFFDDDDDD),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),

              // العنوان
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
                child: Row(
                  children: [
                    Text(icon, style: const TextStyle(fontSize: 22)),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'سجل أسعار $type',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF1a1a2e),
                        ),
                      ),
                    ),
                    // عدد السجلات
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: color.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        '${history.length} سجل',
                        style: TextStyle(
                          fontSize: 12,
                          color: color,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              // عناوين الأعمدة
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 8,
                ),
                color: const Color(0xFFFAFAFA),
                child: const Row(
                  children: [
                    Expanded(
                      flex: 3,
                      child: Text(
                        'التاريخ',
                        style: TextStyle(
                          fontSize: 11,
                          color: Color(0xFF999999),
                        ),
                      ),
                    ),
                    Expanded(
                      flex: 2,
                      child: Text(
                        'المعلن',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 11,
                          color: Color(0xFF999999),
                        ),
                      ),
                    ),
                    Expanded(
                      flex: 2,
                      child: Text(
                        'المنفذ',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 11,
                          color: Color(0xFF999999),
                        ),
                      ),
                    ),
                    Expanded(
                      flex: 1,
                      child: Text(
                        'الفرق',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 11,
                          color: Color(0xFF999999),
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const Divider(height: 1),

              // القائمة
              Expanded(
                child: history.isEmpty
                    ? const Center(
                        child: Text(
                          'لا توجد سجلات محفوظة',
                          style: TextStyle(
                            fontSize: 14,
                            color: Color(0xFFAAAAAA),
                          ),
                        ),
                      )
                    : ListView.separated(
                        controller: scrollCtrl,
                        padding: const EdgeInsets.symmetric(vertical: 4),
                        itemCount: history.length,
                        separatorBuilder: (_, _) =>
                            const Divider(height: 1, indent: 20, endIndent: 20),
                        itemBuilder: (_, index) =>
                            _historyRow(history[index], color),
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ============================================================
  // صف واحد في سجل الأسعار
  // ============================================================
  Widget _historyRow(MeatItem item, Color color) {
    final diff = (item.announcedPrice - item.executedPrice).toDouble();
    final diffColor = diff > 0
        ? const Color(0xFF4CAF50)
        : diff < 0
        ? const Color(0xFFf44336)
        : const Color(0xFFAAAAAA);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      child: Row(
        children: [
          // التاريخ
          Expanded(
            flex: 3,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _shortDate(item.date),
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF333333),
                  ),
                ),
                Text(
                  _dayName(item.date),
                  style: const TextStyle(
                    fontSize: 11,
                    color: Color(0xFFAAAAAA),
                  ),
                ),
              ],
            ),
          ),
          // المعلن
          Expanded(
            flex: 2,
            child: Text(
              '${item.announcedPrice}',
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.bold,
                color: Color(0xFF2196F3),
              ),
            ),
          ),
          // المنفذ
          Expanded(
            flex: 2,
            child: Text(
              '${item.executedPrice}',
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.bold,
                color: Color(0xFF4CAF50),
              ),
            ),
          ),
          // الفرق
          Expanded(
            flex: 1,
            child: Text(
              diff == 0
                  ? '0'
                  : '${diff > 0 ? "-" : "+"}${diff.abs().toStringAsFixed(0)}',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.bold,
                color: diffColor,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // دوال التاريخ
  // ============================================================

  /// تاريخ مختصر: d/M/yyyy
  String _shortDate(DateTime? date) {
    if (date == null) return '-';
    return DateFormat('d/M/yyyy').format(date);
  }

  /// اسم اليوم بالعربي
  String _dayName(DateTime? date) {
    if (date == null) return '';
    try {
      return DateFormat('EEEE', 'ar').format(date);
    } catch (_) {
      return '';
    }
  }
}
