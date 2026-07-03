// unit_converter.dart
// ═══════════════════════════════════════════════════════════════════════
// تحويل الوحدات — مرجع مركزي لكل التحويلات المستخدمة في التهوية
// ═══════════════════════════════════════════════════════════════════════

/// تحويل وحدات التهوية والحرارة
class UnitConverter {

  // ── تدفق الهواء ──────────────────────────────────────────────────

  /// CFM → م³/ساعة
  static double cfmToM3h(double cfm) => cfm * 1.69901;

  /// م³/ساعة → CFM
  static double m3hToCfm(double m3h) => m3h * 0.58858;

  /// م³/ساعة → لتر/ثانية
  static double m3hToLps(double m3h) => m3h / 3.6;

  /// لتر/ثانية → م³/ساعة
  static double lpsToM3h(double lps) => lps * 3.6;

  // ── الطاقة ────────────────────────────────────────────────────────

  /// كيلوواط → BTU/ساعة
  static double kwToBtuH(double kw) => kw * 3412.14;

  /// BTU/ساعة → كيلوواط
  static double btuHToKw(double btu) => btu / 3412.14;

  /// وات → كيلو كالوري/ساعة
  static double wToKcalH(double watts) => watts * 0.859845;

  // ── الحرارة ────────────────────────────────────────────────────────

  /// فهرنهايت → مئوية
  static double fToC(double f) => (f - 32) * 5 / 9;

  /// مئوية → فهرنهايت
  static double cToF(double c) => c * 9 / 5 + 32;

  // ── الأطوال والمساحات ──────────────────────────────────────────────

  /// قدم مربع → متر مربع
  static double sqftToSqm(double sqft) => sqft * 0.092903;

  /// متر مربع → قدم مربع
  static double sqmToSqft(double sqm) => sqm / 0.092903;

  /// قدم → متر
  static double ftToM(double ft) => ft * 0.3048;

  /// متر → قدم
  static double mToFt(double m) => m / 0.3048;

  // ── الضغط ──────────────────────────────────────────────────────────

  /// باسكال → إنش ماء
  static double paToInH2O(double pa) => pa * 0.00401865;

  /// إنش ماء → باسكال
  static double inH2OToPa(double inH2O) => inH2O / 0.00401865;

  // ── الوزن ──────────────────────────────────────────────────────────

  /// جرام → كيلوجرام
  static double gToKg(double g) => g / 1000.0;

  /// كيلوجرام → جرام
  static double kgToG(double kg) => kg * 1000.0;
}
