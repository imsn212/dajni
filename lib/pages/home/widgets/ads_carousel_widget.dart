// ============================================================
// كاروسل الإعلانات في الصفحة الرئيسية - Ads Carousel Widget
// ============================================================
// يعرض دايماً 8 بطاقات:
//   - البطاقات اللي فيها إعلانات من الـ API تُعرض طبيعي
//   - البطاقات اللي مفيهاش إعلانات تُعرض كـ "مساحة إعلانية"
// يستخدم Cache-First: يجلب من الكاش أولاً، ثم يحدث من الـ API
// يتنقل تلقائياً بين الإعلانات كل 4 ثواني
// ============================================================

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:async';
import 'dart:convert';
import '../../ads/models/ad_model.dart';
import '../../ads/services/ad_service.dart';
import '../../ads/ui/ad_detail_page.dart';
import '../../ads/ui/ads_page.dart';
import '../../ads/ui/contact_ad_page.dart';

/// عدد الخانات الإعلانية الكلي
const int _totalSlots = 8;

/// نوع الخانة الإعلانية (إعلان حقيقي أو مساحة فارغة)
sealed class _AdSlot {}

/// خانة فيها إعلان حقيقي
class _RealAd extends _AdSlot {
  final Ad ad;
  _RealAd(this.ad);
}

/// خانة فارغة (للتواصل)
class _PlaceholderSlot extends _AdSlot {
  final int position;
  _PlaceholderSlot(this.position);
}

/// كاروسل الإعلانات في الصفحة الرئيسية
class AdsCarouselWidget extends StatefulWidget {
  const AdsCarouselWidget({super.key});

  @override
  // ignore: library_private_types_in_public_api
  AdsCarouselWidgetState createState() => AdsCarouselWidgetState();
}

// ignore: library_private_types_in_public_api
class AdsCarouselWidgetState extends State<AdsCarouselWidget> {
  late final PageController _pageController;
  int _currentIndex = 0;
  Timer? _autoPlayTimer;

  /// هل جاري تحميل البيانات لأول مرة (قبل الكاش وقبل الـ API)؟
  bool _isLoading = true;

  /// الإعلانات المحملة (من كاش أو API)
  List<Ad> _ads = [];

  /// خدمة جلب الإعلانات
  final AdService _adService = AdService();

  /// مفتاح الكاش
  static const String _cacheKey = 'ads_cache';

