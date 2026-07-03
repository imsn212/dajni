import 'package:flutter/material.dart';
import 'package:dajn/pages/settings/settings_page.dart';
import 'package:dajn/pages/weather/weather_details_page.dart';

// تم تحويل HomeHeader إلى StatefulWidget للسماح بتغيير الأيقونة بناءً على الوقت
class HomeHeader extends StatefulWidget {
  const HomeHeader({super.key});

  @override
  State<HomeHeader> createState() => _HomeHeaderState();
}

class _HomeHeaderState extends State<HomeHeader> {

  // دالة لتحديد صورة الطقس بناءً على الوقت الحالي
  String _getWeatherImageBasedOnTime() {
    final now = DateTime.now();
    final hour = now.hour;

    // صباحًا (5ص - 11ص): سحابة
    if (hour >= 5 && hour < 11) {
      return 'assets/images/weather_1.png';
    } 
    // ظهراً (11ص - 5م): شمس
    else if (hour >= 11 && hour < 17) {
      return 'assets/images/weather_2.png';
    } 
    // مساءً (5م - 8م): سحابة وشمس
    else if (hour >= 17 && hour < 20) {
      return 'assets/images/weather_3.png';
    } 
    // ليلاً (8م - 5ص): هلال
    else {
      return 'assets/images/weather_4.png';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          const Text(
            'داجن',
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: Color(0xFFE74C3C),
              shadows: [
                Shadow(
                  blurRadius: 3,
                  color: Colors.black26,
                  offset: Offset(0, 1),
                ),
              ],
            ),
          ),
          Align(
            alignment: Alignment.centerLeft,
            child: GestureDetector(
              onTap: () {
                Navigator.of(context).push(
                  PageRouteBuilder(
                    pageBuilder: (context, animation, secondaryAnimation) =>
                        const WeatherDetailsPage(),
                    transitionsBuilder: (context, animation, secondaryAnimation, child) {
                      const begin = Offset(-1.0, 0.0);
                      const end = Offset.zero;
                      const curve = Curves.easeInOut;

                      final tween = Tween(begin: begin, end: end)
                          .chain(CurveTween(curve: curve));
                      final offsetAnimation = animation.drive(tween);

                      return SlideTransition(
                        position: offsetAnimation,
                        child: child,
                      );
                    },
                  ),
                );
              },
              child: Padding(
                padding: const EdgeInsets.all(8.0),
                child: Image.asset(
                  _getWeatherImageBasedOnTime(),
                  width: 32, // تم تعديل الحجم هنا
                  height: 32, // تم تعديل الحجم هنا
                ),
              ),
            ),
          ),
          Align(
            alignment: Alignment.centerRight,
            child: GestureDetector(
              onTap: () {
                Navigator.of(context).push(
                  PageRouteBuilder(
                    pageBuilder: (context, animation, secondaryAnimation) =>
                        const SettingsPage(),
                    transitionsBuilder: (context, animation, secondaryAnimation, child) {
                      const begin = Offset(1.0, 0.0);
                      const end = Offset.zero;
                      const curve = Curves.easeInOut;

                      final tween = Tween(begin: begin, end: end)
                          .chain(CurveTween(curve: curve));
                      final offsetAnimation = animation.drive(tween);

                      return SlideTransition(
                        position: offsetAnimation,
                        child: child,
                      );
                    },
                  ),
                );
              },
              child: const Padding(
                padding: EdgeInsets.all(8.0),
                child: Icon(
                  Icons.settings,
                  color: Color(0xFF7F8C8D),
                  size: 24,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
