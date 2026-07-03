// ============================================================
// خدمة شركات العلف - Feed Company API Service
// ============================================================
// مسؤولة عن جلب بيانات شركات العلف من الـ Backend
// تستخدم مكتبة dio للاتصال بالـ API
// ============================================================

import 'package:dio/dio.dart';
import '../models/feed_company_model.dart';

/// خدمة الاتصال بـ API شركات العلف
/// تتواصل مع الـ Backend لجلب بيانات الشركات وأسعار العلف
class FeedCompanyService {
  // ============================================================
  // الإعدادات الأساسية
  // ============================================================

  /// عنوان الـ Backend الأساسي
  /// 10.0.2.2 هو عنوان localhost من داخل محاكي Android
  static const String _baseUrl = 'http://10.0.2.2:3000';

  /// نقطة النهاية لجلب بيانات شركات العلف
  static const String _feedEndpoint = '/api/feed';

  /// كائن dio مع الإعدادات الافتراضية
  final Dio _dio;

  // ============================================================
  // المُنشئ
  // ============================================================

  /// إنشاء الخدمة مع إعدادات dio
  FeedCompanyService()
    : _dio = Dio(
        BaseOptions(
          // عنوان الـ API الأساسي
          baseUrl: _baseUrl,
          // مهلة الاتصال: 15 ثانية
          connectTimeout: const Duration(seconds: 15),
          // مهلة استقبال البيانات: 15 ثانية
          receiveTimeout: const Duration(seconds: 15),
          // نوع البيانات المتوقعة
          headers: {
            'Content-Type': 'application/json',
            'Accept': 'application/json',
          },
        ),
      );

  // ============================================================
  // الدوال
  // ============================================================

  /// جلب جميع بيانات شركات العلف من الـ API
  /// تُرجع كائن FeedCompanyResponse يحتوي على قائمة الشركات
  /// تُلقي Exception في حالة فشل الطلب
  Future<FeedCompanyResponse> fetchFeedCompanies() async {
    try {
      // إرسال طلب GET لجلب البيانات
      final response = await _dio.get(_feedEndpoint);

      // التحقق من نجاح الطلب (كود 200)
      if (response.statusCode == 200) {
        // تحويل الاستجابة من JSON إلى كائن FeedCompanyResponse
        return FeedCompanyResponse.fromJson(
          response.data as Map<String, dynamic>,
        );
      } else {
        // في حالة كود استجابة غير متوقع
        throw Exception('فشل تحميل البيانات: كود ${response.statusCode}');
      }
    } on DioException catch (e) {
      // ============================================================
      // التعامل مع أخطاء dio المختلفة
      // ============================================================

      if (e.type == DioExceptionType.connectionTimeout ||
          e.type == DioExceptionType.receiveTimeout) {
        // انتهت مهلة الاتصال
        throw Exception(
          'انتهت مهلة الاتصال بالخادم. تأكد من اتصالك بالإنترنت.',
        );
      } else if (e.type == DioExceptionType.connectionError) {
        // لا يمكن الاتصال بالخادم
        throw Exception('لا يمكن الاتصال بالخادم. تأكد من تشغيل الـ Backend.');
      } else if (e.response != null) {
        // الخادم أرجع خطأ
        throw Exception(
          'خطأ من الخادم: ${e.response?.statusCode ?? "غير معروف"}',
        );
      } else {
        // خطأ غير متوقع
        throw Exception('خطأ في الاتصال: ${e.message ?? "غير معروف"}');
      }
    } catch (e) {
      // أخطاء أخرى غير متوقعة
      throw Exception('حدث خطأ غير متوقع: $e');
    }
  }
}
