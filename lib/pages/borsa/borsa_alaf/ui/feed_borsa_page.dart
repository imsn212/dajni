// ============================================================
// صفحة بورصة العلف - Feed Borsa Page
// ============================================================
// تعرض قائمة شركات العلف مع أسعار أنواع العلف المختلفة
// عند الضغط على بطاقة شركة: تُفتح صفحة التفاصيل
// تحتوي على زر سجل الأسعار لكل شركة
// تدعم السحب للتحديث و حالات التحميل والخطأ
// تصميم عالمي احترافي مع تدرجات لونية وأنيميشن
// ============================================================

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:flutter_staggered_animations/flutter_staggered_animations.dart';
import '../controllers/feed_company_controller.dart';
import '../models/feed_company_model.dart';
import '../../../ads/inline_ads_banner.dart';

/// عنوان الـ Backend الأساسي لبناء روابط الصور
const String _kBaseUrl = 'http://10.0.2.2:3000';

// ============================================================
// ألوان التصميم العالمي لبورصة العلف
// ============================================================
class _FeedColors {
  // الألوان الأساسية - تدرجات ذهبية/برتقالية
  static const Color primary = Color(0xFFE67E22);
  static const Color primaryDark = Color(0xFFD35400);
  static const Color primaryLight = Color(0xFFF39C12);
  static const Color accent = Color(0xFF27AE60);

  // ألوان الخلفيات
  static const Color background = Color(0xFFF8F5F1);
  static const Color cardBg = Colors.white;
  static const Color sectionBg = Color(0xFFFAF8F5);

  // ألوان النصوص
  static const Color textDark = Color(0xFF2C3E50);
  static const Color textMedium = Color(0xFF5D6D7E);
  static const Color textLight = Color(0xFF95A5A6);

  // ألوان أنواع العلف
  static const Color badiColor = Color(0xFF3498DB);
  static const Color namiColor = Color(0xFF2ECC71);
  static const Color nahiColor = Color(0xFF9B59B6);
  static const Color customColor = Color(0xFFE74C3C);

  // تدرج الهيدر
  static const List<Color> headerGradient = [
    Color(0xFFE67E22),
    Color(0xFFF39C12),
  ];

  // تدرج بطاقة السعر
  static const List<Color> priceGradient = [
    Color(0xFF27AE60),
    Color(0xFF2ECC71),
  ];

  /// تحديد لون نوع العلف بناءً على الاسم
  static Color getFeedTypeColor(String type) {
    switch (type) {
      case 'بادي':
        return badiColor;
      case 'نامي':
        return namiColor;
      case 'ناهي':
        return nahiColor;
      default:
        return customColor;
    }
  }

  /// تحديد أيقونة نوع العلف بناءً على الاسم
  static IconData getFeedTypeIcon(String type) {
    switch (type) {
      case 'بادي':
        return Icons.egg_outlined;
      case 'نامي':
        return Icons.trending_up_rounded;
      case 'ناهي':
        return Icons.verified_rounded;
      default:
        return Icons.grain_rounded;
    }
  }
}

// ============================================================
// الصفحة الرئيسية
// ============================================================

/// صفحة بورصة العلف الرئيسية
class FeedBorsaPage extends StatelessWidget {
  const FeedBorsaPage({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => FeedCompanyController(),
      child: const _FeedBorsaView(),
    );
  }
}

/// الواجهة الداخلية لبورصة العلف
class _FeedBorsaView extends StatelessWidget {
  const _FeedBorsaView();

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<FeedCompanyController>();

