// lib/pages/weather/weather_details_page.dart

import 'dart:convert';

import 'package:dajn/pages/weather/weather_data/weather_data_page.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:dajn/pages/weather/models/weather_model.dart';
import 'package:dajn/pages/weather/services/weather_service.dart';
import 'package:dajn/utils/data/egyptian_governorates.dart';
import 'package:dajn/utils/data/egyptian_cities.dart';
import 'package:dajn/pages/weather/widgets/weather_background.dart';
import 'package:dajn/pages/weather/widgets/governorate_search_dialog.dart';
import 'package:dajn/utils/data/arabic_date_formatter.dart';
import 'package:dajn/pages/weather/utils/app_preferences.dart';
// استيراد ملف المسارات للوصول إلى المسار الجديد

class WeatherDetailsPage extends StatefulWidget {
  const WeatherDetailsPage({super.key});

  @override
  State<WeatherDetailsPage> createState() => _WeatherDetailsPageState();
}

class _WeatherDetailsPageState extends State<WeatherDetailsPage> {
  // Future للتحكم في عملية التحميل الأولية
  Future<void>? _initializationFuture;

  // متغيرات الحالة
  String selectedGovernorate = 'Cairo';
  String selectedCity = 'Cairo';
  String lastUpdated = '';
  String lastUpdatedDate = '';

  WeatherModel? _currentWeather;
  bool _hasNetworkError = false;
  // متغير جديد للتحكم في مؤشر التحميل بعد الفتح الأولي
  bool _isSubsequentLoading = false;

  @override
  void initState() {
    super.initState();
    // بدء عملية تحميل البيانات الأولية عند تهيئة الصفحة
    _initializationFuture = _loadInitialData();
  }

  /// دالة رئيسية محسّنة لتحميل جميع البيانات اللازمة عند بدء التشغيل
  /// يتم استخدامها بواسطة FutureBuilder للتأكد من أن الواجهة لا يتم بناؤها حتى تكتمل
  Future<void> _loadInitialData() async {
    try {
      // الخطوة 1: تهيئة SharedPreferences وتحميل المحافظة والمدينة المحفوظة
      String? savedGovernorate = await AppPreferences.getSelectedGovernorate();
      String? savedCity = await AppPreferences.getSelectedCity();

      // قم بتحديث حالة التطبيق فورًا
      setState(() {
        selectedGovernorate = savedGovernorate ?? 'Cairo';
        selectedCity = savedCity ?? 'Cairo';
      });

      // الخطوة 2: حاول تحميل بيانات الطقس من الذاكرة المؤقتة
      WeatherModel? cachedWeather = await _loadCachedWeather();
      if (cachedWeather != null &&
          _isSameCity(cachedWeather.location, selectedCity)) {
        // إذا تم العثور على بيانات صالحة ومطابقة، فاستخدمها
        _currentWeather = cachedWeather;
        lastUpdated = await AppPreferences.getCachedLastUpdated() ?? '';
        lastUpdatedDate = await AppPreferences.getCachedLastUpdatedDate() ?? '';
        print('Displaying weather data from cache for $selectedCity');
      } else {
        // الخطوة 3: إذا لم يتم العثور على بيانات، فاحصل عليها من الشبكة
        print('No saved data, loading new data for $selectedCity');
        await _fetchAndSetWeatherData(selectedCity, isInitialLoad: true);
      }
    } catch (e) {
      // التعامل مع أي خطأ يحدث أثناء التهيئة
      _hasNetworkError = true;
      print("Fatal error during initialization: $e");
    }
  }

  /// دالة معدلة لجلب بيانات الطقس وتحديث الواجهة
  Future<void> _fetchAndSetWeatherData(
    String city, {
    bool isInitialLoad = false,
  }) async {
    // إظهار مؤشر التحميل فقط للتحديثات اللاحقة (وليس عند الفتح الأولي)
    if (!isInitialLoad) {
      setState(() {
        _isSubsequentLoading = true;
        _hasNetworkError = false;
      });
    }

    try {
      final weather = await WeatherService().fetchWeather(city);
      if (weather != null) {
        _currentWeather = weather;
        _hasNetworkError = false;
        // تحديث وقت وتاريخ التحديث
        DateTime now = DateTime.now();
        lastUpdated =
            '${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}';
        lastUpdatedDate = ArabicDateFormatter.formatFullDate(now);
        // حفظ البيانات الجديدة في الذاكرة المؤقتة
        await _saveCachedWeather(weather);
      } else {
        _hasNetworkError = true;
      }
    } catch (e) {
      _hasNetworkError = true;
    } finally {
      // إخفاء مؤشر التحميل وتحديث الواجهة
      if (mounted) {
        setState(() {
          _isSubsequentLoading = false;
        });
      }
    }
  }

