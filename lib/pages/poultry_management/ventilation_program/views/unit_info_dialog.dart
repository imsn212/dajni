// unit_info_dialog.dart
// ═══════════════════════════════════════════════════════════════════════
// شرح وحدات القياس — Dialog تفاعلي يشرح كل وحدة مع أمثلة عملية
// يُستخدم في صفحة إعداد العنبر (barn_setup_page) وغيرها
// ═══════════════════════════════════════════════════════════════════════

import 'package:flutter/material.dart';

/// بيانات شرح وحدة القياس
class UnitInfo {
  final String title;
  final String emoji;
  final String description;
  final String? example;
  final Color color;

  const UnitInfo({
    required this.title,
    required this.emoji,
    required this.description,
    this.example,
    this.color = const Color(0xFF00838F),
  });
}

/// شروحات كل وحدات القياس المستخدمة
class UnitInfoData {
  UnitInfoData._();

  /// قدرة الشفاط (م³/ساعة)
  static UnitInfo exhaustCapacity({double? barnVolume}) => UnitInfo(
    title: 'قدرة الشفاط — م³/ساعة',
    emoji: '💨',
    description: 'قدرة سحب الشفاط = كمية الهواء (بالمتر المكعب) '
        'التي يسحبها الشفاط خلال ساعة واحدة.\n\n'
        'كلما زادت القيمة، زاد سحب الهواء وتحسن التغيير.\n\n'
        '🔍 المقاسات الشائعة في مصر:\n'
        '• شفاط 50 بوصة ≈ 35,000 م³/ساعة\n'
        '• شفاط 52 بوصة ≈ 42,000 م³/ساعة\n'
        '• شفاط 54 بوصة ≈ 48,000 م³/ساعة',
    example: barnVolume != null && barnVolume > 0
        ? '💡 لو حجم عنبرك ${barnVolume.toStringAsFixed(0)} م³ وعندك '
            'شفاط بقدرة 35,000 م³/ساعة → هيغير الهواء كله ≈ '
            '${(35000 / barnVolume).toStringAsFixed(1)} مرة في الساعة (ACH)'
        : null,
  );

  /// كفاءة الشفاط (%)
  static const exhaustEfficiency = UnitInfo(
    title: 'كفاءة الشفاط — %',
    emoji: '⚡',
    description: 'نسبة الأداء الفعلي للشفاط مقارنة بأدائه الأصلي.\n\n'
        'الشفاط الجديد = 100%\n\n'
        '📉 العوامل المؤثرة:\n'
        '• تراكم الغبار على الريش → ↓ كفاءة\n'
        '• ارتخاء السيور → ↓ كفاءة 10-15%\n'
        '• عدم صيانة دورية → ↓ كفاءة 15-25%\n\n'
        '💡 قاعدة: شفاط بقدرة 35,000 م³/س وكفاءة 85% = '
        'أداء فعلي 29,750 م³/س فقط!',
  );

  /// قدرة الهيتر (BTU/ساعة)
  static const heaterBTU = UnitInfo(
    title: 'قدرة الهيتر — BTU/ساعة',
    emoji: '🔥',
    description: 'BTU = British Thermal Unit\n'
        'وحدة قياس الطاقة الحرارية التي ينتجها الهيتر في ساعة.\n\n'
        '📐 التحويلات:\n'
        '• 1 BTU = 0.293 وات\n'
        '• 1,000 BTU = 0.293 كيلوواط\n'
        '• 50,000 BTU = 14.65 كيلوواط\n\n'
        '🔍 المقاسات الشائعة:\n'
        '• هيتر صغير: 30,000 BTU (8.8 kW)\n'
        '• هيتر متوسط: 50,000 BTU (14.6 kW)\n'
        '• هيتر كبير: 80,000 BTU (23.4 kW)\n\n'
        '💡 هيتر 50,000 BTU يكفي لتدفئة ≈ 300-400 م² في الشتاء المعتدل.',
    color: Color(0xFFE65100),
  );

  /// المتر المربع (م²) — مساحة
  static const area = UnitInfo(
    title: 'المساحة — م²',
    emoji: '📐',
    description: 'مساحة أرضية العنبر = الطول × العرض.\n\n'
        'تُستخدم في حساب:\n'
        '• كثافة التسكين (كجم/م²)\n'
        '• عدد الطيور المناسب\n'
        '• احتياج التدفئة\n\n'
        '💡 مثال: عنبر 120م × 15م = 1,800 م²',
    color: Color(0xFF1565C0),
  );