  // ============================================================
  // الدورة الحياتية
  // ============================================================

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
    _initWithCache();
  }

  @override
  void dispose() {
    _autoPlayTimer?.cancel();
    _pageController.dispose();
    super.dispose();
  }

  // ============================================================
  // بناء قائمة الخانات (8 خانات دائماً)
  // ============================================================

  /// يبني قائمة من 8 خانات:
  /// الخانات اللي فيها إعلانات → RealAd
  /// الخانات الفاضية           → PlaceholderSlot
  List<_AdSlot> _buildSlots() {
    final slots = <_AdSlot>[];
    for (int pos = 1; pos <= _totalSlots; pos++) {
      // ابحث عن إعلان له نفس الـ position
      final ad = _ads.where((a) => a.position == pos).firstOrNull;
      if (ad != null) {
        slots.add(_RealAd(ad));
      } else {
        slots.add(_PlaceholderSlot(pos));
      }
    }
    return slots;
  }

  // ============================================================
  // منطق Cache-First
  // ============================================================

  Future<void> _initWithCache() async {
    await _loadFromCache();

    if (mounted) {
      setState(() => _isLoading = false);
      _startAutoPlay();
    }

    // حاول التحديث من الـ API في الخلفية بصمت
    await _silentRefresh();
  }

  Future<void> _silentRefresh() async {
    try {
      final response = await _adService.fetchAds();
      final newAds = response.data.where((ad) => ad.isActive).toList()
        ..sort((a, b) => a.position.compareTo(b.position));

      await _saveToCache(newAds);

      if (mounted) {
        final wasEmpty = _ads.isEmpty;
        setState(() => _ads = newAds);
        if (wasEmpty && _ads.isNotEmpty) _startAutoPlay();
      }
    } catch (_) {
      // فشل التحديث - الكاش لا يزال معروضاً
    }
  }

  /// تحديث يدوي (يُستدعى من الخارج)
  Future<void> refresh() async {
    await _silentRefresh();
  }

  Future<void> _loadFromCache() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final jsonString = prefs.getString(_cacheKey);
      if (jsonString != null && jsonString.isNotEmpty) {
        final List<dynamic> jsonList = json.decode(jsonString);
        _ads = jsonList
            .map((item) => Ad.fromJson(item as Map<String, dynamic>))
            .where((ad) => ad.isActive)
            .toList()
          ..sort((a, b) => a.position.compareTo(b.position));
      }
    } catch (_) {
      _ads = [];
    }
  }

  Future<void> _saveToCache(List<Ad> ads) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final jsonList = ads.map((ad) => ad.toJson()).toList();
      await prefs.setString(_cacheKey, json.encode(jsonList));
    } catch (_) {}
  }

  void _startAutoPlay() {
    _autoPlayTimer?.cancel();
    _autoPlayTimer = Timer.periodic(const Duration(seconds: 4), (timer) {
      if (mounted) {
        final nextIndex = (_currentIndex + 1) % _totalSlots;
        _pageController.animateToPage(
          nextIndex,
          duration: const Duration(milliseconds: 500),
          curve: Curves.easeInOut,
        );
      }
    });
  }

  // ============================================================
  // البناء الرئيسي
  // ============================================================

  @override
  Widget build(BuildContext context) {
    if (_isLoading) return _buildLoadingPlaceholder();

    final slots = _buildSlots();

    return Container(
      margin: const EdgeInsets.symmetric(vertical: 16, horizontal: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        children: [
          _buildSectionHeader(context),
          _buildCarouselBody(slots),
          _buildPageIndicator(slots),
        ],
      ),
    );
  }

  // ============================================================
  // Widgets مساعدة
  // ============================================================

  Widget _buildLoadingPlaceholder() {
    return Container(
      height: 290,
      margin: const EdgeInsets.symmetric(vertical: 16, horizontal: 16),
      decoration: BoxDecoration(
        color: Colors.grey.shade200,
        borderRadius: BorderRadius.circular(20),
      ),
      child: const Center(child: CircularProgressIndicator()),
    );
  }

  Widget _buildSectionHeader(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.blue.shade50,
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(Icons.campaign, color: Colors.blue, size: 24),
          ),
          const SizedBox(width: 12),
          const Text(
            'العروض والإعلانات',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
          ),
          const Spacer(),
          TextButton(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const AdsPage()),
              );
            },
            child: const Text(
              'عرض الكل',
              style: TextStyle(
                color: Colors.blue,
                fontWeight: FontWeight.bold,
                fontSize: 14,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCarouselBody(List<_AdSlot> slots) {
    return SizedBox(
      height: 200,
      child: PageView.builder(
        controller: _pageController,
        onPageChanged: (index) {
          if (mounted) setState(() => _currentIndex = index);
        },
        itemCount: slots.length,
        itemBuilder: (context, index) {
          final slot = slots[index];
          return switch (slot) {
            _RealAd s => _buildAdBanner(s.ad),
            _PlaceholderSlot s => _buildPlaceholderBanner(context, s.position),
          };
        },
      ),
    );
  }

  Widget _buildPageIndicator(List<_AdSlot> slots) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: List.generate(slots.length, (index) {
          final isReal = slots[index] is _RealAd;
          final isCurrent = _currentIndex == index;
          return AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            width: isCurrent ? 24 : 8,
            height: 8,
            margin: const EdgeInsets.symmetric(horizontal: 4),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(4),
              color: isCurrent
                  ? (isReal ? Colors.blue : Colors.orange)
                  : Colors.grey.withOpacity(0.4),
            ),
          );
        }),
      ),
    );
  }

  // ============================================================
  // بطاقة إعلان حقيقي
  // ============================================================

  Widget _buildAdBanner(Ad ad) {
    final typeColor = _getAdTypeColor(ad.adType);

    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => AdDetailPage(ad: ad)),
        );
      },
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 8),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(20),
          child: Stack(
            fit: StackFit.expand,
            children: [
              // صورة الإعلان
              if (ad.firstImageUrl != null)
                Image.network(
                  ad.firstImageUrl!,
                  fit: BoxFit.cover,
                  loadingBuilder: (context, child, loadingProgress) {
                    if (loadingProgress == null) return child;
                    return Container(
                      color: typeColor.withOpacity(0.3),
                      child: const Center(child: CircularProgressIndicator()),
                    );
                  },
                  errorBuilder: (context, error, stackTrace) {
                    return _buildAdPlaceholder(ad, typeColor);
                  },
                )
              else
                _buildAdPlaceholder(ad, typeColor),

              // طبقة متدرجة
              Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.transparent,
                      Colors.black.withOpacity(0.7),
                    ],
                  ),
                ),
              ),

              // باج نوع الإعلان
              Positioned(
                top: 12,
                right: 12,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: typeColor,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    ad.adType,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),

              // عنوان الإعلان (أسفل)
              Positioned(
                bottom: 20,
                left: 16,
                right: 16,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Text(
                      ad.title,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        shadows: [
                          Shadow(
                            offset: Offset(0, 1),
                            blurRadius: 3,
                            color: Colors.black54,
                          ),
                        ],
                      ),
                      textAlign: TextAlign.center,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    if (ad.companyName != null &&
                        ad.companyName!.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Text(
                        ad.companyName!,
                        style: TextStyle(
                          color: Colors.white.withOpacity(0.8),
                          fontSize: 13,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAdPlaceholder(Ad ad, Color typeColor) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [typeColor, typeColor.withOpacity(0.7)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              _getAdTypeIcon(ad.adType),
              size: 40,
              color: Colors.white.withOpacity(0.7),
            ),
            const SizedBox(height: 8),
            Text(
              ad.title,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }

  // ============================================================
  // بطاقة مساحة إعلانية فارغة
  // ============================================================

  Widget _buildPlaceholderBanner(BuildContext context, int position) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => const ContactAdPage()),
        );
      },
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 8),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(20),
          child: Stack(
            fit: StackFit.expand,
            children: [
              // خلفية متدرجة
              Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Color(0xFF1A237E), Color(0xFF283593), Color(0xFF3949AB)],
                    begin: Alignment.topRight,
                    end: Alignment.bottomLeft,
                  ),
                ),
              ),

              // نقاط زخرفية
              Positioned(
                top: -15,
                right: -15,
                child: Container(
                  width: 80,
                  height: 80,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white.withOpacity(0.07),
                  ),
                ),
              ),
              Positioned(
                bottom: -20,
                left: -10,
                child: Container(
                  width: 100,
                  height: 100,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white.withOpacity(0.05),
                  ),
                ),
              ),

              // المحتوى المركزي
              Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // أيقونة الإعلان
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.15),
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: Colors.white.withOpacity(0.3),
                          width: 1.5,
                        ),
                      ),
                      child: const Icon(
                        Icons.ads_click_rounded,
                        size: 30,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 12),
                    // العنوان
                    const Text(
                      'مساحة إعلانية',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 0.5,
                      ),
                    ),
                    const SizedBox(height: 6),
                    // النص الفرعي
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.amber.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: Colors.amber.withOpacity(0.4),
                        ),
                      ),
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.touch_app_rounded,
                            size: 14,
                            color: Colors.amberAccent,
                          ),
                          SizedBox(width: 6),
                          Text(
                            'اضغط للتواصل معنا',
                            style: TextStyle(
                              color: Colors.amberAccent,
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              // رقم الخانة (أعلى يمين)
              Positioned(
                top: 12,
                right: 12,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: Colors.white.withOpacity(0.3),
                    ),
                  ),
                  child: Text(
                    'خانة $position',
                    style: const TextStyle(
                      color: Colors.white70,
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ============================================================
  // دوال مساعدة
  // ============================================================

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