  /// دالة لتحديث الطقس عند اختيار محافظة جديدة
  Future<void> _updateWeatherByGovernorate(String governorateName) async {
    String cityName = mainCityPerGovernorate[governorateName] ?? 'Cairo';

    // حفظ الاختيار الجديد بشكل دائم
    await AppPreferences.saveSelectedGovernorate(governorateName);
    await AppPreferences.saveSelectedCity(cityName);
    print('Saved governorate: $governorateName and city: $cityName');

    // تحديث الواجهة على الفور لعرض الاسم الجديد
    setState(() {
      selectedGovernorate = governorateName;
      selectedCity = cityName;
    });

    // جلب بيانات الطقس للمدينة الجديدة
    await _fetchAndSetWeatherData(cityName);
  }

  // دالة لإعادة تحميل الطقس عند الضغط على زر التحديث أو بالسحب
  Future<void> _refreshWeather() async {
    await _fetchAndSetWeatherData(selectedCity);
  }

  // دوال مساعدة (بدون تغيير)
  bool _isSameCity(String cachedLocation, String currentCity) {
    return cachedLocation.toLowerCase().contains(currentCity.toLowerCase()) ||
        currentCity.toLowerCase().contains(cachedLocation.toLowerCase());
  }

  Future<WeatherModel?> _loadCachedWeather() async {
    String? cachedWeatherJson = await AppPreferences.getCachedWeatherData();
    if (cachedWeatherJson!.isNotEmpty) {
      try {
        return WeatherModel.fromJson(json.decode(cachedWeatherJson));
      } catch (e) {
        return null;
      }
    }
    return null;
  }

  Future<void> _saveCachedWeather(WeatherModel weather) async {
    String weatherJson = json.encode(weather.toJson());
    await AppPreferences.saveCachedWeatherData(weatherJson);
    DateTime now = DateTime.now();
    String timeString =
        '${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}';
    String dateString = ArabicDateFormatter.formatFullDate(now);
    await AppPreferences.saveCachedLastUpdated(timeString);
    await AppPreferences.saveCachedLastUpdatedDate(dateString);
  }

