// ═══════════════════════════════════════════════════════════════
// DiseasesService - خدمة بيانات الأمراض الكاملة (data_diseases)
// ═══════════════════════════════════════════════════════════════
// هذه الخدمة مخصصة حصراً لتحميل بيانات مجلد data_diseases
// تستخدم Map للكاش بدلاً من List لضمان البحث بـ O(1)
// لا تتواصل هذه الخدمة مع data_symptoms بأي شكل
// ═══════════════════════════════════════════════════════════════

import 'dart:convert';
import 'package:flutter/services.dart';
import '../models/disease_model.dart';

class DiseasesService {
  // ─── الكاش الرئيسي: Map بدلاً من List لسرعة البحث O(1) ───
  // المفتاح هو disease_id والقيمة هي النموذج الكامل للمرض
  static final Map<String, DiseaseModel> _diseaseMap = {};

  // علامة لمعرفة هل تم تحميل الكاش الكامل مسبقاً
  static bool _allLoaded = false;

  // قائمة الأنظمة (الأجهزة) الموجودة في data_diseases
  // يجب تحديث هذه القائمة عند إضافة نظام جديد
  static const List<String> _systems = [
    'respiratory',
    'digestive',
    'nervous',
    'skeletal',
    'skin_feathers',
    'reproductive',
    'immune',
    'nutritional_metabolic',
  ];

  // ─────────────────────────────────────────────────────
  // الدالة الرئيسية: البحث عن مرض بالـ ID
  // ─────────────────────────────────────────────────────

  /// البحث عن مرض كامل من data_diseases باستخدام disease_id
  /// يبحث في الكاش أولاً (O(1))، ثم يحمّل من الملفات إن لم يجد
  /// إذا لم يُعثر على المرض، يرجع null - لا يوجد fallback خاطئ
  static Future<DiseaseModel?> getById(String diseaseId) async {
    // التحقق من الكاش أولاً - O(1)
    if (_diseaseMap.containsKey(diseaseId)) {
      return _diseaseMap[diseaseId];
    }

    // البحث في ملفات data_diseases بالترتيب
    return await _loadFromFiles(diseaseId);
  }

  /// التحقق من وجود مرض في الكاش دون تحميل
  static bool isCached(String diseaseId) {
    return _diseaseMap.containsKey(diseaseId);
  }

  // ─────────────────────────────────────────────────────
  // تحميل مجموعة من الأمراض بقائمة IDs
  // ─────────────────────────────────────────────────────

  /// تحميل عدة أمراض بقائمة معرفات دفعة واحدة
  /// يُستخدم عند الحاجة لعرض قائمة أمراض محددة
  static Future<Map<String, DiseaseModel>> getByIds(
    List<String> diseaseIds,
  ) async {
    // نتيجة البحث - Map لضمان عدم التكرار
    final Map<String, DiseaseModel> result = {};

    for (final id in diseaseIds) {
      // البحث في الكاش المحلي أولاً
      if (_diseaseMap.containsKey(id)) {
        result[id] = _diseaseMap[id]!;
        continue;
      }

      // تحميل من الملفات إذا لم يوجد في الكاش
      final disease = await _loadFromFiles(id);
      if (disease != null) {
        result[id] = disease;
      }
      // إذا لم يُعثر على المرض، لا نُضيفه للنتيجة - لا fallback خاطئ
    }

    return result;
  }

  // ─────────────────────────────────────────────────────
  // التحميل المسبق: تحميل الكاش في الخلفية
  // ─────────────────────────────────────────────────────

  /// تحميل جميع الأمراض في الخلفية وتخزينها في الكاش
  /// يُستدعى عند بدء تشغيل صفحة الأمراض لتسريع التنقل لاحقاً
  static Future<void> preloadAll() async {
    // تجنب إعادة التحميل إذا تم بالفعل
    if (_allLoaded) return;

    for (final system in _systems) {
      try {
        // تحميل ملف السجل (registry) لكل نظام
        final registryString = await rootBundle.loadString(
          'assets/data_diseases/$system/$system.json',
        );
        final registryData =
            json.decode(registryString) as Map<String, dynamic>;
        final diseaseEntries =
            registryData['diseases'] as List<dynamic>? ?? [];

        // تحميل كل مرض من السجل
        for (final entry in diseaseEntries) {
          final diseaseId = entry['id'] as String? ?? '';
          final diseaseFile = entry['file'] as String? ?? '';

          // تخطي الإدخالات الناقصة
          if (diseaseId.isEmpty || diseaseFile.isEmpty) continue;

          // لا نُعيد التحميل إذا موجود في الكاش
          if (_diseaseMap.containsKey(diseaseId)) continue;

          try {
            final jsonString = await rootBundle.loadString(
              'assets/data_diseases/$system/$diseaseFile',
            );
            final diseaseData =
                json.decode(jsonString) as Map<String, dynamic>;
            // تخزين في الكاش بالـ ID كمفتاح
            _diseaseMap[diseaseId] = DiseaseModel.fromJson(diseaseData);
          } catch (_) {
            // تخطي الملفات التالفة دون إيقاف التحميل
          }
        }
      } catch (_) {
        // تخطي الأنظمة التي لا يوجد لها ملف registry
      }
    }

    _allLoaded = true;
  }

  // ─────────────────────────────────────────────────────
  // الدوال الداخلية
  // ─────────────────────────────────────────────────────

  /// البحث في ملفات data_diseases عن مرض بالـ ID
  /// يبحث في كل نظام حتى يجد المرض أو ينتهي من الأنظمة
  /// إذا وجده، يحفظه في الكاش لتسريع البحث القادم
  static Future<DiseaseModel?> _loadFromFiles(String diseaseId) async {
    for (final system in _systems) {
      try {
        // محاولة تحميل الملف المباشر بالـ ID
        final jsonString = await rootBundle.loadString(
          'assets/data_diseases/$system/$diseaseId.json',
        );
        final diseaseData = json.decode(jsonString) as Map<String, dynamic>;
        final disease = DiseaseModel.fromJson(diseaseData);

        // حفظ في الكاش لتسريع الطلبات القادمة
        _diseaseMap[diseaseId] = disease;
        return disease;
      } catch (_) {
        // المرض غير موجود في هذا النظام - نكمل البحث
        continue;
      }
    }

    // لم يُعثر على المرض في أي نظام
    return null;
  }

  /// مسح كاش الأمراض (مفيد عند تحديث البيانات)
  static void clearCache() {
    _diseaseMap.clear();
    _allLoaded = false;
  }

  /// الحصول على عدد الأمراض المحمّلة في الكاش
  static int get cachedCount => _diseaseMap.length;

  /// الحصول على نسخة للقراءة فقط من الكاش
  static Map<String, DiseaseModel> get diseaseMap =>
      Map.unmodifiable(_diseaseMap);
}
