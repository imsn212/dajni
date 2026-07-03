import 'package:dajn/pages/cycleshome/cycles_home_page.dart';
import '../pages/ads/ui/ads_page.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../pages/home/home_page.dart';
// import '../pages/cycleshome/add_cycles/add_cycles_page.dart'; // File does not exist
import '../pages/settings/settings_page.dart';
import '../pages/settings/location_selection_page.dart';
import '../pages/weather/weather_details_page.dart';
import '../pages/settings/jobs/jobs_page.dart';
import '../pages/weather/weather_data/weather_data_page.dart';

// الصفحات الجديدة
import '../pages/rates/rates_page.dart';
import '../pages/cycleshome/feasibility/feasibility_page.dart';
import '../pages/cycleshome/cycles/cycles_page.dart';
import '../pages/cycleshome/inventory/inventory_page.dart';

// صفحات الحاسبات
import '../pages/rates/performance/ui/performance_page.dart';
import '../pages/rates/husbandry/ui/husbandry_page.dart';
import '../pages/rates/ventilation/ui/ventilation_page.dart';
import '../pages/rates/equipment/ui/equipment_page.dart';
import '../pages/rates/disinfection/ui/disinfection_page.dart';
import '../pages/rates/economics/ui/economics_page.dart';
import '../pages/rates/egg_production/ui/egg_production_page.dart';

// تشريح الدواجن
import '../pages/poultry_anatomy/poultry_anatomy_page.dart';
import '../pages/poultry_anatomy/controllers/poultry_anatomy_controller.dart';
import '../pages/poultry_anatomy/controllers/disease_controller.dart';
import '../pages/poultry_anatomy/controllers/image_controller.dart';
import '../pages/poultry_anatomy/anatomy_view_page.dart';

// تشخيص الأمراض
import '../pages/poultry_anatomy/diagnosis/diagnosis_page.dart';
import '../pages/poultry_anatomy/diagnosis/controllers/diagnosis_controller.dart';

// أدوية الدواجن
import '../pages/poultry_anatomy/pharmaceuticals/pharmaceuticals_page.dart';
import '../pages/poultry_anatomy/pharmaceuticals/controllers/pharmaceuticals_controller.dart';

// أمراض الدواجن
import '../pages/poultry_anatomy/poultry_diseases/poultry_diseases_page.dart';
import '../pages/poultry_anatomy/poultry_diseases/controllers/poultry_diseases_controller.dart';

class AppRoutes {
  static const String home = '/';
  static const String addPage = '/add';
  static const String settings = '/settings';
  static const String locationSelection = '/location';
  static const String weatherDetails = '/weatherDetails';
  static const String jobs = '/jobs';
  static const String weatherData = '/weatherData';

  static const String rates = '/rates';
  static const String studyPlan = '/studyPlan';
  static const String cycles = '/cycles';
  static const String inventory = '/inventory';

  // مسارات الحاسبات
  static const String performance   = '/rates/performance';
  static const String husbandry     = '/rates/husbandry';
  static const String ventilation   = '/rates/ventilation';
  static const String equipment     = '/rates/equipment';
  static const String disinfection  = '/rates/disinfection';
  static const String economics     = '/rates/economics';
  static const String eggProduction = '/rates/egg_production';

  static const String poultryAnatomy = '/poultryAnatomy';
  static const String diagnosis = '/diagnosis'; // مسار صفحة التشخيص
  static const String pharmaceuticals =
      '/pharmaceuticals'; // مسار صفحة أدوية الدواجن
  static const String poultryDiseases =
      '/poultryDiseases'; // مسار صفحة أمراض الدواجن
  static const String ads = '/ads'; // مسار صفحة الإعلانات

  static final Map<String, WidgetBuilder> routes = {
    home: (context) => const HomePage(),
    // addPage: (context) => const AddCyclesPage(), // File does not exist
    settings: (context) => const SettingsPage(),
    locationSelection: (context) => const LocationSelectionPage(),
    weatherDetails: (context) => const WeatherDetailsPage(),
    jobs: (context) => const JobsPage(),
    weatherData: (context) => const WeatherDataPage(),

    rates: (context) => const RatesPage(),
    studyPlan: (context) => const FeasibilityPage(),
    cycles: (context) => const CyclesHomePage(),
    inventory: (context) => InventoryPage(),

    // حاسبات
    performance:   (context) => const PerformancePage(),
    husbandry:     (context) => const HusbandryPage(),
    ventilation:   (context) => const VentilationPage(),
    equipment:     (context) => const EquipmentPage(),
    disinfection:  (context) => const DisinfectionPage(),
    economics:     (context) => const EconomicsPage(),
    eggProduction: (context) => const EggProductionPage(),

    // تشريح الدواجن مع توفير الكنترولرز
    poultryAnatomy: (context) => MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => PoultryAnatomyController()),
        ChangeNotifierProvider(create: (_) => DiseaseController()),
        ChangeNotifierProvider(create: (_) => ImageController()),
      ],
      child: const PoultryAnatomyPage(),
    ),

    // واجهة التشريح المنفصلة
    '/anatomyView': (context) => MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => PoultryAnatomyController()),
        ChangeNotifierProvider(create: (_) => DiseaseController()),
        ChangeNotifierProvider(create: (_) => ImageController()),
      ],
      child: const AnatomyViewPage(),
    ),

    // تشخيص الأمراض
    diagnosis: (context) => ChangeNotifierProvider(
      create: (_) => DiagnosisController(),
      child: const DiagnosisPage(),
    ),

    // أدوية الدواجن
    pharmaceuticals: (context) => ChangeNotifierProvider(
      create: (_) => PharmaceuticalsController(),
      child: const PharmaceuticalsPage(),
    ),

    // أمراض الدواجن
    poultryDiseases: (context) => ChangeNotifierProvider(
      create: (_) => PoultryDiseasesController(),
      child: const PoultryDiseasesPage(),
    ),

    // صفحة الإعلانات
    ads: (context) => const AdsPage(),
  };
}