    return Scaffold(
      backgroundColor: _FeedColors.background,
      body: RefreshIndicator(
        onRefresh: () => controller.refresh(),
        color: _FeedColors.primary,
        edgeOffset: 120, // يبدأ من تحت الـ AppBar الممتد
        child: CustomScrollView(
          physics:
              const AlwaysScrollableScrollPhysics(), // لضمان عمل Pull-to-refresh حتى لو القائمة قصيرة
          slivers: [
            // ============================================
            // AppBar متحرك مع تدرج لوني ذهبي
            // ============================================
            SliverAppBar(
              expandedHeight: 120,
              floating: false,
              pinned: true,
              elevation: 0,
              backgroundColor: _FeedColors.primary,
              iconTheme: const IconThemeData(color: Colors.white),
              actions: [
                // زر التحديث
                if (controller.isRefreshing)
                  const Padding(
                    padding: EdgeInsets.all(14),
                    child: SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white70,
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
              flexibleSpace: FlexibleSpaceBar(
                centerTitle: true,
                title: const Text(
                  '🌾 بورصة العلف',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                    shadows: [
                      Shadow(
                        color: Colors.black26,
                        blurRadius: 4,
                        offset: Offset(0, 1),
                      ),
                    ],
                  ),
                ),
                background: Container(
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topRight,
                      end: Alignment.bottomLeft,
                      colors: _FeedColors.headerGradient,
                    ),
                  ),
                  child: Stack(
                    children: [
                      // نمط زخرفي في الخلفية
                      Positioned(
                        left: -30,
                        top: -30,
                        child: Container(
                          width: 120,
                          height: 120,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: Colors.white.withOpacity(0.08),
                          ),
                        ),
                      ),
                      Positioned(
                        right: -20,
                        bottom: -20,
                        child: Container(
                          width: 80,
                          height: 80,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: Colors.white.withOpacity(0.06),
                          ),
                        ),
                      ),
                      Positioned(
                        right: 60,
                        top: 20,
                        child: Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: Colors.white.withOpacity(0.05),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),

            // ============================================
            // المحتوى الرئيسي
            // ============================================
            _buildBody(context, controller),

            // بانر الإعلانات في الأسفل
            const SliverToBoxAdapter(
              child: InlineAdsBanner(),
            ),
          ],
        ),
      ),
    );
  }

  /// بناء المحتوى الرئيسي حسب حالة الكنترولر
  Widget _buildBody(BuildContext context, FeedCompanyController controller) {
    // حالة التحميل الأولي
    if (controller.isLoading && controller.companies.isEmpty) {
      return const SliverFillRemaining(
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CircularProgressIndicator(
                strokeWidth: 3,
                color: _FeedColors.primary,
              ),
              SizedBox(height: 16),
              Text(
                'جاري تحميل بيانات العلف...',
                style: TextStyle(fontSize: 14, color: _FeedColors.textLight),
              ),
            ],
          ),
        ),
      );
    }

    // حالة الخطأ
    if (controller.hasError) {
      return SliverFillRemaining(child: _buildError(controller));
    }

    // لا توجد بيانات
    if (controller.isLoaded && controller.companies.isEmpty) {
      return SliverFillRemaining(child: _buildEmpty(controller));
    }

    // عرض قائمة الشركات مع أنيميشن
    return _buildList(context, controller);
  }

  // ============================================================
  // حالة الخطأ
  // ============================================================
  Widget _buildError(FeedCompanyController controller) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(40),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // أيقونة الخطأ مع خلفية دائرية
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: _FeedColors.primary.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.wifi_off_rounded,
                size: 48,
                color: _FeedColors.primary.withOpacity(0.6),
              ),
            ),
            const SizedBox(height: 20),
            Text(
              controller.errorMessage,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 14,
                color: _FeedColors.textMedium,
              ),
            ),
            const SizedBox(height: 24),
            // زر إعادة المحاولة
            ElevatedButton.icon(
              onPressed: () => controller.refresh(),
              icon: const Icon(Icons.refresh_rounded, size: 18),
              label: const Text('إعادة المحاولة'),
              style: ElevatedButton.styleFrom(
                backgroundColor: _FeedColors.primary,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 12,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ============================================================
  // حالة فارغة
  // ============================================================
  Widget _buildEmpty(FeedCompanyController controller) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: _FeedColors.primary.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.inventory_2_outlined,
              size: 48,
              color: _FeedColors.primary,
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            'لا توجد شركات علف متاحة',
            style: TextStyle(fontSize: 15, color: _FeedColors.textMedium),
          ),
          const SizedBox(height: 20),
          TextButton.icon(
            onPressed: () => controller.refresh(),
            icon: const Icon(Icons.refresh_rounded),
            label: const Text('تحديث'),
            style: TextButton.styleFrom(foregroundColor: _FeedColors.primary),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // قائمة الشركات مع أنيميشن دخول العناصر
  // ============================================================
  Widget _buildList(BuildContext context, FeedCompanyController controller) {
    return SliverPadding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
      sliver: AnimationLimiter(
        child: SliverList(
          delegate: SliverChildBuilderDelegate((context, index) {
            final company = controller.companies[index];
            return AnimationConfiguration.staggeredList(
              position: index,
              duration: const Duration(milliseconds: 400),
              child: SlideAnimation(
                verticalOffset: 40.0,
                child: FadeInAnimation(
                  child: _FeedCompanyCard(
                    company: company,
                    controller: controller,
                  ),
                ),
              ),
            );
          }, childCount: controller.companies.length),
        ),
      ),
    );
  }
}

// ============================================================
// بطاقة شركة العلف - التصميم الاحترافي
// ============================================================
class _FeedCompanyCard extends StatelessWidget {
  final FeedCompany company;
  final FeedCompanyController controller;

