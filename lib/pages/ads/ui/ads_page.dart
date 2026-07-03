// ============================================================
// صفحة عرض الإعلانات - Ads Listing Page
// ============================================================
// تعرض الإعلانات في ListView بكروت مرتبة حسب الـ position
// تتعامل مع حالات التحميل والخطأ
// عند الضغط على كارد يفتح صفحة تفاصيل الإعلان
// ============================================================

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../controllers/ad_controller.dart';
import '../models/ad_model.dart';
import 'ad_detail_page.dart';
import 'contact_ad_page.dart';

/// صفحة عرض جميع الإعلانات
/// تستخدم ChangeNotifierProvider لإدارة حالة البيانات
class AdsPage extends StatelessWidget {
  const AdsPage({super.key});

  @override
  Widget build(BuildContext context) {
    // لف الصفحة بـ Provider عشان الكنترولر يكون متاح لكل الـ Widgets
    return ChangeNotifierProvider(
      // إنشاء الكنترولر - هيجلب البيانات تلقائياً
      create: (_) => AdController(),
      child: const _AdsPageContent(),
    );
  }
}

/// محتوى صفحة الإعلانات (منفصلة عشان الـ Provider يشتغل صح)
class _AdsPageContent extends StatelessWidget {
  const _AdsPageContent();

