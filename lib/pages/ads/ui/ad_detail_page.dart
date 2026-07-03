// ============================================================
// صفحة تفاصيل الإعلان - Ad Detail Page
// ============================================================
// تعرض كل تفاصيل الإعلان بشكل مبهر:
// - كاروسل صور مع عرض كامل الشاشة
// - بيانات الإعلان (عنوان، نوع، شركة، وصف)
// - بيانات التواصل (هاتف، واتساب، فيسبوك، إيميل، عنوان)
// - المنتجات / المعدات / أنواع العلف (حسب نوع الإعلان)
// - التواريخ منسقة بالعربي
// ============================================================

import 'package:flutter/material.dart';
import 'package:carousel_slider/carousel_slider.dart';
import 'package:photo_view/photo_view.dart';
import 'package:photo_view/photo_view_gallery.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:intl/intl.dart';
import '../models/ad_model.dart';

/// صفحة تفاصيل إعلان واحد
/// تعرض كل المعلومات بشكل مبهر ومنظم
class AdDetailPage extends StatefulWidget {
  /// الإعلان المراد عرض تفاصيله
  final Ad ad;

  const AdDetailPage({super.key, required this.ad});

  @override
  State<AdDetailPage> createState() => _AdDetailPageState();
}

class _AdDetailPageState extends State<AdDetailPage> {
  /// الصفحة الحالية في كاروسل الصور
  int _currentImageIndex = 0;

  /// عنوان السيرفر لبناء روابط الصور الكاملة
  static const String _baseUrl = 'http://10.0.2.2:3000';