  const _FeedCompanyCard({required this.company, required this.controller});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => _openCompanyDetails(context),
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
        decoration: BoxDecoration(
          color: _FeedColors.cardBg,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: _FeedColors.primary.withOpacity(0.06),
              blurRadius: 16,
              offset: const Offset(0, 4),
            ),
            BoxShadow(
              color: Colors.black.withOpacity(0.03),
              blurRadius: 6,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          children: [
            // ============================================
            // رأس البطاقة: لوجو + اسم الشركة + التاريخ
            // ============================================
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
              child: Row(
                children: [
                  // لوجو الشركة مع إطار ذهبي
                  _buildCompanyAvatar(),
                  const SizedBox(width: 12),
                  // اسم الشركة + التاريخ
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          company.companyName,
                          style: const TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.bold,
                            color: _FeedColors.textDark,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Row(
                          children: [
                            Icon(
                              Icons.access_time_rounded,
                              size: 12,
                              color: _FeedColors.textLight,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              _formatDate(
                                company.updatedAt ?? company.createdAt,
                              ),
                              style: const TextStyle(
                                fontSize: 12,
                                color: _FeedColors.textLight,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  // عدد أنواع العلف
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: _FeedColors.primary.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      '${company.feedTypes.length} أنواع',
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: _FeedColors.primary,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // ============================================
            // أنواع العلف وأسعارها
            // ============================================
            if (company.feedTypes.isNotEmpty)
              Container(
                margin: const EdgeInsets.symmetric(horizontal: 12),
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: _FeedColors.sectionBg,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: _FeedColors.primary.withOpacity(0.08),
                  ),
                ),
                child: Column(
                  children: company.feedTypes.asMap().entries.map((entry) {
                    final feedType = entry.value;
                    final isLast = entry.key == company.feedTypes.length - 1;
                    return _buildFeedTypeRow(feedType, isLast);
                  }).toList(),
                ),
              ),

            const SizedBox(height: 8),

            // ============================================
            // معلومات مختصرة: العنوان + عدد الأرقام
            // ============================================
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: [
                  // العنوان
                  if (company.contact.address.isNotEmpty) ...[
                    Icon(
                      Icons.location_on_outlined,
                      size: 14,
                      color: _FeedColors.textLight,
                    ),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        company.contact.address,
                        style: const TextStyle(
                          fontSize: 12,
                          color: _FeedColors.textLight,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                  // عدد أرقام التواصل
                  if (company.contact.phones.isNotEmpty) ...[
                    const SizedBox(width: 8),
                    Icon(
                      Icons.phone_outlined,
                      size: 14,
                      color: _FeedColors.textLight,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      '${company.contact.phones.length} رقم',
                      style: const TextStyle(
                        fontSize: 12,
                        color: _FeedColors.textLight,
                      ),
                    ),
                  ],
                ],
              ),
            ),

            const SizedBox(height: 10),

            // ============================================
            // أزرار الإجراءات: سجل الأسعار + التفاصيل
            // ============================================
            Container(
              decoration: BoxDecoration(
                color: _FeedColors.sectionBg,
                borderRadius: const BorderRadius.only(
                  bottomLeft: Radius.circular(20),
                  bottomRight: Radius.circular(20),
                ),
                border: Border(
                  top: BorderSide(color: _FeedColors.primary.withOpacity(0.08)),
                ),
              ),
              child: Row(
                children: [
                  // زر سجل الأسعار
                  Expanded(
                    child: InkWell(
                      onTap: () => _openPriceHistory(context),
                      borderRadius: const BorderRadius.only(
                        bottomLeft: Radius.circular(20),
                      ),
                      child: const Padding(
                        padding: EdgeInsets.symmetric(vertical: 12),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.history_rounded,
                              size: 16,
                              color: _FeedColors.textMedium,
                            ),
                            SizedBox(width: 6),
                            Text(
                              'سجل الأسعار',
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: _FeedColors.textMedium,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  // فاصل
                  Container(
                    width: 1,
                    height: 28,
                    color: _FeedColors.primary.withOpacity(0.1),
                  ),
                  // زر التفاصيل
                  Expanded(
                    child: InkWell(
                      onTap: () => _openCompanyDetails(context),
                      borderRadius: const BorderRadius.only(
                        bottomRight: Radius.circular(20),
                      ),
                      child: const Padding(
                        padding: EdgeInsets.symmetric(vertical: 12),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.info_outline_rounded,
                              size: 16,
                              color: _FeedColors.primary,
                            ),
                            SizedBox(width: 6),
                            Text(
                              'التفاصيل',
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: _FeedColors.primary,
                              ),
                            ),
                            SizedBox(width: 4),
                            Icon(
                              Icons.chevron_left,
                              size: 16,
                              color: _FeedColors.textLight,
                            ),
                          ],
                        ),
                      ),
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

  // ============================================================
  // صف نوع علف واحد مع السعر
  // ============================================================
  Widget _buildFeedTypeRow(FeedType feedType, bool isLast) {
    final color = _FeedColors.getFeedTypeColor(feedType.type);

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 4),
          child: Row(
            children: [
              // صورة نوع العلف أو أيقونة بديلة
              _buildFeedTypeAvatar(
                feedType: feedType,
                size: 32,
                borderRadius: 8,
                iconSize: 16,
                color: color,
              ),
              const SizedBox(width: 10),
              // اسم النوع
              Expanded(
                child: Text(
                  feedType.displayName,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: color,
                  ),
                ),
              ),
              // السعر
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [color.withOpacity(0.1), color.withOpacity(0.05)],
                  ),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: color.withOpacity(0.15)),
                ),
                child: Text(
                  '${_formatNumber(feedType.price)} جنيه',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: color,
                  ),
                ),
              ),
            ],
          ),
        ),
        // فاصل بين الأنواع (ماعدا الأخير)
        if (!isLast)
          Divider(
            height: 1,
            indent: 46,
            color: _FeedColors.primary.withOpacity(0.06),
          ),
      ],
    );
  }

