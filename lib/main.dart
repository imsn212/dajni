// lib/main.dart

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:dajn/utils/app_routes.dart';
import 'package:dajn/pages/weather/utils/app_preferences.dart';
import 'package:dajn/isar_database/isar_service.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

// ✅ مهم جدًا لتشغيل async قبل runApp
void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // ✅ تحميل SharedPreferences
  await AppPreferences.init();

  // ✅ تهيئة قاعدة البيانات
  await IsarService().init();

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'تطبيق داجني',
      debugShowCheckedModeBanner: false,

      // ✅ اللغة الوحيدة: عربي
      supportedLocales: const [Locale('ar', '')],
      locale: const Locale('ar', ''),

      // ✅ دعم RTL + النصوص العربية
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],

      // خط افتراضي)
      theme: ThemeData(
        primarySwatch: Colors.blue,
        visualDensity: VisualDensity.adaptivePlatformDensity,
        textTheme: GoogleFonts.ibmPlexSansArabicTextTheme(),
      ),

      // ✅ استخدام routes
      initialRoute: AppRoutes.home,
      routes: AppRoutes.routes,
    );
  }
}