  void _showGovernorateDialog() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return GovernorateSearchDialog(
          governorates: egyptianGovernorates,
          governorateNames: governorateNamesArabic,
          onGovernorateSelected: _updateWeatherByGovernorate,
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: FutureBuilder<void>(
        future: _initializationFuture,
        builder: (context, snapshot) {
          // الحالة 1: يتم تحميل البيانات الأولية
          if (snapshot.connectionState == ConnectionState.waiting) {
            return _buildFullPageLoader();
          }

          // الحالة 2: حدث خطأ أثناء التحميل الأولي
          if (snapshot.hasError) {
            return _buildFullPageError(snapshot.error.toString());
          }

          // الحالة 3: التحميل كان ناجحًا، اعرض الواجهة الرئيسية
          return Stack(
            children: [
              _buildBackgroundForStack(),
              SafeArea(
                child: RefreshIndicator(
                  onRefresh: _refreshWeather,
                  child: SingleChildScrollView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    child: Padding(
                      padding: const EdgeInsets.all(20.0),
                      child: _buildWeatherDetails(),
                    ),
                  ),
                ),
              ),
              // إظهار مؤشر التحميل فوق المحتوى أثناء التحديث
              if (_isSubsequentLoading)
                Container(
                  color: Colors.black.withOpacity(0.3),
                  child: const Center(
                    child: CircularProgressIndicator(color: Colors.white),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }

  // --- بناء الويدجت ---

  Widget _buildFullPageLoader() {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [Colors.blue.shade800, Colors.blue.shade400],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: const Center(
        child: CircularProgressIndicator(color: Colors.white),
      ),
    );
  }

  Widget _buildFullPageError(String error) {
    return Container(
      color: Colors.red.shade800,
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.error_outline, color: Colors.white, size: 60),
              const SizedBox(height: 20),
              Text(
                'حدث خطأ أثناء تحميل البيانات',
                textAlign: TextAlign.center,
                style: GoogleFonts.ibmPlexSansArabic(color: Colors.white, fontSize: 22),
              ),
              const SizedBox(height: 10),
              Text(
                error,
                textAlign: TextAlign.center,
                style: GoogleFonts.ibmPlexSansArabic(color: Colors.white70, fontSize: 14),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBackgroundForStack() {
    return WeatherBackground(
      temperatureC: _currentWeather?.temperatureC ?? 25,
      conditionText: _currentWeather?.conditionText ?? 'مشمس',
    );
  }

  Widget _buildWeatherDetails() {
    return Column(
      children: [
        _buildHeader(),
        const SizedBox(height: 40),
        _buildCurrentDate(),
        const SizedBox(height: 30),
        _buildCenterWeatherIcon(),
        const SizedBox(height: 20),
        _buildTemperature(),
        const SizedBox(height: 30),
        _buildMinMaxTemperature(),
        const SizedBox(height: 30),
        _buildHumidityInfo(),
        const SizedBox(height: 30),
        // تم تكبير وتوضيح هذا العنصر بناءً على طلبك
        _buildLastUpdateInfo(),
      ],
    );
  }

  Widget _buildHeader() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        GestureDetector(
          onTap: _showGovernorateDialog,
          child: Row(
            children: [
              const FaIcon(
                FontAwesomeIcons.locationDot,
                color: Colors.white,
                size: 20,
              ),
              const SizedBox(width: 8),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    cityNamesArabic[selectedCity] ?? selectedCity,
                    style: GoogleFonts.ibmPlexSansArabic(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Text(
                    governorateNamesArabic[selectedGovernorate] ??
                        selectedGovernorate,
                    style: GoogleFonts.ibmPlexSansArabic(
                      color: Colors.white.withOpacity(0.8),
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
              const SizedBox(width: 5),
              const FaIcon(
                FontAwesomeIcons.chevronDown,
                color: Colors.white,
                size: 14,
              ),
            ],
          ),
        ),
        // تم استبدال "آخر تحديث" بأيقونة التقويم
        // تم إضافة تأثير انتقالي عند الضغط عليها
        IconButton(
          icon: const FaIcon(
            FontAwesomeIcons.calendar,
            color: Colors.white,
            size: 20,
          ),
          onPressed: () {
            Navigator.of(context).push(
              PageRouteBuilder(
                pageBuilder: (context, animation, secondaryAnimation) =>
                    const WeatherDataPage(),
                transitionsBuilder:
                    (context, animation, secondaryAnimation, child) {
                      return ScaleTransition(
                        scale: Tween<double>(begin: 0.8, end: 1.0).animate(
                          CurvedAnimation(
                            parent: animation,
                            curve: Curves.easeOut,
                          ),
                        ),
                        child: FadeTransition(
                          opacity: Tween<double>(begin: 0.0, end: 1.0).animate(
                            CurvedAnimation(
                              parent: animation,
                              curve: Curves.easeOut,
                            ),
                          ),
                          child: child,
                        ),
                      );
                    },
              ),
            );
          },
        ),
      ],
    );
  }

  Widget _buildCurrentDate() {
    String dateToShow = lastUpdatedDate.isNotEmpty
        ? lastUpdatedDate
        : ArabicDateFormatter.formatFullDate(DateTime.now());
    return Text(
      dateToShow,
      style: GoogleFonts.ibmPlexSansArabic(
        color: Colors.white,
        fontSize: 24,
        fontWeight: FontWeight.w600,
      ),
    );
  }

  Widget _buildCenterWeatherIcon() {
    if (_hasNetworkError || _currentWeather == null) {
      return _buildInfoPlaceholder(
        _hasNetworkError ? FontAwesomeIcons.wifi : FontAwesomeIcons.question,
      );
    }
    return Center(
      child: Container(
        padding: const EdgeInsets.all(30),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.15),
          shape: BoxShape.circle,
          border: Border.all(color: Colors.white.withOpacity(0.3), width: 2),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              blurRadius: 20,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: FaIcon(
          WeatherBackground.getWeatherIcon(_currentWeather!.conditionText),
          size: 100,
          color: Colors.white,
        ),
      ),
    );
  }

  Widget _buildTemperature() {
    if (_hasNetworkError || _currentWeather == null) {
      return Column(
        children: [
          Text(
            '--°',
            style: GoogleFonts.ibmPlexSansArabic(
              color: Colors.white,
              fontSize: 80,
              fontWeight: FontWeight.w300,
              height: 0.8,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            _hasNetworkError ? 'لا يوجد اتصال بالشبكة' : 'خطأ',
            style: GoogleFonts.ibmPlexSansArabic(color: Colors.white, fontSize: 20),
          ),
        ],
      );
    }
    return Column(
      children: [
        Text(
          '${_currentWeather!.temperatureC.round()}°',
          style: GoogleFonts.ibmPlexSansArabic(
            color: Colors.white,
            fontSize: 80,
            fontWeight: FontWeight.w300,
            height: 0.8,
          ),
        ),
        const SizedBox(height: 10),
        Text(
          _currentWeather!.conditionText,
          style: GoogleFonts.ibmPlexSansArabic(color: Colors.white, fontSize: 20),
        ),
      ],
    );
  }

  Widget _buildMinMaxTemperature() {
    if (_hasNetworkError || _currentWeather == null) {
      return _buildMinMaxPlaceholder();
    }
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 24),
      decoration: _getCardDecoration(),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          _buildTempColumn(
            'العظمى',
            FontAwesomeIcons.temperatureHigh,
            '${_currentWeather!.maxTempC.round()}°',
          ),
          Container(height: 60, width: 1, color: Colors.white.withOpacity(0.3)),
          _buildTempColumn(
            'الصغرى',
            FontAwesomeIcons.temperatureLow,
            '${_currentWeather!.minTempC.round()}°',
          ),
        ],
      ),
    );
  }

  Widget _buildTempColumn(String title, FaIconData icon, String temp) {
    return Column(
      children: [
        FaIcon(icon, color: Colors.white.withOpacity(0.8), size: 24),
        const SizedBox(height: 8),
        Text(
          title,
          style: GoogleFonts.ibmPlexSansArabic(
            color: Colors.white.withOpacity(0.8),
            fontSize: 14,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          temp,
          style: GoogleFonts.ibmPlexSansArabic(
            color: Colors.white,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }

  Widget _buildHumidityInfo() {
    if (_hasNetworkError || _currentWeather == null) {
      return _buildHumidityPlaceholder();
    }
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: _getCardDecoration(),
      child: Column(
        children: [
          FaIcon(
            FontAwesomeIcons.droplet,
            color: Colors.white.withOpacity(0.8),
            size: 24,
          ),
          const SizedBox(height: 12),
          Text(
            'الرطوبة',
            style: GoogleFonts.ibmPlexSansArabic(
              color: Colors.white.withOpacity(0.8),
              fontSize: 16,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            '${_currentWeather!.humidity}%',
            style: GoogleFonts.ibmPlexSansArabic(
              color: Colors.white,
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLastUpdateInfo() {
    String textToShow = lastUpdated.isNotEmpty ? 'آخر تحديث: $lastUpdated' : '';
    return Text(
      textToShow,
      style: GoogleFonts.ibmPlexSansArabic(
        color: Colors.white.withOpacity(0.8),
        fontSize: 18, // تم تكبير حجم الخط
        fontWeight: FontWeight.bold, // تم جعل الخط عريض
      ),
    );
  }

  BoxDecoration _getCardDecoration() {
    return BoxDecoration(
      color: Colors.white.withOpacity(0.15),
      borderRadius: BorderRadius.circular(20),
      border: Border.all(color: Colors.white.withOpacity(0.3), width: 2),
      boxShadow: [
        BoxShadow(
          color: Colors.black.withOpacity(0.1),
          blurRadius: 10,
          offset: const Offset(0, 5),
        ),
      ],
    );
  }

  Widget _buildInfoPlaceholder(FaIconData icon) {
    return Center(
      child: Container(
        padding: const EdgeInsets.all(30),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.15),
          shape: BoxShape.circle,
          border: Border.all(color: Colors.white.withOpacity(0.3), width: 2),
        ),
        child: FaIcon(icon, size: 100, color: Colors.white.withOpacity(0.7)),
      ),
    );
  }

  Widget _buildMinMaxPlaceholder() {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 24),
      decoration: _getCardDecoration(),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          _buildTempColumn('العظمى', FontAwesomeIcons.temperatureHigh, '--°'),
          Container(height: 60, width: 1, color: Colors.white.withOpacity(0.3)),
          _buildTempColumn('الصغرى', FontAwesomeIcons.temperatureLow, '--°'),
        ],
      ),
    );
  }

  Widget _buildHumidityPlaceholder() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: _getCardDecoration(),
      child: Column(
        children: [
          FaIcon(
            FontAwesomeIcons.droplet,
            color: Colors.white.withOpacity(0.8),
            size: 24,
          ),
          const SizedBox(height: 12),
          Text(
            'الرطوبة',
            style: GoogleFonts.ibmPlexSansArabic(
              color: Colors.white.withOpacity(0.8),
              fontSize: 16,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            '--%',
            style: GoogleFonts.ibmPlexSansArabic(
              color: Colors.white,
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}