  /// المتر المكعب (م³) — حجم
  static const volume = UnitInfo(
    title: 'الحجم — م³',
    emoji: '📦',
    description: 'حجم العنبر = الطول × العرض × الارتفاع.\n\n'
        'يُستخدم في حساب:\n'
        '• معدل تغيير الهواء (ACH)\n'
        '• كمية الهواء المطلوب تبديلها\n\n'
        '💡 مثال: عنبر 120م × 15م × 3م = 5,400 م³\n'
        'يعني الشفاطات لازم تسحب 5,400 م³ عشان تغير الهواء مرة واحدة.',
    color: Color(0xFF00695C),
  );

  /// الضغط (باسكال)
  static const staticPressure = UnitInfo(
    title: 'ضغط الهواء — باسكال (Pa)',
    emoji: '📊',
    description: 'فرق الضغط بين داخل وخارج العنبر.\n\n'
        'لما الشفاطات تشتغل بتسحب الهواء من الداخل → يقل الضغط الداخلي → '
        'الهواء الخارجي يدخل من الفتحات.\n\n'
        '📐 القيم المثالية:\n'
        '• تهوية دنيا: 12-25 Pa\n'
        '• تهوية انتقالية: 15-30 Pa\n'
        '• تهوية نفقية: 25-40 Pa\n\n'
        '⚠️ ضغط عالي جداً = فتحات ضيقة جداً\n'
        '⚠️ ضغط منخفض جداً = فتحات مفتوحة كثير أو تسريب',
    color: Color(0xFF6A1B9A),
  );

  /// سرعة الهواء (م/ثانية)
  static const airSpeed = UnitInfo(
    title: 'سرعة الهواء — م/ثانية',
    emoji: '🌀',
    description: 'سرعة تدفق الهواء داخل العنبر.\n\n'
        'كلما زادت سرعة الهواء → زاد تأثير التبريد على الطائر '
        '(Wind Chill Effect).\n\n'
        '📐 السرعة المثالية حسب العمر:\n'
        '• يوم 1-7: 0.1 - 0.15 م/ث (حركة بسيطة)\n'
        '• يوم 7-14: 0.15 - 0.5 م/ث\n'
        '• يوم 14-21: 0.5 - 1.0 م/ث\n'
        '• يوم 21-28: 1.0 - 2.0 م/ث\n'
        '• يوم 28-35: 2.0 - 3.0 م/ث (نفقية كاملة)\n\n'
        '⚠️ سرعة عالية + عمر صغير = إجهاد برد خطير!',
    color: Color(0xFF00838F),
  );

  /// نوع التربية — أرضي vs بطاريات
  static const farmingType = UnitInfo(
    title: 'نوع التربية — أرضي vs بطاريات',
    emoji: '🐔',
    description: '🟢 تربية أرضي (Floor / Litter):\n'
        '• الطيور على فرشة (نشارة خشب / تبن)\n'
        '• تحتاج تهوية أكثر بـ 15% لمكافحة:\n'
        '  - رطوبة الفرشة (12-25% مثالي)\n'
        '  - تراكم الأمونيا من الفضلات\n'
        '  - الغبار والجراثيم\n\n'
        '🟡 تربية بطاريات (Battery / Cage):\n'
        '• الطيور في أقفاص مرتفعة\n'
        '• الفضلات تُزال بسيور/كشط\n'
        '• التحكم البيئي أسهل\n'
        '• لا تحتاج تهوية إضافية للأمونيا',
    color: Color(0xFFF57C00),
  );
  /// سُمك خلايا التبريد (سم)
  static const coolingPadThickness = UnitInfo(
    title: 'سُمك خلايا التبريد',
    emoji: '❄️',
    description: 'سُمك خلية التبريد يحدد مسار الهواء خلالها ودرجة التبريد:\n\n'
        '📐 مقارنة السُمك:\n'
        '• 5 سم: سرعة هواء موصى بها 1.0–1.5 م/ث | تبريد خفيف\n'
        '• 10 سم: سرعة هواء موصى بها 0.75–1.25 م/ث | تبريد متوسط\n'
        '• 15 سم: سرعة هواء موصى بها 0.75–1.5 م/ث | أفضل تبريد\n\n'
        '💡 كلما زاد السُمك:\n'
        '• مسار الهواء أطول → تبريد أعمق\n'
        '• كفاءة تبخير أعلى\n'
        '• لكن مقاومة هواء أكبر (تحتاج شفاطات أقوى)\n\n'
        '🇲🇵 في مصر: يُستخدم السُمك 10 وال 15 سم في معظم العنابر الحديثة',
    color: Color(0xFF0288D1),
  );