  // ============================================================
  // أفاتار الشركة مع إطار ذهبي
  // ============================================================
  Widget _buildCompanyAvatar() {
    final hasImage = company.images.isNotEmpty;

    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: _FeedColors.primary.withOpacity(0.2),
          width: 2,
        ),
        boxShadow: [
          BoxShadow(
            color: _FeedColors.primary.withOpacity(0.1),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: hasImage
            ? Image.network(
                '$_kBaseUrl${company.images.first}',
                width: 52,
                height: 52,
                fit: BoxFit.cover,
                loadingBuilder: (context, child, progress) {
                  if (progress == null) return child;
                  return Container(
                    width: 52,
                    height: 52,
                    color: const Color(0xFFFFF3E0),
                    child: const Center(
                      child: SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: _FeedColors.primary,
                        ),
                      ),
                    ),
                  );
                },
                errorBuilder: (context, error, stack) => _buildFeedEmoji(),
              )
            : _buildFeedEmoji(),
      ),
    );
  }

  /// مربع العلف الافتراضي
  Widget _buildFeedEmoji() {
    return Container(
      width: 52,
      height: 52,
      color: const Color(0xFFFFF8E1),
      child: const Center(child: Text('🌾', style: TextStyle(fontSize: 28))),
    );
  }

  // ============================================================
  // صورة نوع العلف - تعرض صورة العلف لو موجودة، وإلا تعرض أيقونة
  // ============================================================
  Widget _buildFeedTypeAvatar({
    required FeedType feedType,
    required double size,
    required double borderRadius,
    required double iconSize,
    required Color color,
  }) {
    final hasImage = feedType.images.isNotEmpty;
    final icon = _FeedColors.getFeedTypeIcon(feedType.type);

    if (hasImage) {
      // عرض صورة نوع العلف
      return ClipRRect(
        borderRadius: BorderRadius.circular(borderRadius),
        child: Image.network(
          '$_kBaseUrl${feedType.images.first}',
          width: size,
          height: size,
          fit: BoxFit.cover,
          loadingBuilder: (context, child, progress) {
            if (progress == null) return child;
            return Container(
              width: size,
              height: size,
              decoration: BoxDecoration(
                color: color.withOpacity(0.08),
                borderRadius: BorderRadius.circular(borderRadius),
              ),
              child: Center(
                child: SizedBox(
                  width: iconSize,
                  height: iconSize,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: color,
                  ),
                ),
              ),
            );
          },
          // لو الصورة فشلت → ارجع للأيقونة
          errorBuilder: (context, error, stack) => Container(
            width: size,
            height: size,
            decoration: BoxDecoration(
              color: color.withOpacity(0.12),
              borderRadius: BorderRadius.circular(borderRadius),
            ),
            child: Icon(icon, size: iconSize, color: color),
          ),
        ),
      );
    }

    // لا توجد صورة → اعرض الأيقونة
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: color.withOpacity(0.12),
        borderRadius: BorderRadius.circular(borderRadius),
      ),
      child: Icon(icon, size: iconSize, color: color),
    );
  }

  // ============================================================
  // فتح صفحة تفاصيل الشركة (Bottom Sheet)
  // ============================================================
  void _openCompanyDetails(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) =>
          _FeedCompanyDetailsSheet(company: company, controller: controller),
    );
  }

  // ============================================================
  // فتح سجل الأسعار
  // ============================================================
  void _openPriceHistory(BuildContext context) {
    final history = controller.getHistoryForCompany(company.companyName);
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _FeedPriceHistorySheet(
        companyName: company.companyName,
        history: history,
      ),
    );
  }

  // ============================================================
  // دوال مساعدة
  // ============================================================
  String _formatDate(DateTime? date) {
    if (date == null) return '-';
    return DateFormat('d/M/yyyy').format(date);
  }

  String _formatNumber(num number) {
    return NumberFormat('#,###').format(number);
  }
}

// ============================================================
// Bottom Sheet تفاصيل شركة العلف
// ============================================================
class _FeedCompanyDetailsSheet extends StatelessWidget {
  final FeedCompany company;
  final FeedCompanyController controller;