  @override
  Widget build(BuildContext context) {
    // RTL محدد على مستوى التطبيق كامل في main.dart - مش محتاج Directionality هنا
    return Scaffold(
      // لون خلفية متدرج فاتح
      backgroundColor: const Color(0xFFF0F4F8),
      body: SafeArea(
        child: Column(
          children: [
            // ============================================================
            // الهيدر العلوي
            // ============================================================
            _buildHeader(context),

            // ============================================================
            // محتوى الصفحة (القائمة أو حالة التحميل أو الخطأ)
            // ============================================================
            Expanded(
              child: Consumer<AdController>(
                builder: (context, controller, child) {
                  // حالة التحميل - عرض مؤشر تحميل
                  if (controller.isLoading) {
                    return _buildLoadingState();
                  }

                  // حالة الخطأ - عرض رسالة خطأ مع زر إعادة المحاولة
                  if (controller.hasError) {
                    return _buildErrorState(context, controller);
                  }

                  // حالة النجاح - عرض القائمة
                  if (controller.isLoaded) {
                    return _buildAdsList(context, controller);
                  }

                  // حالة ابتدائية (مش المفروض نوصل هنا)
                  return const SizedBox.shrink();
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ============================================================
  // الهيدر العلوي مع عنوان الصفحة وزر الرجوع - تصميم عصري
  // ============================================================
  Widget _buildHeader(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFF0F2027), Color(0xFF203A43), Color(0xFF2C5364)],
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
        ),
      ),
      child: Stack(
        children: [
          // دوائر زخرفية في الخلفية
          Positioned(
            top: -20,
            left: -20,
            child: Container(
              width: 100,
              height: 100,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withOpacity(0.05),
              ),
            ),
          ),
          Positioned(
            bottom: 10,
            left: 60,
            child: Container(
              width: 60,
              height: 60,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withOpacity(0.04),
              ),
            ),
          ),
          Positioned(
            top: 10,
            right: 100,
            child: Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.amber.withOpacity(0.12),
              ),
            ),
          ),
          // المحتوى الرئيسي
          SafeArea(
            bottom: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(8, 8, 16, 20),
              child: Row(
                children: [
                  // زر الرجوع
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(
                      Icons.arrow_back_ios_new_rounded,
                      color: Colors.white,
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 4),
                  // أيقونة مميزة بخلفية ذهبية شفافة
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: Colors.amber.withOpacity(0.18),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: Colors.amber.withOpacity(0.3),
                        width: 1,
                      ),
                    ),
                    child: const Icon(
                      Icons.local_offer_rounded,
                      color: Colors.amberAccent,
                      size: 24,
                    ),
                  ),
                  const SizedBox(width: 14),
                  // العنوان والوصف
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'العروض والإعلانات',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 20,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 0.3,
                          ),
                        ),
                        SizedBox(height: 2),
                        Text(
                          'تصفح أحدث الفرص في السوق',
                          style: TextStyle(
                            color: Colors.white60,
                            fontSize: 12.5,
                            fontWeight: FontWeight.w400,
                          ),
                        ),
                      ],
                    ),
                  ),
                  // زر التحديث
                  Consumer<AdController>(
                    builder: (context, controller, _) {
                      return Container(
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: Colors.white.withOpacity(0.15),
                          ),
                        ),
                        child: IconButton(
                          onPressed: controller.isRefreshing
                              ? null
                              : () => controller.refresh(),
                          icon: controller.isRefreshing
                              ? const SizedBox(
                                  width: 18,
                                  height: 18,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    valueColor: AlwaysStoppedAnimation<Color>(
                                      Colors.amberAccent,
                                    ),
                                  ),
                                )
                              : const Icon(
                                  Icons.refresh_rounded,
                                  color: Colors.amberAccent,
                                  size: 20,
                                ),
                          tooltip: 'تحديث',
                          padding: const EdgeInsets.all(8),
                          constraints: const BoxConstraints(
                            minWidth: 40,
                            minHeight: 40,
                          ),
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
          // شكل موجي في أسفل الهيدر
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: ClipPath(
              clipper: _WaveClipper(),
              child: Container(height: 20, color: const Color(0xFFF0F4F8)),
            ),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // حالة التحميل - شكل مؤقت جميل (Shimmer Effect)
  // ============================================================
  Widget _buildLoadingState() {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: 4, // 4 كروت وهمية أثناء التحميل
      itemBuilder: (context, index) {
        return Container(
          margin: const EdgeInsets.only(bottom: 16),
          height: 200,
          decoration: BoxDecoration(
            // لون رمادي فاتح مع تأثير وميض
            color: Colors.grey.shade200,
            borderRadius: BorderRadius.circular(20),
          ),
          child: const Center(
            child: CircularProgressIndicator(
              valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF1565C0)),
            ),
          ),
        );
      },
    );
  }

  // ============================================================
  // حالة الخطأ - رسالة واضحة مع زر إعادة المحاولة
  // ============================================================
  Widget _buildErrorState(BuildContext context, AdController controller) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // أيقونة خطأ كبيرة
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: Colors.red.shade50,
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.wifi_off_rounded,
                size: 64,
                color: Colors.red.shade300,
              ),
            ),
            const SizedBox(height: 24),
            // عنوان الخطأ
            const Text(
              'حدث خطأ',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: Color(0xFF2D3748),
              ),
            ),
            const SizedBox(height: 12),
            // رسالة الخطأ التفصيلية
            Text(
              controller.errorMessage,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 15,
                color: Colors.grey.shade600,
                height: 1.5,
              ),
            ),
            const SizedBox(height: 32),
            // زر إعادة المحاولة
            ElevatedButton.icon(
              onPressed: () => controller.fetchAds(),
              icon: const Icon(Icons.refresh),
              label: const Text(
                'إعادة المحاولة',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF1565C0),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(
                  horizontal: 32,
                  vertical: 14,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
                elevation: 4,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ============================================================
  // قائمة الإعلانات - كروت مرتبة حسب الـ position
  // ============================================================
  Widget _buildAdsList(BuildContext context, AdController controller) {
    // لو مفيش إعلانات
    if (controller.ads.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.campaign_outlined, size: 64, color: Colors.grey),
            const SizedBox(height: 16),
            const Text(
              'لا توجد إعلانات حالياً',
              style: TextStyle(fontSize: 18, color: Colors.grey),
            ),
            const SizedBox(height: 24),
            // بطاقة التواصل حتى لو مفيش إعلانات
            _buildContactCard(context),
          ],
        ),
      );
    }

    // قائمة الإعلانات مع دعم السحب للتحديث
    // +1 عشان بطاقة التواصل في الآخر
    return RefreshIndicator(
      onRefresh: () => controller.refresh(),
      color: const Color(0xFF1565C0),
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        physics: const AlwaysScrollableScrollPhysics(
          parent: BouncingScrollPhysics(),
        ),
        itemCount: controller.ads.length + 1,
        itemBuilder: (context, index) {
          // آخر عنصر = بطاقة التواصل
          if (index == controller.ads.length) {
            return _buildContactCard(context);
          }
          final ad = controller.ads[index];
          return _buildAdCard(context, ad, index);
        },
      ),
    );
  }

  /// بطاقة تواصل ثابتة في نهاية القائمة
  Widget _buildContactCard(BuildContext context) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const ContactAdPage()),
        );
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Color(0xFF1A237E), Color(0xFF283593), Color(0xFF3949AB)],
            begin: Alignment.topRight,
            end: Alignment.bottomLeft,
          ),
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF1A237E).withOpacity(0.2),
              blurRadius: 16,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Row(
            children: [
              // أيقونة
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.15),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.ads_click_rounded,
                  size: 28,
                  color: Colors.white,
                ),
              ),
              const SizedBox(width: 16),
              // النصوص
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'مساحة إعلانية متاحة',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'تواصل معنا لعرض إعلانك هنا',
                      style: TextStyle(
                        color: Colors.white.withOpacity(0.75),
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),
              // سهم
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.amber.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(
                  Icons.arrow_forward_ios_rounded,
                  color: Colors.amberAccent,
                  size: 16,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ============================================================
  // كارد إعلان واحد - تصميم Premium
  // ============================================================
  Widget _buildAdCard(BuildContext context, Ad ad, int index) {
    // ألوان مختلفة حسب نوع الإعلان عشان يكون التصميم متنوع
    final typeColor = _getAdTypeColor(ad.adType);

    return GestureDetector(
      // عند الضغط - الانتقال لصفحة التفاصيل
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => AdDetailPage(ad: ad)),
        );
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          // ظل ناعم يعطي إحساس بالعمق
          boxShadow: [
            BoxShadow(
              color: typeColor.withOpacity(0.15),
              blurRadius: 20,
              offset: const Offset(0, 8),
            ),
            BoxShadow(
              color: Colors.grey.withOpacity(0.08),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ============================================================
              // الصورة العلوية مع طبقة متدرجة وباج نوع الإعلان
              // ============================================================
              _buildCardImage(ad, typeColor),

              // ============================================================
              // البيانات السفلية (العنوان، الشركة، التاريخ)
              // ============================================================
              _buildCardContent(ad, typeColor),
            ],
          ),
        ),
      ),
    );
  }

  /// الصورة العلوية في الكارد
  Widget _buildCardImage(Ad ad, Color typeColor) {
    return SizedBox(
      height: 180,
      width: double.infinity,
      child: Stack(
        fit: StackFit.expand,
        children: [
          // الصورة - لو موجودة نحملها من السيرفر، لو لا نعرض لون
          if (ad.firstImageUrl != null)
            Image.network(
              ad.firstImageUrl!,
              fit: BoxFit.cover,
              // مؤشر تحميل أثناء تحميل الصورة
              loadingBuilder: (context, child, loadingProgress) {
                if (loadingProgress == null) return child;
                return Container(
                  color: typeColor.withOpacity(0.1),
                  child: Center(
                    child: CircularProgressIndicator(
                      valueColor: AlwaysStoppedAnimation<Color>(typeColor),
                    ),
                  ),
                );
              },
              // لو الصورة فشلت في التحميل نعرض أيقونة بديلة
              errorBuilder: (context, error, stackTrace) {
                return _buildImagePlaceholder(typeColor);
              },
            )
          else
            _buildImagePlaceholder(typeColor),

          // طبقة متدرجة شفافة فوق الصورة عشان النص يبان
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Colors.transparent, Colors.black.withOpacity(0.6)],
              ),
            ),
          ),

          // باج نوع الإعلان (أعلى يمين)
          Positioned(
            top: 12,
            right: 12,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
              decoration: BoxDecoration(
                color: typeColor,
                borderRadius: BorderRadius.circular(20),
                // ظل ناعم على الباج
                boxShadow: [
                  BoxShadow(
                    color: typeColor.withOpacity(0.4),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    _getAdTypeIcon(ad.adType),
                    color: Colors.white,
                    size: 14,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    ad.adType,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
          ),

          // رقم الترتيب (أعلى يسار)
          Positioned(
            top: 12,
            left: 12,
            child: Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.9),
                shape: BoxShape.circle,
              ),
              child: Center(
                child: Text(
                  '${ad.position}',
                  style: TextStyle(
                    color: typeColor,
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// محتوى الكارد السفلي
  Widget _buildCardContent(Ad ad, Color typeColor) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // عنوان الإعلان
          Text(
            ad.title,
            style: const TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.bold,
              color: Color(0xFF2D3748),
            ),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),

          // اسم الشركة (لو موجود)
          if (ad.companyName != null && ad.companyName!.isNotEmpty) ...[
            const SizedBox(height: 6),
            Row(
              children: [
                Icon(Icons.business, size: 16, color: typeColor),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    ad.companyName!,
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.grey.shade600,
                      fontWeight: FontWeight.w500,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ],

          const SizedBox(height: 10),

          // الصف السفلي: العنوان + التاريخ
          Row(
            children: [
              // العنوان
              if (ad.contact.address.isNotEmpty) ...[
                Icon(Icons.location_on, size: 14, color: Colors.grey.shade500),
                const SizedBox(width: 4),
                Expanded(
                  child: Text(
                    ad.contact.address,
                    style: TextStyle(fontSize: 12, color: Colors.grey.shade500),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
              // التاريخ المنسق
              if (ad.createdAt != null) ...[
                Icon(Icons.access_time, size: 14, color: Colors.grey.shade500),
                const SizedBox(width: 4),
                Text(
                  _formatDate(ad.createdAt!),
                  style: TextStyle(fontSize: 12, color: Colors.grey.shade500),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }

  /// صورة بديلة لو الصورة مش متاحة
  Widget _buildImagePlaceholder(Color color) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [color.withOpacity(0.3), color.withOpacity(0.1)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Center(
        child: Icon(Icons.campaign, size: 60, color: color.withOpacity(0.5)),
      ),
    );
  }

  // ============================================================
  // دوال مساعدة
  // ============================================================

  /// تنسيق التاريخ بشكل مقروء
  /// مثال: "٣ مارس ٢٠٢٦"
  String _formatDate(DateTime date) {
    try {
      return DateFormat('d MMM yyyy', 'ar').format(date);
    } catch (_) {
      // لو حصل مشكلة في التنسيق نرجع التاريخ بالشكل العادي
      return '${date.day}/${date.month}/${date.year}';
    }
  }

  /// لون حسب نوع الإعلان
  /// كل نوع إعلان له لون مميز عشان المستخدم يفرق بسرعة
  Color _getAdTypeColor(String adType) {
    switch (adType) {
      case 'علف':
        return const Color(0xFF2E7D32); // أخضر غامق
      case 'أدوية':
        return const Color(0xFF1565C0); // أزرق
      case 'معدات':
        return const Color(0xFFE65100); // برتقالي غامق
      case 'كتاكيت':
        return const Color(0xFFF9A825); // أصفر ذهبي
      case 'وظائف':
        return const Color(0xFF6A1B9A); // بنفسجي
      case 'تجهيزات':
        return const Color(0xFF00838F); // تيل
      case 'مطهرات':
        return const Color(0xFFC62828); // أحمر
      default:
        return const Color(0xFF455A64); // رمادي غامق للأنواع الأخرى
    }
  }

  /// أيقونة حسب نوع الإعلان
  IconData _getAdTypeIcon(String adType) {
    switch (adType) {
      case 'علف':
        return Icons.grass;
      case 'أدوية':
        return Icons.medical_services;
      case 'معدات':
        return Icons.build;
      case 'كتاكيت':
        return Icons.egg;
      case 'وظائف':
        return Icons.work;
      case 'تجهيزات':
        return Icons.settings;
      case 'مطهرات':
        return Icons.cleaning_services;
      default:
        return Icons.campaign;
    }
  }
}

// ============================================================
// شكل الموجة في أسفل الهيدر
// ============================================================
class _WaveClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    final path = Path();
    path.lineTo(0, 0);
    path.quadraticBezierTo(
      size.width * 0.25,
      size.height,
      size.width * 0.5,
      size.height * 0.5,
    );
    path.quadraticBezierTo(size.width * 0.75, 0, size.width, size.height);
    path.lineTo(size.width, 0);
    path.close();
    return path;
  }

  @override
  bool shouldReclip(_WaveClipper oldClipper) => false;
}
