// ═══════════════════════════════════════════════════════════════
// SymptomsService - خدمة بيانات الأعراض الخفيفة (data_symptoms)
// ═══════════════════════════════════════════════════════════════
// هذه الخدمة مخصصة حصراً لتحميل بيانات مجلد data_symptoms
// تعيد BodyPartModel التي تحتوي على List<SymptomEntryModel>
// لا تتواصل هذه الخدمة مع data_diseases بأي شكل
// ═══════════════════════════════════════════════════════════════

import 'dart:convert';
import 'package:flutter/services.dart';
import '../models/body_part_model.dart';

class SymptomsService {
  // ─── الكاش: مسار الملف → BodyPartModel ───
  // نستخدم مسار الملف كمفتاح لأن نفس الـ ID قد يُستخدم في مجلدات مختلفة
  static final Map<String, BodyPartModel> _partsCache = {};

  // كاش فهرس data_symptoms لتسريع البحث عن مسارات الملفات
  static List<Map<String, dynamic>>? _indexCache;

  // ─────────────────────────────────────────────────────
  // الدالة الرئيسية: تحميل جزء تشريحي بالـ ID
  // ─────────────────────────────────────────────────────

  /// تحميل بيانات جزء تشريحي من data_symptoms
  /// يعيد BodyPartModel مع قائمة SymptomEntryModel (بيانات خفيفة)
  /// لا يوجد خلط مع DiseaseModel هنا
  static Future<BodyPartModel> loadPart(String partIdOrFile) async {
    // البحث في الكاش أولاً
    if (_partsCache.containsKey(partIdOrFile)) {
      return _partsCache[partIdOrFile]!;
    }

    // تحديد مسار الملف من الـ ID أو استخدام المسار مباشرة
    final filePath = await _resolveFilePath(partIdOrFile);

    try {
      final jsonString = await rootBundle.loadString(filePath);
      final jsonData = json.decode(jsonString) as Map<String, dynamic>;

      // تحميل الأجزاء الفرعية بشكل متكرر
      if (jsonData['sub_parts'] != null) {
        final subParts = await _loadSubParts(
          jsonData['sub_parts'] as List<dynamic>,
        );
        // تخزين الأجزاء الفرعية في الـ JSON قبل التحويل
        jsonData['sub_parts'] = subParts.map((sp) => sp.toJson()).toList();
      }

      // تحويل JSON إلى BodyPartModel (يستخدم SymptomEntryModel داخلياً)
      final bodyPart = BodyPartModel.fromJson(jsonData);

      // تخزين في الكاش
      _partsCache[partIdOrFile] = bodyPart;
      _partsCache[bodyPart.id] = bodyPart;

      return bodyPart;
    } catch (e) {
      throw Exception('خطأ في تحميل بيانات الجزء التشريحي "$partIdOrFile": $e');
    }
  }

  // ─────────────────────────────────────────────────────
  // تحميل فهرس data_symptoms
  // ─────────────────────────────────────────────────────

  /// تحميل فهرس data_symptoms/index.json
  /// يُستخدم لمعرفة مسارات الملفات من الـ ID
  static Future<List<Map<String, dynamic>>> loadIndex() async {
    // إرجاع الكاش إذا موجود
    if (_indexCache != null) return _indexCache!;

    try {
      final jsonString = await rootBundle.loadString(
        'assets/data_symptoms/index.json',
      );
      final jsonData = json.decode(jsonString) as List<dynamic>;
      _indexCache = jsonData.cast<Map<String, dynamic>>();
      return _indexCache!;
    } catch (e) {
      // إذا لم يوجد الفهرس، نرجع قائمة فارغة
      return [];
    }
  }

  // ─────────────────────────────────────────────────────
  // الدوال الداخلية
  // ─────────────────────────────────────────────────────

  /// تحديد مسار الملف: إذا كان المدخل ID، نبحث في الفهرس
  /// إذا كان مساراً مباشراً (يحتوي .json)، نستخدمه كما هو
  static Future<String> _resolveFilePath(String partIdOrFile) async {
    // إذا كان مساراً مباشراً للملف
    if (partIdOrFile.contains('.json')) return partIdOrFile;

    // البحث في فهرس data_symptoms
    final index = await loadIndex();
    if (index.isNotEmpty) {
      try {
        final entry = index.firstWhere(
          (item) => item['id'] == partIdOrFile,
        );
        return entry['file'] as String;
      } catch (_) {
        // الـ ID غير موجود في الفهرس
      }
    }

    // محاولة أخيرة: البناء المباشر للمسار
    throw Exception(
      'لم يُعثر على مسار الملف للجزء التشريحي: $partIdOrFile في فهرس data_symptoms',
    );
  }

  /// تحميل الأجزاء الفرعية من data_symptoms بشكل متكرر
  static Future<List<BodyPartModel>> _loadSubParts(
    List<dynamic> subPartsData,
  ) async {
    final List<BodyPartModel> subParts = [];

    for (final subPartInfo in subPartsData) {
      final filePath = subPartInfo['file'] as String?;
      if (filePath == null) continue;

      try {
        final jsonString = await rootBundle.loadString(filePath);
        final jsonData = json.decode(jsonString) as Map<String, dynamic>;

        // تحميل متكرر للأجزاء الفرعية المتداخلة
        if (jsonData['sub_parts'] != null) {
          final nestedSubParts = await _loadSubParts(
            jsonData['sub_parts'] as List<dynamic>,
          );
          jsonData['sub_parts'] =
              nestedSubParts.map((sp) => sp.toJson()).toList();
        }

        final bodyPart = BodyPartModel.fromJson(jsonData);
        subParts.add(bodyPart);

        // تخزين في الكاش
        _partsCache[bodyPart.id] = bodyPart;
        _partsCache[filePath] = bodyPart;
      } catch (e) {
        // تسجيل الخطأ ومتابعة التحميل
        final subPartId = subPartInfo['id'] ?? 'غير محدد';
        assert(
          false,
          '⚠️ خطأ في تحميل الجزء الفرعي "$subPartId" من data_symptoms: $e',
        );
      }
    }

    return subParts;
  }

  /// مسح كاش الأعراض
  static void clearCache() {
    _partsCache.clear();
    _indexCache = null;
  }

  /// التحقق من وجود جزء في الكاش
  static bool isCached(String partId) => _partsCache.containsKey(partId);
}
