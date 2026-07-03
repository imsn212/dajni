// ventilation_analysis_result.dart
// نموذج نتائج التحليل الذكي للتهوية

import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';

class VentilationAnalysisResult {
  // ── بيانات العنبر ──────────────────────────────────
  final double houseVolume;       // م³
  final double floorArea;         // م²
  final double crossSectionArea;  // م² (عرض × ارتفاع)

  // ── بيانات الطيور ──────────────────────────────────
  final double totalLiveWeight;   // كجم

  // ── التهوية المطلوبة ────────────────────────────────
  final double requiredMinVent;    // م³/ساعة (الحد الأدنى)
  final double requiredMaxVent;    // م³/ساعة (الحد الأقصى)
  final double requiredVentPerKg;  // م³/ساعة/كجم المطلوب
  final double fansRequiredMin;    // المراوح المطلوبة للتهوية الدنيا
  final double fansRequiredMax;    // المراوح المطلوبة للتهوية القصوى
  
  // ── توصيات النهار والليل ────────────────────────────
  final double dayRequiredVent;    // التهوية المطلوبة نهاراً (م³/ساعة)
  final double nightRequiredVent;  // التهوية المطلوبة ليلاً (م³/ساعة)

  // ── التهوية الفعلية ─────────────────────────────────
  final double actualVentilation;  // م³/ساعة
  final double actualVentPerKg;    // م³/ساعة/كجم فعلي

  // ── سرعة الهواء ─────────────────────────────────────
  final double airSpeedMs;         // م/ثانية
  final String airSpeedStatus;
  final Color  airSpeedColor;

  // ── الفتحات (اختياري) ───────────────────────────────
  final double? inletArea;         // م²
  final double? inletAirSpeed;     // م/ثانية
  final String? inletStatus;
  final Color?  inletColor;

  // ── خلايا التبريد (اختياري) ─────────────────────────
  final double? coolingPadArea;    // م²
  final String? coolingPadStatus;
  final Color?  coolingPadColor;
  final String? coolingRecommendation;

  // ── ACH ─────────────────────────────────────────────
  final double ach;
  final String achStatus;
  final Color  achColor;

  // ── حالة التهوية ────────────────────────────────────
  final String ventStatus;         // 'low' | 'normal' | 'high'
  final String ventStatusLabel;
  final Color  ventStatusColor;
  final double ventEfficiency;     // نسبة % (actual / required)

  // ── التقييم الشامل ───────────────────────────────────
  final double score;              // 0–100
  final String status;             // 'good' | 'warning' | 'critical'
  final Color  statusColor;

  // ── تحليل البيئة ─────────────────────────────────────
  final double idealTemp;
  final double effectiveTemp;      // الحرارة المحسوسة (مع اعتبار الرطوبة وسرعة الهواء)
  final double tempDiff;
  final bool   heatStress;
  final bool   coldStress;
  final String tempStatus;
  final Color  tempColor;
  final String effectiveTempStatus;
  final Color  effectiveTempColor;
  final String humidStatus;
  final Color  humidColor;
  final double stockingDensity;    // كجم / م²
  final String densityStatus;
  final Color  densityColor;

  // ── ربط التهوية بالعلف ──────────────────────────────
  final double? expectedFeedKg;
  final double? actualFeedKg;
  final double? feedPerformance;   // %
  final String? feedVentCorrelation;
  final Color?  feedCorrelationColor;

  // ── التدفئة ──────────────────────────────────────────
  final double? heatingDeficit;    // كيلوواط (إذا كانت الحرارة أقل من المطلوب)

  // ── الحرارة وإنتاج الطاقة للطيور ────────────────────
  final double totalHeatProductionW;      // وات
  final double totalHeatProductionKcal;   // كيلو كالوري/ساعة

  final double airSpeedMin;               // سرعة الهواء عند التهوية الدنيا
  final double effectiveTempMin;          // الحرارة المحسوسة عند التهوية الدنيا

  final double airSpeedMax;               // سرعة الهواء عند التهوية القصوى
  final double effectiveTempMax;          // الحرارة المحسوسة عند التهوية القصوى

  // ── المشاكل والتوصيات ───────────────────────────────
  final List<String> problems;
  final List<String> recommendations;

  // ── بيانات الرسم البياني ────────────────────────────
  final List<FlSpot> ventMinChart;    // الحد الأدنى حسب العمر
  final List<FlSpot> ventMaxChart;    // الحد الأقصى حسب العمر
  final List<FlSpot> ventActualLine;  // الفعلي (خط أفقي)

  // ── مدخلات للعرض ─────────────────────────────────────
  final int    birdCount;
  final int    age;
  final double insideTemp;
  final double outsideTempDay;
  final double outsideTempNight;
  final double humidity;
  final int    fanCount;
  final double fanCapacityM3h;
  final double fanEfficiency;
  final double dutyPercent;

  const VentilationAnalysisResult({
    required this.houseVolume,
    required this.floorArea,
    required this.crossSectionArea,
    required this.totalLiveWeight,
    required this.requiredMinVent,
    required this.requiredMaxVent,
    required this.requiredVentPerKg,
    required this.fansRequiredMin,
    required this.fansRequiredMax,
    required this.dayRequiredVent,
    required this.nightRequiredVent,
    required this.actualVentilation,
    required this.actualVentPerKg,
    required this.airSpeedMs,
    required this.airSpeedStatus,
    required this.airSpeedColor,
    this.inletArea,
    this.inletAirSpeed,
    this.inletStatus,
    this.inletColor,
    this.coolingPadArea,
    this.coolingPadStatus,
    this.coolingPadColor,
    this.coolingRecommendation,
    required this.ach,
    required this.achStatus,
    required this.achColor,
    required this.ventStatus,
    required this.ventStatusLabel,
    required this.ventStatusColor,
    required this.ventEfficiency,
    required this.score,
    required this.status,
    required this.statusColor,
    required this.idealTemp,
    required this.effectiveTemp,
    required this.tempDiff,
    required this.heatStress,
    required this.coldStress,
    required this.tempStatus,
    required this.tempColor,
    required this.effectiveTempStatus,
    required this.effectiveTempColor,
    required this.humidStatus,
    required this.humidColor,
    required this.stockingDensity,
    required this.densityStatus,
    required this.densityColor,
    this.expectedFeedKg,
    this.actualFeedKg,
    this.feedPerformance,
    this.feedVentCorrelation,
    this.feedCorrelationColor,
    this.heatingDeficit,
    required this.totalHeatProductionW,
    required this.totalHeatProductionKcal,
    required this.airSpeedMin,
    required this.effectiveTempMin,
    required this.airSpeedMax,
    required this.effectiveTempMax,
    required this.problems,
    required this.recommendations,
    required this.ventMinChart,
    required this.ventMaxChart,
    required this.ventActualLine,
    required this.birdCount,
    required this.age,
    required this.insideTemp,
    required this.outsideTempDay,
    required this.outsideTempNight,
    required this.humidity,
    required this.fanCount,
    required this.fanCapacityM3h,
    required this.fanEfficiency,
    required this.dutyPercent,
  });
}