  @override
  Widget build(BuildContext context) {
    // لون حسب نوع الإعلان
    final typeColor = _getAdTypeColor(widget.ad.adType);

    return Scaffold(
      backgroundColor: const Color(0xFFF0F4F8),
      body: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          // ============================================================
          // الهيدر المتحرك (SliverAppBar) مع كاروسل الصور
          // ============================================================
          _buildSliverAppBar(typeColor),

          // ============================================================
          // محتوى الصفحة
          // ============================================================
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // كارد معلومات الإعلان الأساسية
                  _buildInfoCard(typeColor),

                  const SizedBox(height: 16),

                  // كارد الوصف (لو موجود)
                  if (widget.ad.description != null &&
                      widget.ad.description!.isNotEmpty)
                    _buildDescriptionCard(),

                  // كارد المنتجات (أدوية، تجهيزات، مطهرات)
                  if (widget.ad.hasProducts) ...[
                    const SizedBox(height: 16),
                    _buildProductsCard(typeColor),
                  ],

                  // كارد المعدات
                  if (widget.ad.hasItems) ...[
                    const SizedBox(height: 16),
                    _buildItemsCard(typeColor),
                  ],

                  // كارد أنواع العلف
                  if (widget.ad.hasFeedTypes) ...[
                    const SizedBox(height: 16),
                    _buildFeedTypesCard(typeColor),
                  ],

                  // ---- بيانات التواصل في الأسفل ----
                  if (_hasContactInfo()) ...[
                    const SizedBox(height: 16),
                    _buildContactCard(typeColor),
                  ],

                  // ---- آخر تحديث فقط (بنفس ستايل بورصة الكتاكيت) ----
                  _buildLastUpdated(),

                  // مسافة سفلية
                  const SizedBox(height: 32),
                ],
              ),
            ),
          ),
        ],
      ),

      // ============================================================
      // شريط الإجراءات السفلي (اتصال + واتساب)
      // ============================================================
      bottomNavigationBar: _buildBottomActions(typeColor),
    );
  }

  // ============================================================
  // الهيدر المتحرك مع كاروسل الصور
  // ============================================================
  Widget _buildSliverAppBar(Color typeColor) {
    // جمع كل صور الإعلان (الصور الأساسية + صور المنتجات + صور المعدات + صور العلف)
    final allImages = _getAllImages();

    return SliverAppBar(
      // ارتفاع الهيدر الموسع
      expandedHeight: 300,
      // الهيدر يثبت في الأعلى عند التمرير
      pinned: true,
      // ألوان الهيدر المطوي
      backgroundColor: typeColor,
      // زر الرجوع
      leading: Container(
        margin: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: Colors.black.withOpacity(0.3),
          shape: BoxShape.circle,
        ),
        child: IconButton(
          icon: const Icon(
            Icons.arrow_back_ios_new,
            color: Colors.white,
            size: 20,
          ),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      // المحتوى الموسع (كاروسل الصور)
      flexibleSpace: FlexibleSpaceBar(
        background: allImages.isEmpty
            ? _buildNoImagePlaceholder(typeColor)
            : Stack(
                fit: StackFit.expand,
                children: [
                  // كاروسل الصور
                  CarouselSlider.builder(
                    itemCount: allImages.length,
                    itemBuilder: (context, index, realIndex) {
                      final imageUrl = '$_baseUrl${allImages[index]}';
                      return GestureDetector(
                        // عند الضغط على الصورة - فتحها بحجم كامل
                        onTap: () =>
                            _openFullScreenGallery(context, allImages, index),
                        child: Image.network(
                          imageUrl,
                          fit: BoxFit.cover,
                          width: double.infinity,
                          // مؤشر تحميل
                          loadingBuilder: (context, child, loadingProgress) {
                            if (loadingProgress == null) return child;
                            return Container(
                              color: typeColor.withOpacity(0.2),
                              child: const Center(
                                child: CircularProgressIndicator(
                                  valueColor: AlwaysStoppedAnimation<Color>(
                                    Colors.white,
                                  ),
                                ),
                              ),
                            );
                          },
                          // صورة بديلة في حالة الخطأ
                          errorBuilder: (context, error, stackTrace) {
                            return _buildNoImagePlaceholder(typeColor);
                          },
                        ),
                      );
                    },
                    options: CarouselOptions(
                      height: 300,
                      viewportFraction: 1.0,
                      // تشغيل تلقائي لو أكثر من صورة
                      autoPlay: allImages.length > 1,
                      autoPlayInterval: const Duration(seconds: 4),
                      // تتبع الصفحة الحالية
                      onPageChanged: (index, reason) {
                        setState(() {
                          _currentImageIndex = index;
                        });
                      },
                    ),
                  ),

                  // طبقة متدرجة شفافة فوق الصور
                  Positioned(
                    bottom: 0,
                    left: 0,
                    right: 0,
                    height: 80,
                    child: Container(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            Colors.transparent,
                            Colors.black.withOpacity(0.5),
                          ],
                        ),
                      ),
                    ),
                  ),

                  // مؤشر الصور (النقاط) - يظهر فقط لو أكثر من صورة
                  if (allImages.length > 1)
                    Positioned(
                      bottom: 16,
                      left: 0,
                      right: 0,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: List.generate(allImages.length, (index) {
                          return AnimatedContainer(
                            duration: const Duration(milliseconds: 300),
                            width: _currentImageIndex == index ? 24 : 8,
                            height: 8,
                            margin: const EdgeInsets.symmetric(horizontal: 3),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(4),
                              color: _currentImageIndex == index
                                  ? Colors.white
                                  : Colors.white.withOpacity(0.5),
                            ),
                          );
                        }),
                      ),
                    ),
                ],
              ),
      ),
    );
  }

  // ============================================================
  // كارد المعلومات الأساسية
  // ============================================================
  Widget _buildInfoCard(Color typeColor) {
    return _buildCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // باج نوع الإعلان
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: typeColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: typeColor.withOpacity(0.3)),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      _getAdTypeIcon(widget.ad.adType),
                      color: typeColor,
                      size: 16,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      widget.ad.adType,
                      style: TextStyle(
                        color: typeColor,
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
              const Spacer(),
              // رقم الترتيب
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: Colors.grey.shade100,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  'الموضع #${widget.ad.position}',
                  style: TextStyle(
                    color: Colors.grey.shade600,
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          // عنوان الإعلان
          Text(
            widget.ad.title,
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: Color(0xFF1A202C),
              height: 1.4,
            ),
          ),
          // اسم الشركة (لو موجود)
          if (widget.ad.companyName != null &&
              widget.ad.companyName!.isNotEmpty) ...[
            const SizedBox(height: 10),
            Row(
              children: [
                Icon(Icons.business, size: 20, color: typeColor),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    widget.ad.companyName!,
                    style: TextStyle(
                      fontSize: 16,
                      color: Colors.grey.shade700,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  // ============================================================
  // كارد الوصف
  // ============================================================
  Widget _buildDescriptionCard() {
    return Column(
      children: [
        const SizedBox(height: 16),
        _buildCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildSectionTitle('الوصف', Icons.description),
              const SizedBox(height: 12),
              Text(
                widget.ad.description!,
                style: TextStyle(
                  fontSize: 15,
                  color: Colors.grey.shade700,
                  height: 1.7,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // ============================================================
  // كارد بيانات التواصل
  // ============================================================
  Widget _buildContactCard(Color typeColor) {
    final contact = widget.ad.contact;

    return _buildCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSectionTitle('بيانات التواصل', Icons.contact_phone),
          const SizedBox(height: 16),

          // العنوان
          if (contact.address.isNotEmpty) ...[
            _buildContactRow(
              icon: Icons.location_on,
              color: Colors.red.shade400,
              title: 'العنوان',
              value: contact.address,
            ),
            const SizedBox(height: 12),
          ],

          // أرقام الهاتف
          ...contact.phones.map((phone) {
            return Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: _buildContactRow(
                icon: Icons.phone,
                color: Colors.green.shade600,
                title: 'هاتف',
                value: phone.trim(),
                onTap: () => _makePhoneCall(phone.trim()),
              ),
            );
          }),

          // الروابط (فيسبوك، واتساب، مواقع، إيميل)
          ...contact.links.map((link) {
            final linkInfo = _getLinkInfo(link);
            return Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: _buildContactRow(
                icon: linkInfo['icon'] as IconData,
                color: linkInfo['color'] as Color,
                title: linkInfo['title'] as String,
                value: linkInfo['display'] as String,
                onTap: () => _openLink(link),
              ),
            );
          }),
        ],
      ),
    );
  }

  // ============================================================
  // كارد المنتجات (أدوية، تجهيزات، مطهرات)
  // ============================================================
  Widget _buildProductsCard(Color typeColor) {
    return _buildCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSectionTitle('المنتجات', Icons.inventory_2),
          const SizedBox(height: 16),

          // كل منتج في كارد صغير
          ...widget.ad.products!.asMap().entries.map((entry) {
            final index = entry.key;
            final product = entry.value;
            return Column(
              children: [
                if (index > 0) const Divider(height: 24),
                _buildProductItem(product, typeColor),
              ],
            );
          }),
        ],
      ),
    );
  }

  /// عنصر منتج واحد
  Widget _buildProductItem(AdProduct product, Color typeColor) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // اسم المنتج وسعره
        Row(
          children: [
            Expanded(
              child: Text(
                product.name,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF2D3748),
                ),
              ),
            ),
            // السعر - لو أكبر من 0
            if (product.price > 0)
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: typeColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  '${product.price} جنيه',
                  style: TextStyle(
                    color: typeColor,
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                ),
              ),
          ],
        ),
        // تاريخ السعر
        if (product.priceDate != null) ...[
          const SizedBox(height: 6),
          Text(
            'تاريخ السعر: ${product.priceDate}',
            style: TextStyle(fontSize: 12, color: Colors.grey.shade500),
          ),
        ],
        // التفاصيل
        if (product.details != null && product.details!.isNotEmpty) ...[
          const SizedBox(height: 8),
          Text(
            product.details!,
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey.shade600,
              height: 1.5,
            ),
            maxLines: 5,
            overflow: TextOverflow.ellipsis,
          ),
        ],
        // صور المنتج
        if (product.images.isNotEmpty) ...[
          const SizedBox(height: 10),
          _buildImageThumbnails(product.images),
        ],
      ],
    );
  }

  // ============================================================
  // كارد المعدات
  // ============================================================
  Widget _buildItemsCard(Color typeColor) {
    return _buildCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSectionTitle('المعدات', Icons.build),
          const SizedBox(height: 16),

          ...widget.ad.items!.asMap().entries.map((entry) {
            final index = entry.key;
            final item = entry.value;
            return Column(
              children: [
                if (index > 0) const Divider(height: 24),
                _buildItemEntry(item, typeColor),
              ],
            );
          }),
        ],
      ),
    );
  }

  /// عنصر معدة واحدة
  Widget _buildItemEntry(AdItem item, Color typeColor) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                item.name,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF2D3748),
                ),
              ),
            ),
            if (item.price > 0)
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: typeColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  '${item.price} جنيه',
                  style: TextStyle(
                    color: typeColor,
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                ),
              ),
          ],
        ),
        if (item.details != null && item.details!.isNotEmpty) ...[
          const SizedBox(height: 8),
          Text(
            item.details!,
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey.shade600,
              height: 1.5,
            ),
            maxLines: 5,
            overflow: TextOverflow.ellipsis,
          ),
        ],
        if (item.images.isNotEmpty) ...[
          const SizedBox(height: 10),
          _buildImageThumbnails(item.images),
        ],
      ],
    );
  }

  // ============================================================
  // كارد أنواع العلف
  // ============================================================
  Widget _buildFeedTypesCard(Color typeColor) {
    return _buildCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSectionTitle('أنواع العلف', Icons.grass),
          const SizedBox(height: 16),

          ...widget.ad.feedTypes!.asMap().entries.map((entry) {
            final index = entry.key;
            final feedType = entry.value;
            return Column(
              children: [
                if (index > 0) const Divider(height: 24),
                _buildFeedTypeEntry(feedType, typeColor),
              ],
            );
          }),
        ],
      ),
    );
  }

  /// عنصر نوع علف واحد
  Widget _buildFeedTypeEntry(AdFeedType feedType, Color typeColor) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // اسم النوع والسعر
        Row(
          children: [
            Expanded(
              child: Text(
                feedType.displayName,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF2D3748),
                ),
              ),
            ),
            if (feedType.price > 0)
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: typeColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  '${feedType.price} جنيه',
                  style: TextStyle(
                    color: typeColor,
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                ),
              ),
          ],
        ),

        // تاريخ السعر
        if (feedType.priceDate != null) ...[
          const SizedBox(height: 6),
          Text(
            'تاريخ السعر: ${feedType.priceDate}',
            style: TextStyle(fontSize: 12, color: Colors.grey.shade500),
          ),
        ],

        // الوصف
        if (feedType.description != null &&
            feedType.description!.isNotEmpty) ...[
          const SizedBox(height: 8),
          Text(
            feedType.description!,
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey.shade600,
              height: 1.5,
            ),
            maxLines: 5,
            overflow: TextOverflow.ellipsis,
          ),
        ],

        // قسم التركيبات — يشمل البروتين والطاقة والألياف مع باقي التركيبات
        // بنجمعهم كلهم في مكان واحد تحت الوصف
        _buildCompositionsSection(feedType, typeColor),

        // صور النوع
        if (feedType.images.isNotEmpty) ...[
          const SizedBox(height: 10),
          _buildImageThumbnails(feedType.images),
        ],
      ],
    );
  }

  /// قسم التركيبات — يضم البروتين + الطاقة + الألياف + التركيبات المخصصة
  /// كلهم في صف واحد تحت عنوان "التركيبات" تحت الوصف
  Widget _buildCompositionsSection(AdFeedType feedType, Color typeColor) {
    // بنجمع كل العناصر: البروتين والطاقة والألياف + التركيبات المخصصة
    // في قائمة موحدة من الأزواج (اسم: قيمة)
    final List<MapEntry<String, String>> allItems = [];

    // إضافة البروتين (لو أكبر من الصفر)
    if (feedType.protein > 0) {
      allItems.add(MapEntry('بروتين', '${feedType.protein}%'));
    }
    // إضافة الطاقة (لو أكبر من الصفر)
    if (feedType.energy > 0) {
      allItems.add(MapEntry('طاقة', '${feedType.energy}'));
    }
    // إضافة الألياف (لو أكبر من الصفر)
    if (feedType.fiber > 0) {
      allItems.add(MapEntry('ألياف', '${feedType.fiber}%'));
    }
    // إضافة التركيبات المخصصة اللي أضافها المستخدم
    for (final comp in feedType.compositions) {
      allItems.add(MapEntry(comp.name, comp.value.toString()));
    }

    // لو مفيش أي قيم، ما نعرضش القسم
    if (allItems.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 12),
        // عنوان القسم
        Text(
          'التركيبات',
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.bold,
            color: Colors.grey.shade700,
          ),
        ),
        const SizedBox(height: 8),
        // عرض كل عنصر في شريحة (chip)
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: allItems.map((entry) {
            return Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: typeColor.withOpacity(0.08),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: typeColor.withOpacity(0.2)),
              ),
              child: Text(
                '${entry.key}: ${entry.value}',
                style: TextStyle(
                  fontSize: 13,
                  color: typeColor,
                  fontWeight: FontWeight.w500,
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  // ============================================================
  // سطر "آخر تحديث" - بنفس الستايل البسيط في بورصة الكتاكيت
  // ============================================================
  Widget _buildLastUpdated() {
    // لو مفيش تاريخ تحديث، ما نعرضش حاجة
    final date = widget.ad.updatedAt ?? widget.ad.createdAt;
    if (date == null) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.only(top: 16, bottom: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.update_rounded, size: 14, color: Colors.grey.shade400),
          const SizedBox(width: 6),
          Text(
            'آخر تحديث: ${_formatDateTime(date)}',
            style: TextStyle(fontSize: 13, color: Colors.grey.shade500),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // شريط الإجراءات السفلي (اتصال + واتساب)
  // ============================================================
  Widget _buildBottomActions(Color typeColor) {
    final contact = widget.ad.contact;
    // البحث عن رقم الهاتف الأول
    final firstPhone = contact.phones.isNotEmpty
        ? contact.phones.first.trim()
        : null;
    // البحث عن رابط واتساب
    final whatsappLink = contact.links
        .where((link) => link.contains('whatsapp'))
        .firstOrNull;

    // لو مفيش رقم ولا واتساب، ما نعرضش الشريط
    if (firstPhone == null && whatsappLink == null) {
      return const SizedBox.shrink();
    }

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.2),
            blurRadius: 10,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: SafeArea(
        child: Row(
          children: [
            // زر الاتصال
            if (firstPhone != null)
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: () => _makePhoneCall(firstPhone),
                  icon: const Icon(Icons.phone, size: 20),
                  label: const Text(
                    'اتصال',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green.shade600,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                    elevation: 2,
                  ),
                ),
              ),
            // مسافة بين الزرين
            if (firstPhone != null && whatsappLink != null)
              const SizedBox(width: 12),
            // زر الواتساب
            if (whatsappLink != null)
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: () => _openLink(whatsappLink),
                  icon: const Icon(Icons.chat, size: 20),
                  label: const Text(
                    'واتساب',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF25D366),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                    elevation: 2,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  // ============================================================
  // مكونات مشتركة (Shared Widgets)
  // ============================================================

  /// كارد مشترك بتصميم موحد
  Widget _buildCard({required Widget child}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.08),
            blurRadius: 15,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: child,
    );
  }

  /// عنوان قسم مع أيقونة
  Widget _buildSectionTitle(String title, IconData icon) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: const Color(0xFF1565C0).withOpacity(0.1),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, color: const Color(0xFF1565C0), size: 20),
        ),
        const SizedBox(width: 10),
        Text(
          title,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Color(0xFF2D3748),
          ),
        ),
      ],
    );
  }

  /// صف بيانات تواصل واحد
  Widget _buildContactRow({
    required IconData icon,
    required Color color,
    required String title,
    required String value,
    VoidCallback? onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: color.withOpacity(0.05),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color.withOpacity(0.15)),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: color.withOpacity(0.15),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: color, size: 18),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(fontSize: 12, color: Colors.grey.shade500),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    value,
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.grey.shade800,
                      fontWeight: FontWeight.w500,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            // سهم يشير للضغط (لو في onTap)
            if (onTap != null)
              Icon(
                Icons.arrow_forward_ios,
                size: 14,
                color: Colors.grey.shade400,
              ),
          ],
        ),
      ),
    );
  }

  /// صور مصغرة في صف أفقي
  Widget _buildImageThumbnails(List<String> images) {
    return SizedBox(
      height: 80,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: images.length,
        itemBuilder: (context, index) {
          final imageUrl = '$_baseUrl${images[index]}';
          return GestureDetector(
            // عند الضغط - فتح الصورة بحجم كامل
            onTap: () => _openFullScreenGallery(context, images, index),
            child: Container(
              width: 80,
              height: 80,
              margin: const EdgeInsets.only(left: 8),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.grey.shade200),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.network(
                  imageUrl,
                  fit: BoxFit.cover,
                  // مؤشر تحميل مصغر
                  loadingBuilder: (context, child, loadingProgress) {
                    if (loadingProgress == null) return child;
                    return Container(
                      color: Colors.grey.shade100,
                      child: const Center(
                        child: SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        ),
                      ),
                    );
                  },
                  // صورة بديلة
                  errorBuilder: (context, error, stackTrace) {
                    return Container(
                      color: Colors.grey.shade100,
                      child: const Icon(
                        Icons.broken_image,
                        color: Colors.grey,
                        size: 24,
                      ),
                    );
                  },
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  /// صورة بديلة لو مفيش صور
  Widget _buildNoImagePlaceholder(Color color) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [color, color.withOpacity(0.7)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.image_not_supported,
              size: 60,
              color: Colors.white.withOpacity(0.5),
            ),
            const SizedBox(height: 8),
            Text(
              'لا توجد صور',
              style: TextStyle(
                color: Colors.white.withOpacity(0.7),
                fontSize: 16,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ============================================================
  // دوال مساعدة
  // ============================================================

  /// جمع كل الصور من الإعلان (الصور الأساسية + صور المنتجات + صور المعدات + صور العلف)
  List<String> _getAllImages() {
    final List<String> allImages = [...widget.ad.images];

    // إضافة صور المنتجات
    if (widget.ad.hasProducts) {
      for (final product in widget.ad.products!) {
        allImages.addAll(product.images);
      }
    }

    // إضافة صور المعدات
    if (widget.ad.hasItems) {
      for (final item in widget.ad.items!) {
        allImages.addAll(item.images);
      }
    }

    // إضافة صور أنواع العلف
    if (widget.ad.hasFeedTypes) {
      for (final feedType in widget.ad.feedTypes!) {
        allImages.addAll(feedType.images);
      }
    }

    return allImages;
  }

  /// هل في بيانات تواصل أصلاً؟
  bool _hasContactInfo() {
    final contact = widget.ad.contact;
    return contact.phones.isNotEmpty ||
        contact.links.isNotEmpty ||
        contact.address.isNotEmpty;
  }

  /// تنسيق التاريخ والوقت بشكل مقروء بالعربي
  String _formatDateTime(DateTime date) {
    try {
      return DateFormat('d MMM yyyy - hh:mm a', 'ar').format(date);
    } catch (_) {
      return '${date.day}/${date.month}/${date.year}';
    }
  }

  /// فتح معرض الصور بحجم كامل الشاشة
  void _openFullScreenGallery(
    BuildContext context,
    List<String> images,
    int initialIndex,
  ) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) =>
            _FullScreenGallery(images: images, initialIndex: initialIndex),
      ),
    );
  }

  /// الاتصال برقم هاتف
  Future<void> _makePhoneCall(String phone) async {
    final uri = Uri.parse('tel:$phone');
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    }
  }

  /// فتح رابط خارجي
  Future<void> _openLink(String url) async {
    try {
      final uri = Uri.parse(url);
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri, mode: LaunchMode.externalApplication);
      }
    } catch (_) {
      // تجاهل الأخطاء في فتح الروابط
    }
  }

  /// معلومات الرابط (أيقونة، لون، عنوان، نص معروض)
  /// بنحلل الرابط عشان نعرف نوعه (فيسبوك، واتساب، إيميل، موقع)
  Map<String, dynamic> _getLinkInfo(String link) {
    if (link.contains('whatsapp')) {
      return {
        'icon': Icons.chat,
        'color': const Color(0xFF25D366),
        'title': 'واتساب',
        'display': 'تواصل عبر واتساب',
      };
    } else if (link.contains('facebook')) {
      return {
        'icon': Icons.facebook,
        'color': const Color(0xFF1877F2),
        'title': 'فيسبوك',
        'display': 'صفحة فيسبوك',
      };
    } else if (link.contains('@') && !link.startsWith('http')) {
      return {
        'icon': Icons.email,
        'color': Colors.red.shade400,
        'title': 'بريد إلكتروني',
        'display': link,
      };
    } else {
      return {
        'icon': Icons.language,
        'color': Colors.blue.shade400,
        'title': 'موقع إلكتروني',
        'display': 'زيارة الموقع',
      };
    }
  }

  /// لون حسب نوع الإعلان
  Color _getAdTypeColor(String adType) {
    switch (adType) {
      case 'علف':
        return const Color(0xFF2E7D32);
      case 'أدوية':
        return const Color(0xFF1565C0);
      case 'معدات':
        return const Color(0xFFE65100);
      case 'كتاكيت':
        return const Color(0xFFF9A825);
      case 'وظائف':
        return const Color(0xFF6A1B9A);
      case 'تجهيزات':
        return const Color(0xFF00838F);
      case 'مطهرات':
        return const Color(0xFFC62828);
      default:
        return const Color(0xFF455A64);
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
// معرض الصور بحجم كامل الشاشة
// ============================================================
/// صفحة منفصلة لعرض الصور بحجم كامل مع إمكانية التكبير والتنقل
class _FullScreenGallery extends StatefulWidget {
  /// قائمة مسارات الصور
  final List<String> images;

  /// الصورة المبدأية (اللي ضغط عليها المستخدم)
  final int initialIndex;

  const _FullScreenGallery({required this.images, required this.initialIndex});

  @override
  State<_FullScreenGallery> createState() => _FullScreenGalleryState();
}

class _FullScreenGalleryState extends State<_FullScreenGallery> {
  late int _currentIndex;
  late PageController _pageController;

  /// عنوان السيرفر
  static const String _baseUrl = 'http://10.0.2.2:3000';

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex;
    _pageController = PageController(initialPage: widget.initialIndex);
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      // زر الإغلاق
      appBar: AppBar(
        backgroundColor: Colors.black,
        iconTheme: const IconThemeData(color: Colors.white),
        title: Text(
          '${_currentIndex + 1} / ${widget.images.length}',
          style: const TextStyle(color: Colors.white, fontSize: 16),
        ),
        centerTitle: true,
      ),
      body: PhotoViewGallery.builder(
        pageController: _pageController,
        itemCount: widget.images.length,
        builder: (context, index) {
          return PhotoViewGalleryPageOptions(
            // رابط الصورة الكامل
            imageProvider: NetworkImage('$_baseUrl${widget.images[index]}'),
            // الحد الأدنى للتكبير (الصورة كاملة في الشاشة)
            minScale: PhotoViewComputedScale.contained,
            // الحد الأقصى للتكبير (3 أضعاف)
            maxScale: PhotoViewComputedScale.covered * 3,
            // شكل الدائرة المدورة عند مسك الصورة
            heroAttributes: PhotoViewHeroAttributes(tag: 'image_$index'),
          );
        },
        // مؤشر تحميل أثناء تحميل الصور
        loadingBuilder: (context, event) {
          return const Center(
            child: CircularProgressIndicator(
              valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
            ),
          );
        },
        // عند تغيير الصفحة
        onPageChanged: (index) {
          setState(() {
            _currentIndex = index;
          });
        },
        // خلفية سوداء
        backgroundDecoration: const BoxDecoration(color: Colors.black),
      ),
    );
  }
}