  /// حساسات الحرارة
  static const tempSensor = UnitInfo(
    title: 'حساسات الحرارة 🌡️',
    emoji: '🌡️',
    description: 'توزيع حساسات الحرارة لازم يكون صح\n\n'
        '📍 المواقع المثالية:\n'
        '• 1 حساس: منتصف العنبر (نص الطول)\n'
        '• 2 حساس: الثلث الأول + الثلثين\n'
        '• 3+ حساسات: توزيع متساوي على الطول\n\n'
        '⚠️ تجنب:\n'
        '• قريب من الشفاطات → قراءة منخفضة كاذبة\n'
        '• قريب من الهيترات → قراءة مرتفعة كاذبة\n'
        '• قريب من الجدران → قراءة غير تمثيلية\n\n'
        '💡 الارتفاع المثالي: 40–60 سم فوق مستوى الطيور',
    color: Color(0xFFE65100),
  );

  /// حساسات الرطوبة
  static const humiditySensor = UnitInfo(
    title: 'حساسات الرطوبة 💧',
    emoji: '💧',
    description: 'الرطوبة النسبية المثالية:\n\n'
        '📊 المعدلات الموصى بها:\n'
        '• يوم 1–7: 60–70%\n'
        '• يوم 7–21: 55–65%\n'
        '• يوم 21–35: 50–60%\n\n'
        '⚠️ رطوبة عالية (>70%):\n'
        '• فرشة رطبة → جراثيم وأمونيا\n'
        '• التهابات تنفسية وجلدية\n\n'
        '⚠️ رطوبة منخفضة (<40%):\n'
        '• غبار ومشاكل تنفسية\n'
        '• ضعف إنتاجية وإجهاد حراري\n\n'
        '💡 حساس واحد في المنتصف كافي للبداية',
    color: Color(0xFF0288D1),
  );
}

/// Widget لعرض أيقونة الشرح بجانب أي وحدة قياس
class UnitInfoButton extends StatelessWidget {
  final UnitInfo info;
  final double size;

  const UnitInfoButton({
    super.key,
    required this.info,
    this.size = 18,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => showUnitInfoDialog(context, info),
      child: Container(
        width: size + 6,
        height: size + 6,
        decoration: BoxDecoration(
          color: info.color.withOpacity(0.1),
          shape: BoxShape.circle,
        ),
        child: Icon(
          Icons.info_outline_rounded,
          size: size,
          color: info.color,
        ),
      ),
    );
  }
}

/// عرض Dialog شرح الوحدة
void showUnitInfoDialog(BuildContext context, UnitInfo info) {
  showDialog(
    context: context,
    builder: (ctx) => Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Container(
        constraints: const BoxConstraints(maxWidth: 400),
        padding: const EdgeInsets.all(20),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // العنوان
              Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: info.color.withOpacity(0.12),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Center(
                      child: Text(info.emoji, style: const TextStyle(fontSize: 24)),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      info.title,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: info.color,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              const Divider(),
              const SizedBox(height: 12),

              // الشرح
              Text(
                info.description,
                style: const TextStyle(
                  fontSize: 14,
                  height: 1.7,
                  color: Color(0xFF333333),
                ),
              ),

              // المثال العملي (إذا موجود)
              if (info.example != null) ...[
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: info.color.withOpacity(0.06),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: info.color.withOpacity(0.2)),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(Icons.lightbulb_outline_rounded,
                          color: info.color, size: 20),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          info.example!,
                          style: TextStyle(
                            fontSize: 13,
                            color: info.color,
                            height: 1.5,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],

              const SizedBox(height: 16),

              // زر إغلاق
              SizedBox(
                width: double.infinity,
                child: TextButton(
                  onPressed: () => Navigator.pop(ctx),
                  style: TextButton.styleFrom(
                    foregroundColor: info.color,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  child: const Text('فهمت ✅', style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}
