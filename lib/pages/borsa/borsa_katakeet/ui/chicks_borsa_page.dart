// ============================================================
// صفحة بورصة الكتاكيت - Chicks Borsa Page
// ============================================================
// تعرض قائمة شركات الكتاكيت مع أسعارها
// عند الضغط على بطاقة شركة: تُفتح صفحة التفاصيل
// تحتوي على زر سجل الأسعار لكل شركة
// تدعم السحب للتحديث و حالات التحميل والخطأ
// ============================================================

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';
import '../controllers/chick_company_controller.dart';
import '../models/chick_company_model.dart';
import '../../../ads/inline_ads_banner.dart';

/// عنوان الـ Backend الأساسي لبناء روابط الصور
const String _kBaseUrl = 'http://10.0.2.2:3000';

/// صفحة بورصة الكتاكيت الرئيسية
class ChicksBorsaPage extends StatelessWidget {
  const ChicksBorsaPage({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => ChickCompanyController(),
      child: const _ChicksBorsaView(),
    );
  }
}

/// الواجهة الداخلية لبورصة الكتاكيت
class _ChicksBorsaView extends StatelessWidget {
  const _ChicksBorsaView();

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<ChickCompanyController>();

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        title: const Text(
          'بورصة الكتاكيت',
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

  /// بناء المحتوى الرئيسي حسب حالة الكنترولر
  Widget _buildBody(BuildContext context, ChickCompanyController controller) {
    // حالة التحميل الأولي
    if (controller.isLoading && controller.companies.isEmpty) {
      return const Center(child: CircularProgressIndicator(strokeWidth: 2.5));
    }

    // حالة الخطأ
    if (controller.hasError) {
      return _buildError(controller);
    }

    // لا توجد بيانات
    if (controller.isLoaded && controller.companies.isEmpty) {
      return _buildEmpty(controller);
    }

    // عرض قائمة الشركات
    return _buildList(context, controller);
  }

  // ============================================================
  // حالة الخطأ
  // ============================================================
  Widget _buildError(ChickCompanyController controller) {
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
  Widget _buildEmpty(ChickCompanyController controller) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.inbox_rounded, size: 48, color: Colors.grey.shade300),
          const SizedBox(height: 12),
          Text(
            'لا توجد شركات متاحة',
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
  // قائمة الشركات
  // ============================================================
  Widget _buildList(BuildContext context, ChickCompanyController controller) {
    return RefreshIndicator(
      onRefresh: () => controller.refresh(),
      child: ListView.builder(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        itemCount: controller.companies.length + 1,
        itemBuilder: (context, index) {
          // آخر عنصر = بانر الإعلانات
          if (index == controller.companies.length) {
            return const InlineAdsBanner();
          }
          final company = controller.companies[index];
          return _buildCompanyCard(context, controller, company);
        },
      ),
    );
  }

  // ============================================================
  // بطاقة شركة واحدة
  // ============================================================
  Widget _buildCompanyCard(
    BuildContext context,
    ChickCompanyController controller,
    ChickCompany company,
  ) {
    return GestureDetector(
      // عند الضغط على البطاقة → فتح صفحة التفاصيل
      onTap: () => _openCompanyDetails(context, controller, company),
      child: Container(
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
                  // الصف العلوي: أيقونة + اسم الشركة + التاريخ
                  // ============================================
                  Row(
                    children: [
                      // لوجو الشركة: صورتها الأولى لو موجودة، وإلا أيقونة الكتكوت
                      _buildCompanyAvatar(
                        imageUrl: company.images.isNotEmpty
                            ? '$_kBaseUrl${company.images.first}'
                            : null,
                        size: 48,
                        borderRadius: 12,
                        emojiFontSize: 26,
                      ),
                      const SizedBox(width: 12),
                      // اسم الشركة + التاريخ
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              company.companyName,
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF1a1a2e),
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              _formatDate(
                                company.updatedAt ?? company.createdAt,
                              ),
                              style: const TextStyle(
                                fontSize: 12,
                                color: Color(0xFFAAAAAA),
                              ),
                            ),
                          ],
                        ),
                      ),
                      // سعر الكتكوت
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFF4CAF50).withOpacity(0.1),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Column(
                          children: [
                            Text(
                              company.chickPrice.toStringAsFixed(0),
                              style: const TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF4CAF50),
                              ),
                            ),
                            const Text(
                              'جنيه',
                              style: TextStyle(
                                fontSize: 10,
                                color: Color(0xFF4CAF50),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 12),

                  // ============================================
                  // معلومات مختصرة: العنوان + عدد الأرقام
                  // ============================================
                  Row(
                    children: [
                      // العنوان
                      if (company.contact.address.isNotEmpty) ...[
                        Icon(
                          Icons.location_on_outlined,
                          size: 14,
                          color: Colors.grey.shade400,
                        ),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            company.contact.address,
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.grey.shade500,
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
                          color: Colors.grey.shade400,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          '${company.contact.phones.length} رقم',
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey.shade500,
                          ),
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            ),

            // ============================================
            // زر سجل الأسعار + زر التفاصيل
            // ============================================
            Container(
              decoration: const BoxDecoration(
                color: Color(0xFFF8F9FA),
                borderRadius: BorderRadius.only(
                  bottomLeft: Radius.circular(14),
                  bottomRight: Radius.circular(14),
                ),
                border: Border(top: BorderSide(color: Color(0xFFF0F0F0))),
              ),
              child: Row(
                children: [
                  // زر سجل الأسعار
                  Expanded(
                    child: InkWell(
                      onTap: () => _openPriceHistory(
                        context,
                        controller,
                        company.companyName,
                      ),
                      borderRadius: const BorderRadius.only(
                        bottomLeft: Radius.circular(14),
                      ),
                      child: const Padding(
                        padding: EdgeInsets.symmetric(vertical: 12),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.history,
                              size: 16,
                              color: Color(0xFF888888),
                            ),
                            SizedBox(width: 6),
                            Text(
                              'سجل الأسعار',
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: Color(0xFF888888),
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
                    height: 30,
                    color: const Color(0xFFE8E8E8),
                  ),
                  // زر التفاصيل
                  Expanded(
                    child: InkWell(
                      onTap: () =>
                          _openCompanyDetails(context, controller, company),
                      borderRadius: const BorderRadius.only(
                        bottomRight: Radius.circular(14),
                      ),
                      child: const Padding(
                        padding: EdgeInsets.symmetric(vertical: 12),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.info_outline_rounded,
                              size: 16,
                              color: Color(0xFF2196F3),
                            ),
                            SizedBox(width: 6),
                            Text(
                              'التفاصيل',
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: Color(0xFF2196F3),
                              ),
                            ),
                            SizedBox(width: 4),
                            Icon(
                              Icons.chevron_left,
                              size: 16,
                              color: Color(0xFFBBBBBB),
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
  // فتح صفحة تفاصيل الشركة (Bottom Sheet)
  // ============================================================
  void _openCompanyDetails(
    BuildContext context,
    ChickCompanyController controller,
    ChickCompany company,
  ) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => DraggableScrollableSheet(
        initialChildSize: 0.75,
        minChildSize: 0.4,
        maxChildSize: 0.95,
        builder: (context, scrollCtrl) => Container(
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(20),
              topRight: Radius.circular(20),
            ),
          ),
          child: Column(
            children: [
              // ============================================
              // المقبض
              // ============================================
              Container(
                margin: const EdgeInsets.only(top: 10),
                width: 36,
                height: 4,
                decoration: BoxDecoration(
                  color: const Color(0xFFDDDDDD),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),

              // ============================================
              // المحتوى القابل للتمرير
              // ============================================
              Expanded(
                child: ListView(
                  controller: scrollCtrl,
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 30),
                  children: [
                    // ============================================
                    // رأس الصفحة: اسم الشركة + السعر
                    // ============================================
                    Row(
                      children: [
                        // لوجو الشركة في التفاصيل: صورتها الأولى لو موجودة
                        _buildCompanyAvatar(
                          imageUrl: company.images.isNotEmpty
                              ? '$_kBaseUrl${company.images.first}'
                              : null,
                          size: 56,
                          borderRadius: 14,
                          emojiFontSize: 30,
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                company.companyName,
                                style: const TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xFF1a1a2e),
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'آخر تحديث: ${_formatDate(company.updatedAt ?? company.createdAt)}',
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

                    const SizedBox(height: 20),

                    // ============================================
                    // بطاقة السعر
                    // ============================================
                    Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [Color(0xFF4CAF50), Color(0xFF66BB6A)],
                          begin: Alignment.topRight,
                          end: Alignment.bottomLeft,
                        ),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(
                            Icons.monetization_on_rounded,
                            color: Colors.white,
                            size: 28,
                          ),
                          const SizedBox(width: 12),
                          Column(
                            children: [
                              const Text(
                                'سعر الكتكوت',
                                style: TextStyle(
                                  fontSize: 14,
                                  color: Colors.white70,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                '${company.chickPrice.toStringAsFixed(0)} جنيه',
                                style: const TextStyle(
                                  fontSize: 28,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 20),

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
                    // أرقام الهاتف الرئيسية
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
                    // الصور (من الصورة الثانية فأكثر - الأولى للوجو)
                    // ============================================
                    if (company.images.length > 1)
                      _buildImagesSection(
                        context,
                        company.images.skip(1).toList(),
                      ),

                    // ============================================
                    // تاريخ آخر تحديث فقط
                    // ============================================
                    if (company.updatedAt != null)
                      Padding(
                        padding: const EdgeInsets.only(top: 10, bottom: 20),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.update_rounded,
                              size: 14,
                              color: Colors.grey.shade400,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              'آخر تحديث: ${_formatDateFull(company.updatedAt)}',
                              style: TextStyle(
                                fontSize: 13,
                                color: Colors.grey.shade500,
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
      ),
    );
  }

  // ============================================================
  // أفاتار الشركة: صورتها الأولى لو موجودة وإلا أيقونة الكتكوت
  // ============================================================
  Widget _buildCompanyAvatar({
    required String? imageUrl,
    required double size,
    required double borderRadius,
    required double emojiFontSize,
  }) {
    // لو في صورة → اعرضها
    if (imageUrl != null) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(borderRadius),
        child: Image.network(
          imageUrl,
          width: size,
          height: size,
          fit: BoxFit.cover,
          // لو الصورة بتتحمل يعرض مؤشر دائري صغير
          loadingBuilder: (context, child, progress) {
            if (progress == null) return child;
            return Container(
              width: size,
              height: size,
              decoration: BoxDecoration(
                color: const Color(0xFFF0F0F0),
                borderRadius: BorderRadius.circular(borderRadius),
              ),
              child: const Center(
                child: SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
              ),
            );
          },
          // لو الصورة فشلت → ارجع للكتكوت 🐣
          errorBuilder: (context, error, stack) =>
              _buildChickEmoji(size, borderRadius, emojiFontSize),
        ),
      );
    }

    // لو مفيش صورة → الكتكوت 🐣
    return _buildChickEmoji(size, borderRadius, emojiFontSize);
  }

  /// مربع الكتكوت الافتراضي
  Widget _buildChickEmoji(
    double size,
    double borderRadius,
    double emojiFontSize,
  ) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: const Color(0xFFFFF3E0),
        borderRadius: BorderRadius.circular(borderRadius),
      ),
      child: Center(
        child: Text('🐣', style: TextStyle(fontSize: emojiFontSize)),
      ),
    );
  }

  // ============================================================
  // قسم الصور - يعرض الصور كمصغرات (بطاقات صغيرة)
  // ============================================================
  Widget _buildImagesSection(BuildContext context, List<String> images) {
    final imageUrls = images.map((path) => '$_kBaseUrl$path').toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: const [
            Icon(
              Icons.photo_library_rounded,
              size: 18,
              color: Color(0xFF9C27B0),
            ),
            SizedBox(width: 8),
            Text(
              'الصور',
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.bold,
                color: Color(0xFF9C27B0),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: imageUrls.map((url) {
            return InkWell(
              onTap: () => _showFullScreenImage(context, url),
              borderRadius: BorderRadius.circular(12),
              child: Container(
                width: 90,
                height: 90,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.grey.shade200),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.04),
                      blurRadius: 4,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Image.network(
                    url,
                    fit: BoxFit.cover,
                    loadingBuilder: (context, child, progress) {
                      if (progress == null) return child;
                      return const Center(
                        child: SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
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
          }).toList(),
        ),
        const SizedBox(height: 20),
      ],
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
        // عنوان القسم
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
        // محتوى القسم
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
  // عنصر معلومة بسيط (أيقونة + نص)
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
  // عنصر قابل للضغط (أيقونة + نص + زر إجراء)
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
              // أيقونة العنصر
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
              // النص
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
              // زر الإجراء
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
  // فتح سجل الأسعار (Bottom Sheet)
  // ============================================================
  void _openPriceHistory(
    BuildContext context,
    ChickCompanyController controller,
    String companyName,
  ) {
    // جلب السجل المحفوظ محلياً لهذه الشركة
    final history = controller.getHistoryForCompany(companyName);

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
                    const Text('🐣', style: TextStyle(fontSize: 22)),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'سجل أسعار $companyName',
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
                        color: const Color(0xFF4CAF50).withOpacity(0.1),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        '${history.length} سجل',
                        style: const TextStyle(
                          fontSize: 12,
                          color: Color(0xFF4CAF50),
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
                        'سعر الكتكوت',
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
                        itemBuilder: (_, index) => _historyRow(history[index]),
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
  Widget _historyRow(ChickCompany item) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      child: Row(
        children: [
          // التاريخ
          Expanded(
            flex: 3,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _formatDate(item.createdAt),
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF333333),
                  ),
                ),
                Text(
                  _dayName(item.createdAt),
                  style: const TextStyle(
                    fontSize: 11,
                    color: Color(0xFFAAAAAA),
                  ),
                ),
              ],
            ),
          ),
          // السعر
          Expanded(
            flex: 2,
            child: Text(
              '${item.chickPrice} جنيه',
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Color(0xFF4CAF50),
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
  String _formatDate(DateTime? date) {
    if (date == null) return '-';
    return DateFormat('d/M/yyyy').format(date);
  }

  /// تاريخ كامل: d MMMM yyyy - h:mm a
  String _formatDateFull(DateTime? date) {
    if (date == null) return '-';
    try {
      return DateFormat('d/M/yyyy - h:mm a', 'ar').format(date);
    } catch (_) {
      return DateFormat('d/M/yyyy - h:mm a').format(date);
    }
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

  // ============================================================
  // دوال الروابط والاتصال
  // ============================================================

  /// فتح تطبيق الهاتف للاتصال برقم
  Future<void> _launchPhone(String phone) async {
    final uri = Uri.parse('tel:$phone');
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    }
  }

  /// فتح رابط في المتصفح أو التطبيق المناسب
  Future<void> _launchUrl(String url) async {
    final uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  /// أيقونة الرابط حسب نوعه (فيسبوك، واتساب، إلخ)
  IconData _getLinkIcon(String link) {
    final lower = link.toLowerCase();
    if (lower.contains('facebook') || lower.contains('fb.com')) {
      return Icons.facebook_rounded;
    }
    if (lower.contains('whatsapp') || lower.contains('wa.me')) {
      return Icons.chat_rounded;
    }
    if (lower.contains('instagram')) {
      return Icons.camera_alt_rounded;
    }
    if (lower.contains('youtube')) {
      return Icons.play_circle_rounded;
    }
    if (lower.contains('twitter') || lower.contains('x.com')) {
      return Icons.alternate_email_rounded;
    }
    return Icons.link_rounded;
  }

  /// لون الرابط حسب نوعه
  Color _getLinkColor(String link) {
    final lower = link.toLowerCase();
    if (lower.contains('facebook') || lower.contains('fb.com')) {
      return const Color(0xFF1877F2);
    }
    if (lower.contains('whatsapp') || lower.contains('wa.me')) {
      return const Color(0xFF25D366);
    }
    if (lower.contains('instagram')) {
      return const Color(0xFFE4405F);
    }
    if (lower.contains('youtube')) {
      return const Color(0xFFFF0000);
    }
    if (lower.contains('twitter') || lower.contains('x.com')) {
      return const Color(0xFF1DA1F2);
    }
    return const Color(0xFF2196F3);
  }

  /// اسم الرابط المعروض حسب نوعه
  String _getLinkLabel(String link) {
    final lower = link.toLowerCase();
    if (lower.contains('facebook') || lower.contains('fb.com')) {
      return 'فيسبوك';
    }
    if (lower.contains('whatsapp') || lower.contains('wa.me')) {
      return 'واتساب';
    }
    if (lower.contains('instagram')) {
      return 'انستجرام';
    }
    if (lower.contains('youtube')) {
      return 'يوتيوب';
    }
    if (lower.contains('twitter') || lower.contains('x.com')) {
      return 'تويتر';
    }
    return link;
  }
}