  const _FeedCompanyDetailsSheet({
    required this.company,
    required this.controller,
  });

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      initialChildSize: 0.8,
      minChildSize: 0.4,
      maxChildSize: 0.95,
      builder: (context, scrollCtrl) => Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(24),
            topRight: Radius.circular(24),
          ),
        ),
        child: Column(
          children: [
            // المقبض
            Container(
              margin: const EdgeInsets.only(top: 10),
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: const Color(0xFFDDDDDD),
                borderRadius: BorderRadius.circular(2),
              ),
            ),

            // المحتوى القابل للتمرير
            Expanded(
              child: ListView(
                controller: scrollCtrl,
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 30),
                children: [
                  // ============================================
                  // رأس الصفحة: اسم الشركة
                  // ============================================
                  Row(
                    children: [
                      // لوجو كبير
                      _buildDetailAvatar(),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              company.companyName,
                              style: const TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.bold,
                                color: _FeedColors.textDark,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'آخر تحديث: ${_formatDate(company.updatedAt ?? company.createdAt)}',
                              style: const TextStyle(
                                fontSize: 12,
                                color: _FeedColors.textLight,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 24),

                  // ============================================
                  // جدول أنواع العلف مع الأسعار
                  // ============================================
                  _buildFeedTypesSection(),

                  // ============================================
                  // العنوان
                  // ============================================
                  if (company.contact.address.isNotEmpty)
                    _buildDetailSection(
                      icon: Icons.location_on_rounded,
                      iconColor: const Color(0xFFf44336),
                      title: 'العنوان',
                      children: [
                        _buildInfoTile(
                          icon: Icons.location_on_outlined,
                          text: company.contact.address,
                        ),
                      ],
                    ),

                  // ============================================
                  // أرقام الهاتف
                  // ============================================
                  if (company.contact.phones.isNotEmpty)
                    _buildDetailSection(
                      icon: Icons.phone_rounded,
                      iconColor: const Color(0xFF4CAF50),
                      title: 'أرقام التواصل',
                      children: company.contact.phones.map((phone) {
                        return _buildActionTile(
                          icon: Icons.phone_outlined,
                          iconColor: const Color(0xFF4CAF50),
                          text: phone,
                          actionIcon: Icons.call_rounded,
                          actionColor: const Color(0xFF4CAF50),
                          onTap: () => _launchPhone(phone),
                        );
                      }).toList(),
                    ),

                  // ============================================
                  // جهات اتصال أخرى
                  // ============================================
                  if (company.contact.otherContacts.isNotEmpty)
                    _buildDetailSection(
                      icon: Icons.contact_phone_rounded,
                      iconColor: const Color(0xFFFF9800),
                      title: 'أرقام أخرى',
                      children: company.contact.otherContacts.map((contact) {
                        return _buildActionTile(
                          icon: Icons.phone_outlined,
                          iconColor: const Color(0xFFFF9800),
                          text: contact,
                          actionIcon: Icons.call_rounded,
                          actionColor: const Color(0xFFFF9800),
                          onTap: () => _launchPhone(contact),
                        );
                      }).toList(),
                    ),

                  // ============================================
                  // الروابط (فيسبوك، واتساب، إلخ)
                  // ============================================
                  if (company.contact.links.isNotEmpty)
                    _buildDetailSection(
                      icon: Icons.link_rounded,
                      iconColor: const Color(0xFF2196F3),
                      title: 'روابط التواصل',
                      children: company.contact.links.map((link) {
                        return _buildActionTile(
                          icon: _getLinkIcon(link),
                          iconColor: _getLinkColor(link),
                          text: _getLinkLabel(link),
                          actionIcon: Icons.open_in_new_rounded,
                          actionColor: _getLinkColor(link),
                          onTap: () => _launchUrl(link),
                        );
                      }).toList(),
                    ),

                  // ============================================
                  // صور (أنواع العلف + صور الشركة)
                  // ============================================
                  _buildAllImagesSection(context),

                  // ============================================
                  // تاريخ آخر تحديث
                  // ============================================
                  if (company.updatedAt != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 10, bottom: 20),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(
                            Icons.update_rounded,
                            size: 14,
                            color: _FeedColors.textLight,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            'آخر تحديث: ${_formatDateFull(company.updatedAt)}',
                            style: const TextStyle(
                              fontSize: 13,
                              color: _FeedColors.textLight,
                            ),
                          ),
                        ],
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

  // ============================================================
  // جدول أنواع العلف مع الأسعار - تصميم مميز
  // ============================================================
  Widget _buildFeedTypesSection() {
    return Builder(
      builder: (context) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // عنوان القسم
          const Row(
            children: [
              Icon(Icons.grain_rounded, size: 20, color: _FeedColors.primary),
              SizedBox(width: 8),
              Text(
                'أنواع العلف والأسعار',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: _FeedColors.primary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // بطاقات أنواع العلف
          ...company.feedTypes.map((feedType) {
            return _buildFeedTypeDetailCard(context, feedType);
          }),

          const SizedBox(height: 8),
        ],
      ),
    );
  }

  /// بطاقة نوع علف واحد في التفاصيل - صورة كبيرة واضحة + سعر
  Widget _buildFeedTypeDetailCard(BuildContext context, FeedType feedType) {
    final color = _FeedColors.getFeedTypeColor(feedType.type);
    final icon = _FeedColors.getFeedTypeIcon(feedType.type);
    final hasImage = feedType.images.isNotEmpty;

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withOpacity(0.18)),
        boxShadow: [
          BoxShadow(
            color: color.withOpacity(0.08),
            blurRadius: 12,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // ============================================
          // الصورة الكبيرة في الأعلى - قابلة للضغط للتكبير
          // ============================================
          if (hasImage)
            GestureDetector(
              onTap: () => _showFullScreenImage(
                context,
                '$_kBaseUrl${feedType.images.first}',
              ),
              child: ClipRRect(
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(15),
                  topRight: Radius.circular(15),
                ),
                child: Stack(
                  alignment: Alignment.bottomCenter,
                  children: [
                    Image.network(
                      '$_kBaseUrl${feedType.images.first}',
                      width: double.infinity,
                      height: 160,
                      fit: BoxFit.cover,
                      loadingBuilder: (context, child, progress) {
                        if (progress == null) return child;
                        return Container(
                          height: 160,
                          color: color.withOpacity(0.06),
                          child: Center(
                            child: CircularProgressIndicator(
                              strokeWidth: 2.5,
                              color: color,
                            ),
                          ),
                        );
                      },
                      errorBuilder: (context, error, stack) => Container(
                        height: 100,
                        color: color.withOpacity(0.06),
                        child: Center(
                          child: Icon(
                            icon,
                            size: 44,
                            color: color.withOpacity(0.4),
                          ),
                        ),
                      ),
                    ),
                    // شريط شفاف تحت الصورة مع أيقونة تكبير
                    Positioned(
                      left: 0,
                      right: 0,
                      bottom: 0,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.bottomCenter,
                            end: Alignment.topCenter,
                            colors: [
                              Colors.black.withOpacity(0.45),
                              Colors.transparent,
                            ],
                          ),
                        ),
                        child: const Row(
                          children: [
                            Icon(
                              Icons.zoom_in_rounded,
                              size: 16,
                              color: Colors.white,
                            ),
                            SizedBox(width: 4),
                            Text(
                              'اضغط للتكبير',
                              style: TextStyle(
                                fontSize: 11,
                                color: Colors.white70,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            )
          else
            // لو مفيش صورة → شريط ملون مع أيقونة
            Container(
              height: 70,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [color.withOpacity(0.1), color.withOpacity(0.04)],
                  begin: Alignment.topRight,
                  end: Alignment.bottomLeft,
                ),
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(15),
                  topRight: Radius.circular(15),
                ),
              ),
              child: Center(
                child: Icon(icon, size: 36, color: color.withOpacity(0.45)),
              ),
            ),

          // ============================================
          // اسم النوع + تاريخ السعر + السعر
          // ============================================
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
            child: Row(
              children: [
                // نقطة اللون + الاسم + التاريخ
                Expanded(
                  child: Row(
                    children: [
                      Container(
                        width: 10,
                        height: 10,
                        decoration: BoxDecoration(
                          color: color,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              feedType.displayName,
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.bold,
                                color: color,
                              ),
                            ),
                            if (feedType.priceDate != null) ...[
                              const SizedBox(height: 2),
                              Text(
                                'تاريخ السعر: ${_formatPriceDate(feedType.priceDate!)}',
                                style: const TextStyle(
                                  fontSize: 11,
                                  color: _FeedColors.textLight,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 10),
                // السعر الكبير
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [color, color.withOpacity(0.8)],
                      begin: Alignment.topRight,
                      end: Alignment.bottomLeft,
                    ),
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: [
                      BoxShadow(
                        color: color.withOpacity(0.25),
                        blurRadius: 8,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Column(
                    children: [
                      Text(
                        NumberFormat('#,###').format(feedType.price),
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                      const Text(
                        'جنيه',
                        style: TextStyle(fontSize: 10, color: Colors.white70),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // أفاتار التفاصيل الكبير
  // ============================================================
  Widget _buildDetailAvatar() {
    final hasImage = company.images.isNotEmpty;

    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: _FeedColors.primary.withOpacity(0.25),
          width: 2.5,
        ),
        boxShadow: [
          BoxShadow(
            color: _FeedColors.primary.withOpacity(0.15),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(14),
        child: hasImage
            ? Image.network(
                '$_kBaseUrl${company.images.first}',
                width: 64,
                height: 64,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stack) => Container(
                  width: 64,
                  height: 64,
                  color: const Color(0xFFFFF8E1),
                  child: const Center(
                    child: Text('🌾', style: TextStyle(fontSize: 34)),
                  ),
                ),
              )
            : Container(
                width: 64,
                height: 64,
                color: const Color(0xFFFFF8E1),
                child: const Center(
                  child: Text('🌾', style: TextStyle(fontSize: 34)),
                ),
              ),
      ),
    );
  }

  // ============================================================
  // صورة نوع العلف - تعرض صورة العلف لو موجودة، وإلا تعرض أيقونة
  // ============================================================
  Widget _buildFeedTypeAvatar({
    required FeedType feedType,
    required double size,
    required double borderRadius,
    required double iconSize,
    required Color color,
  }) {
    final hasImage = feedType.images.isNotEmpty;
    final icon = _FeedColors.getFeedTypeIcon(feedType.type);

    if (hasImage) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(borderRadius),
        child: Image.network(
          '$_kBaseUrl${feedType.images.first}',
          width: size,
          height: size,
          fit: BoxFit.cover,
          loadingBuilder: (context, child, progress) {
            if (progress == null) return child;
            return Container(
              width: size,
              height: size,
              decoration: BoxDecoration(
                color: color.withOpacity(0.08),
                borderRadius: BorderRadius.circular(borderRadius),
              ),
              child: Center(
                child: SizedBox(
                  width: iconSize,
                  height: iconSize,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: color,
                  ),
                ),
              ),
            );
          },
          errorBuilder: (context, error, stack) => Container(
            width: size,
            height: size,
            decoration: BoxDecoration(
              color: color.withOpacity(0.12),
              borderRadius: BorderRadius.circular(borderRadius),
            ),
            child: Icon(icon, size: iconSize, color: color),
          ),
        ),
      );
    }

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: color.withOpacity(0.12),
        borderRadius: BorderRadius.circular(borderRadius),
      ),
      child: Icon(icon, size: iconSize, color: color),
    );
  }

  // ============================================================
  // قسم صور أنواع العلف - يعرض كل صور أنواع العلف مع اسم النوع
  // ============================================================
  // قسم الصور المدمج - صور أنواع العلف + صور الشركة في قسم واحد
  // ============================================================
  Widget _buildAllImagesSection(BuildContext context) {
    // أنواع العلف التي لها صور
    final feedTypesWithImages = company.feedTypes
        .where((ft) => ft.images.isNotEmpty)
        .toList();

    // صور الشركة الإضافية (من الثانية فصاعداً - الأولى هي اللوجو)
    final companyExtraImages = company.images.length > 1
        ? company.images.skip(1).toList()
        : <String>[];

    // لو مفيش أي صور خالص → ما تعرضش القسم
    if (feedTypesWithImages.isEmpty && companyExtraImages.isEmpty) {
      return const SizedBox.shrink();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // ============================================
        // عنوان القسم
        // ============================================
        const Row(
          children: [
            Icon(
              Icons.photo_library_rounded,
              size: 18,
              color: _FeedColors.primary,
            ),
            SizedBox(width: 8),
            Text(
              'صور',
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.bold,
                color: _FeedColors.primary,
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),

        // ============================================
        // صور كل نوع علف منظمة تحت اسمه
        // ============================================
        ...feedTypesWithImages.map((feedType) {
          final color = _FeedColors.getFeedTypeColor(feedType.type);
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // اسم نوع العلف مع نقطة لونية
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Row(
                  children: [
                    Container(
                      width: 10,
                      height: 10,
                      decoration: BoxDecoration(
                        color: color,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      feedType.displayName,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: color,
                      ),
                    ),
                  ],
                ),
              ),
              // صور هذا النوع
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: feedType.images.map((imagePath) {
                  final imageUrl = '$_kBaseUrl$imagePath';
                  return _buildImageThumbnail(
                    context: context,
                    imageUrl: imageUrl,
                    borderColor: color.withOpacity(0.25),
                    shadowColor: color.withOpacity(0.10),
                  );
                }).toList(),
              ),
              const SizedBox(height: 18),
            ],
          );
        }),

        // ============================================
        // صور الشركة الإضافية (لو موجودة)
        // ============================================
        if (companyExtraImages.isNotEmpty) ...[
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: companyExtraImages.map((imagePath) {
              final imageUrl = '$_kBaseUrl$imagePath';
              return _buildImageThumbnail(
                context: context,
                imageUrl: imageUrl,
                borderColor: Colors.grey.shade300,
                shadowColor: Colors.black.withOpacity(0.05),
              );
            }).toList(),
          ),
          const SizedBox(height: 18),
        ],
      ],
    );
  }

  /// thumbnail صورة واحدة قابلة للضغط للتكبير
  Widget _buildImageThumbnail({
    required BuildContext context,
    required String imageUrl,
    required Color borderColor,
    required Color shadowColor,
  }) {
    return InkWell(
      onTap: () => _showFullScreenImage(context, imageUrl),
      borderRadius: BorderRadius.circular(12),
      child: Container(
        width: 90,
        height: 90,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: borderColor),
          boxShadow: [
            BoxShadow(
              color: shadowColor,
              blurRadius: 5,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: Image.network(
            imageUrl,
            fit: BoxFit.cover,
            loadingBuilder: (context, child, progress) {
              if (progress == null) return child;
              return const Center(
                child: SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: _FeedColors.primary,
                  ),
                ),
              );
            },
            errorBuilder: (context, error, stack) => const Icon(
              Icons.broken_image_outlined,
              color: Colors.grey,
              size: 30,
            ),
          ),
        ),
      ),
    );
  }

  // ============================================================
  // عرض الصورة بكامل الشاشة
  // ============================================================
  void _showFullScreenImage(BuildContext context, String imageUrl) {
    showDialog(
      context: context,
      builder: (context) => Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: EdgeInsets.zero,
        child: Stack(
          alignment: Alignment.center,
          children: [
            GestureDetector(
              onTap: () => Navigator.pop(context),
              child: Container(
                width: double.infinity,
                height: double.infinity,
                color: Colors.black.withOpacity(0.9),
                child: InteractiveViewer(
                  child: Image.network(
                    imageUrl,
                    fit: BoxFit.contain,
                    errorBuilder: (context, error, stack) => const Center(
                      child: Icon(
                        Icons.broken_image,
                        color: Colors.white,
                        size: 50,
                      ),
                    ),
                  ),
                ),
              ),
            ),
            Positioned(
              top: 40,
              right: 20,
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.black.withOpacity(0.5),
                  shape: BoxShape.circle,
                ),
                child: IconButton(
                  icon: const Icon(Icons.close, color: Colors.white, size: 24),
                  onPressed: () => Navigator.pop(context),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ============================================================
  // قسم تفاصيل واحد (عنوان + محتوى)
  // ============================================================
  Widget _buildDetailSection({
    required IconData icon,
    required Color iconColor,
    required String title,
    required List<Widget> children,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, size: 18, color: iconColor),
            const SizedBox(width: 8),
            Text(
              title,
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.bold,
                color: iconColor,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: const Color(0xFFF8F9FA),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: const Color(0xFFF0F0F0)),
          ),
          child: Column(children: children),
        ),
        const SizedBox(height: 16),
      ],
    );
  }

  // ============================================================
  // عنصر معلومة بسيط
  // ============================================================
  Widget _buildInfoTile({required IconData icon, required String text}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Icon(icon, size: 16, color: const Color(0xFF999999)),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(fontSize: 14, color: Color(0xFF555555)),
            ),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // عنصر قابل للضغط
  // ============================================================
  Widget _buildActionTile({
    required IconData icon,
    required Color iconColor,
    required String text,
    required IconData actionIcon,
    required Color actionColor,
    required VoidCallback onTap,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 4),
          child: Row(
            children: [
              Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  color: iconColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(icon, size: 16, color: iconColor),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  text,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: Color(0xFF333333),
                  ),
                ),
              ),
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: actionColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(actionIcon, size: 16, color: actionColor),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ============================================================
  // دوال التاريخ
  // ============================================================
  String _formatDate(DateTime? date) {
    if (date == null) return '-';
    return DateFormat('d/M/yyyy').format(date);
  }

  String _formatDateFull(DateTime? date) {
    if (date == null) return '-';
    try {
      return DateFormat('d/M/yyyy - h:mm a', 'ar').format(date);
    } catch (_) {
      return DateFormat('d/M/yyyy - h:mm a').format(date);
    }
  }

  String _formatPriceDate(String dateStr) {
    try {
      final date = DateTime.parse(dateStr);
      return DateFormat('d/M/yyyy').format(date);
    } catch (_) {
      return dateStr;
    }
  }

  // ============================================================
  // دوال الروابط والاتصال
  // ============================================================
  Future<void> _launchPhone(String phone) async {
    final uri = Uri.parse('tel:$phone');
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    }
  }

  Future<void> _launchUrl(String url) async {
    final uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  IconData _getLinkIcon(String link) {
    final lower = link.toLowerCase();
    if (lower.contains('facebook') || lower.contains('fb.com')) {
      return Icons.facebook_rounded;
    }
    if (lower.contains('whatsapp') || lower.contains('wa.me')) {
      return Icons.chat_rounded;
    }
    if (lower.contains('instagram')) return Icons.camera_alt_rounded;
    if (lower.contains('youtube')) return Icons.play_circle_rounded;
    if (lower.contains('twitter') || lower.contains('x.com')) {
      return Icons.alternate_email_rounded;
    }
    return Icons.link_rounded;
  }

  Color _getLinkColor(String link) {
    final lower = link.toLowerCase();
    if (lower.contains('facebook') || lower.contains('fb.com')) {
      return const Color(0xFF1877F2);
    }
    if (lower.contains('whatsapp') || lower.contains('wa.me')) {
      return const Color(0xFF25D366);
    }
    if (lower.contains('instagram')) return const Color(0xFFE4405F);
    if (lower.contains('youtube')) return const Color(0xFFFF0000);
    if (lower.contains('twitter') || lower.contains('x.com')) {
      return const Color(0xFF1DA1F2);
    }
    return const Color(0xFF2196F3);
  }

  String _getLinkLabel(String link) {
    final lower = link.toLowerCase();
    if (lower.contains('facebook') || lower.contains('fb.com')) {
      return 'فيسبوك';
    }
    if (lower.contains('whatsapp') || lower.contains('wa.me')) {
      return 'واتساب';
    }
    if (lower.contains('instagram')) return 'انستجرام';
    if (lower.contains('youtube')) return 'يوتيوب';
    if (lower.contains('twitter') || lower.contains('x.com')) {
      return 'تويتر';
    }
    return link;
  }
}

// ============================================================
// Bottom Sheet سجل أسعار شركة العلف
// ============================================================
class _FeedPriceHistorySheet extends StatelessWidget {
  final String companyName;
  final List<FeedCompany> history;

  const _FeedPriceHistorySheet({
    required this.companyName,
    required this.history,
  });

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      initialChildSize: 0.7,
      minChildSize: 0.35,
      maxChildSize: 0.95,
      builder: (_, scrollCtrl) => Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(24),
            topRight: Radius.circular(24),
          ),
        ),
        child: Column(
          children: [
            // المقبض
            Container(
              margin: const EdgeInsets.only(top: 10),
              width: 40,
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
                  const Text('🌾', style: TextStyle(fontSize: 22)),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'سجل أسعار $companyName',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: _FeedColors.textDark,
                      ),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: _FeedColors.primary.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      '${history.length} سجل',
                      style: const TextStyle(
                        fontSize: 12,
                        color: _FeedColors.primary,
                        fontWeight: FontWeight.w600,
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
                          color: _FeedColors.textLight,
                        ),
                      ),
                    )
                  : ListView.separated(
                      controller: scrollCtrl,
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      itemCount: history.length,
                      separatorBuilder: (_, _) =>
                          const Divider(height: 1, indent: 20, endIndent: 20),
                      itemBuilder: (_, index) => _historyRow(history[index]),
                    ),
            ),
          ],
        ),
      ),
    );
  }

  // ============================================================
  // صف واحد في سجل الأسعار
  // ============================================================
  Widget _historyRow(FeedCompany item) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // التاريخ
          Row(
            children: [
              const Icon(
                Icons.calendar_today_rounded,
                size: 14,
                color: _FeedColors.textLight,
              ),
              const SizedBox(width: 6),
              Text(
                _formatDate(item.createdAt),
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: _FeedColors.textDark,
                ),
              ),
              const SizedBox(width: 8),
              Text(
                _dayName(item.createdAt),
                style: const TextStyle(
                  fontSize: 11,
                  color: _FeedColors.textLight,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          // أنواع العلف وأسعارها في هذا اليوم
          ...item.feedTypes.map((feedType) {
            final color = _FeedColors.getFeedTypeColor(feedType.type);
            return Padding(
              padding: const EdgeInsets.only(right: 20, bottom: 4),
              child: Row(
                children: [
                  Container(
                    width: 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: color,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    feedType.displayName,
                    style: TextStyle(
                      fontSize: 13,
                      color: color,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const Spacer(),
                  Text(
                    '${NumberFormat('#,###').format(feedType.price)} جنيه',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: color,
                    ),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }

  // ============================================================
  // دوال التاريخ
  // ============================================================
  String _formatDate(DateTime? date) {
    if (date == null) return '-';
    return DateFormat('d/M/yyyy').format(date);
  }

  String _dayName(DateTime? date) {
    if (date == null) return '';
    try {
      return DateFormat('EEEE', 'ar').format(date);
    } catch (_) {
      return '';
    }
  }
}
