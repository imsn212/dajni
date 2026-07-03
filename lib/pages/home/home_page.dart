import 'package:flutter/material.dart';
import 'widgets/home_header.dart';
import 'widgets/stat_cards_row.dart';
import 'widgets/feature_grid.dart';
import 'widgets/ads_carousel_widget.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  /// مفتاح للوصول لحالة كاروسل الإعلانات ليمكن استدعاء التحديث عليه
  final GlobalKey<AdsCarouselWidgetState> _carouselKey =
      GlobalKey<AdsCarouselWidgetState>();

  /// التحديث عند سحب الصفحة الرئيسية للأسفل
  Future<void> _onRefresh() async {
    // تحديث الكاروسل - يجلب الإعلانات الجديدة (نشط/غير نشط) ويعرض فوراً
    await _carouselKey.currentState?.refresh();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: _onRefresh,
          color: const Color(0xFF1565C0),
          displacement: 20,
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(
              parent: BouncingScrollPhysics(),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const HomeHeader(),
                const SizedBox(height: 16),
                const StatCardsRow(
                  netProfit: 63.0,
                  totalOutputs: 123.0,
                  totalExpenses: 114.0,
                ),
                const SizedBox(height: 16),
                // الكاروسل مع GlobalKey للتحكم في التحديث من الصفحة الرئيسية
                AdsCarouselWidget(key: _carouselKey),
                const SizedBox(height: 16),
                const FeatureGrid(),
                const SizedBox(height: 16),
                const SizedBox(height: 40),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
