// ============================================================
// خدمة الإعلانات - Ad API Service
// ============================================================
// مسؤولة عن جلب بيانات الإعلانات من الـ Backend
// تستخدم مكتبة dio للاتصال بالـ API
// الـ Endpoint: GET /api/ads
// ============================================================

import 'package:dio/dio.dart';
import '../models/ad_model.dart';

/// خدمة الاتصال بـ API الإعلانات
/// تتواصل مع الـ Backend لجلب بيانات الإعلانات
class AdService {
  // ============================================================
  // الإعدادات الأساسية
  // ============================================================

  /// عنوان الـ Backend الأساسي
  /// 10.0.2.2 هو عنوان localhost من داخل محاكي Android
  static const String _baseUrl = 'http://10.0.2.2:3000';

  /// نقطة النهاية لجلب الإعلانات
  static const String _adsEndpoint = '/api/ads';

  /// كائن dio مع الإعدادات الافتراضية
  final Dio _dio;

  // ============================================================
  // المُنشئ
  // ============================================================

  /// إنشاء الخدمة مع إعدادات dio
  /// - مهلة الاتصال: 15 ثانية
  /// - مهلة استقبال البيانات: 15 ثانية
  /// - نوع البيانات: JSON
  AdService()
    : _dio = Dio(
        BaseOptions(
          baseUrl: _baseUrl,
          // مهلة الاتصال - لو ما اتصلش في 15 ثانية يرجع خطأ
          connectTimeout: const Duration(seconds: 15),
          // مهلة استقبال البيانات - لو الرد ما وصلش في 15 ثانية يرجع خطأ
          receiveTimeout: const Duration(seconds: 15),
          // الهيدرز - بنقول للسيرفر إننا عايزين JSON
          headers: {
            'Content-Type': 'application/json',
            'Accept': 'application/json',
          },
        ),
      );

  // ============================================================
  // الدوال
  // ============================================================

  /// جلب جميع الإعلانات من الـ API
  /// تُرجع كائن AdResponse يحتوي على قائمة الإعلانات
  /// تُلقي Exception في حالة فشل الطلب مع رسالة واضحة
  Future<AdResponse> fetchAds() async {
    try {
      // إرسال طلب GET لجلب الإعلانات
      final response = await _dio.get(_adsEndpoint);

      // التحقق من نجاح الطلب (كود 200)
      if (response.statusCode == 200) {
        // تحويل الاستجابة من JSON إلى كائن AdResponse
        return AdResponse.fromJson(response.data as Map<String, dynamic>);
      } else {
        // في حالة كود استجابة غير متوقع
        throw Exception('فشل تحميل الإعلانات: كود ${response.statusCode}');
      }
    } on DioException catch (e) {
      // ============================================================
      // التعامل مع أخطاء dio المختلفة
      // كل نوع خطأ له رسالة واضحة بالعربي
      // ============================================================

      if (e.type == DioExceptionType.connectionTimeout ||
          e.type == DioExceptionType.receiveTimeout) {
        // انتهت مهلة الاتصال - السيرفر بطيء أو مفيش نت
        throw Exception(
          'انتهت مهلة الاتصال بالخادم. تأكد من اتصالك بالإنترنت.',
        );
      } else if (e.type == DioExceptionType.connectionError) {
        // لا يمكن الاتصال بالخادم - السيرفر مش شغال
        throw Exception('لا يمكن الاتصال بالخادم. تأكد من تشغيل الـ Backend.');
      } else if (e.response != null) {
        // الخادم أرجع خطأ (مثلاً 404 أو 500)
        throw Exception(
          'خطأ من الخادم: ${e.response?.statusCode ?? "غير معروف"}',
        );
      } else {
        // خطأ غير متوقع
        throw Exception('خطأ في الاتصال: ${e.message ?? "غير معروف"}');
      }
    } catch (e) {
      // أخطاء أخرى غير متوقعة (مثلاً خطأ في تحويل الـ JSON)
      throw Exception('حدث خطأ غير متوقع: $e');
    }
  }
}
