// ============================================================
// بانر إعلانات مُبسّط قابل لإعادة الاستخدام - Inline Ads Banner
// ============================================================
// ويدجت خفيف يقرأ من الكاش مباشرة (shared_preferences)
// بدون أي طلب API إضافي = أداء صفر
// يعرض نظام الـ 8 خانات (إعلان حقيقي أو بطاقة تواصل)
// يتنقل تلقائياً كل 4 ثواني
// الاستخدام: const InlineAdsBanner()
// ============================================================

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:async';
import 'dart:convert';
import 'models/ad_model.dart';
import 'ui/ad_detail_page.dart';
import 'ui/contact_ad_page.dart';

/// عدد الخانات الإعلانية
const int _totalSlots = 8;

/// بانر إعلانات خفيف — يقرا من الكاش فقط بدون API
class InlineAdsBanner extends StatefulWidget {
  const InlineAdsBanner({super.key});

  @override
  State<InlineAdsBanner> createState() => _InlineAdsBannerState();
}

class _InlineAdsBannerState extends State<InlineAdsBanner> {
  late final PageController _pageController;
  int _currentIndex = 0;
  Timer? _autoPlayTimer;
  List<Ad> _ads = [];
  bool _ready = false;

  static const String _cacheKey = 'ads_cache';

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
    _loadFromCache();
  }

  @override
  void dispose() {
    _autoPlayTimer?.cancel();
    _pageController.dispose();
    super.dispose();
  }

  /// تحميل من الكاش المحلي فقط (بدون API)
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
    if (mounted) {
      setState(() => _ready = true);
      _startAutoPlay();
    }
  }

  void _startAutoPlay() {
    _autoPlayTimer?.cancel();
    _autoPlayTimer = Timer.periodic(const Duration(seconds: 4), (_) {
      if (mounted) {
        final next = (_currentIndex + 1) % _totalSlots;
        _pageController.animateToPage(
          next,
          duration: const Duration(milliseconds: 500),
          curve: Curves.easeInOut,
        );
      }
    });
  }

  /// بناء 8 خانات
  List<_SlotData> _buildSlots() {
    final slots = <_SlotData>[];
    for (int pos = 1; pos <= _totalSlots; pos++) {
      final ad = _ads.where((a) => a.position == pos).firstOrNull;
      slots.add(_SlotData(ad: ad, position: pos));
    }
    return slots;
  }

  @override
  Widget build(BuildContext context) {
    if (!_ready) return const SizedBox.shrink();

    final slots = _buildSlots();

    return Container(
      margin: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.08),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // الهيدر
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 12, 14, 6),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: Colors.blue.shade50,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child:
                      const Icon(Icons.campaign, color: Colors.blue, size: 18),
                ),
                const SizedBox(width: 8),
                const Text(
                  'العروض والإعلانات',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                  ),
                ),
              ],
            ),
          ),

          // الكاروسل
          SizedBox(
            height: 155,
            child: PageView.builder(
              controller: _pageController,
              onPageChanged: (i) {
                if (mounted) setState(() => _currentIndex = i);
              },
              itemCount: slots.length,
              itemBuilder: (context, index) {
                final slot = slots[index];
                if (slot.ad != null) {
                  return _buildAdCard(context, slot.ad!);
                }
                return _buildPlaceholderCard(context, slot.position);
              },
            ),
          ),

          // النقاط
          Padding(
            padding: const EdgeInsets.only(bottom: 12, top: 4),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(slots.length, (i) {
                final isCurrent = _currentIndex == i;
                final isReal = slots[i].ad != null;
                return AnimatedContainer(
                  duration: const Duration(milliseconds: 300),
                  width: isCurrent ? 20 : 6,
                  height: 6,
                  margin: const EdgeInsets.symmetric(horizontal: 3),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(3),
                    color: isCurrent
                        ? (isReal ? Colors.blue : Colors.orange)
                        : Colors.grey.withOpacity(0.3),
                  ),
                );
              }),
            ),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // بطاقة إعلان حقيقي
  // ============================================================
  Widget _buildAdCard(BuildContext context, Ad ad) {
    final color = _typeColor(ad.adType);
    return GestureDetector(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => AdDetailPage(ad: ad)),
      ),
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 8),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: Stack(
            fit: StackFit.expand,
            children: [
              // الصورة أو placeholder
              if (ad.firstImageUrl != null)
                Image.network(
                  ad.firstImageUrl!,
                  fit: BoxFit.cover,
                  errorBuilder: (_, _, _) =>
                      _colorPlaceholder(ad.title, color),
                  loadingBuilder: (_, child, progress) {
                    if (progress == null) return child;
                    return Container(
                      color: color.withOpacity(0.2),
                      child:
                          const Center(child: CircularProgressIndicator(strokeWidth: 2)),
                    );
                  },
                )
              else
                _colorPlaceholder(ad.title, color),

              // تدرج
              Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.transparent,
                      Colors.black.withOpacity(0.65),
                    ],
                  ),
                ),
              ),

              // باج النوع
              Positioned(
                top: 8,
                right: 8,
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: color,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    ad.adType,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),

              // العنوان
              Positioned(
                bottom: 12,
                left: 12,
                right: 12,
                child: Text(
                  ad.title,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 15,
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
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _colorPlaceholder(String title, Color color) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [color, color.withOpacity(0.7)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
    );
  }

  // ============================================================
  // بطاقة مساحة إعلانية
  // ============================================================
  Widget _buildPlaceholderCard(BuildContext context, int position) {
    return GestureDetector(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const ContactAdPage()),
      ),
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 8),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  Color(0xFF1A237E),
                  Color(0xFF283593),
                  Color(0xFF3949AB),
                ],
                begin: Alignment.topRight,
                end: Alignment.bottomLeft,
              ),
            ),
            child: Stack(
              children: [
                // دوائر زخرفية
                Positioned(
                  top: -12,
                  right: -12,
                  child: Container(
                    width: 60,
                    height: 60,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.white.withOpacity(0.06),
                    ),
                  ),
                ),
                Positioned(
                  bottom: -16,
                  left: -8,
                  child: Container(
                    width: 70,
                    height: 70,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.white.withOpacity(0.04),
                    ),
                  ),
                ),
                // المحتوى
                Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.12),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.ads_click_rounded,
                          size: 24,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 10),
                      const Text(
                        'مساحة إعلانية',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.amber.withOpacity(0.18),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.touch_app_rounded,
                              size: 12,
                              color: Colors.amberAccent,
                            ),
                            SizedBox(width: 4),
                            Text(
                              'اضغط للتواصل',
                              style: TextStyle(
                                color: Colors.amberAccent,
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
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
      ),
    );
  }

  Color _typeColor(String adType) {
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
}

/// بيانات خانة واحدة
class _SlotData {
  final Ad? ad;
  final int position;
  const _SlotData({this.ad, required this.position});
}
