import 'package:flutter/material.dart';

/// حالة انتشار الكتاكيت
enum ChickStatus {
  ideal,
  lowTemp,
  heatStress,
  drafts
}

/// هيكل بيانات يعبر عن مشكلة وحالة انتشار الكتاكيت والحلول المقترحة لها
class ChickDistributionProblem {
  final ChickStatus status;
  final String title;
  final String image;
  final IconData icon;
  final Color color;
  final String cause;
  final String desc;
  final String recommendation;
  final List<String> solutions; // الإجراءات التفصيلية التي تظهر في الـ Dialog

  const ChickDistributionProblem({
    required this.status,
    required this.title,
    required this.image,
    required this.icon,
    required this.color,
    required this.cause,
    required this.desc,
    required this.recommendation,
    required this.solutions,
  });
}

/// قائمة المشاكل والحلول الخاصة بانتشار وتوزيع الكتاكيت داخل العنبر
const List<ChickDistributionProblem> chickDistributionProblems = [
  ChickDistributionProblem(
    status: ChickStatus.ideal,
    title: 'التوزيع المثالي (راحة الكتاكيت)',
    image: 'assets/poultry_management/images/optimal_temperature_chicks.jpg',
    icon: Icons.check_circle_rounded,
    color: Colors.greenAccent,
    cause: 'درجة الحرارة والتهوية موزعة بشكل متساوي ومثالي داخل العنبر.',
    desc: 'الكتاكيت منتشرة بالتساوي في جميع أنحاء العنبر، وتأكل وتشرب بنشاط دون أي تكتل.',
    recommendation: 'استمر على هذا البرنامج، التهوية والحرارة مثالية.',
    solutions: [
      'المحافظة على ثبات واستقرار درجات الحرارة الحالية بين الليل والنهار.',
      'الاستمرار في مراقبة توزع الطيور وسلوكها دورياً كل 4 ساعات.',
      'التأكد من نظافة وجودة مياه الشرب وتوافر العلف بانتظام.',
      'تجنب أي تغييرات مفاجئة وكبيرة في معدلات التهوية أو التدفئة لعدم إرباك الطيور.',
    ],
  ),
  ChickDistributionProblem(
    status: ChickStatus.lowTemp,
    title: 'الإجهاد البارد (برودة العنبر)',
    image: 'assets/poultry_management/images/cold_stress_chicks.jpg',
    icon: Icons.ac_unit_rounded,
    color: Colors.blueAccent,
    cause: 'انخفاض درجة الحرارة عن الحد المطلوب، أو تسريب هواء بارد غير متحكم فيه.',
    desc: 'الكتاكيت متكتلة تحت الدفايات ومصادر التدفئة للبحث عن الدفء، مع إصدار أصوات عالية (صوصوة).',
    recommendation: 'راجع كفاءة الدفايات، وتأكد من إغلاق الشقوق، قد تحتاج لتقليل التهوية قليلاً.',
    solutions: [
      'رفع درجات حرارة التدفئة تدريجياً (بمعدل نصف درجة كل ساعة) حتى نصل للمعدل المطلوب لعمر الطيور.',
      'التحقق من سلامة وعمل جميع الدفايات وتوزيعها بشكل متكافئ يغطي كامل مساحة العنبر.',
      'البحث الفوري عن أي شقوق غير مقصودة في الجدران أو الأبواب وسدها لمنع تسرب الهواء البارد.',
      'رفع مستوى فتحات دخول الهواء (Inlets) لتوجيه الهواء البارد للأعلى نحو السقف لخلطه بالهواء الساخن قبل وصوله للطيور.',
      'تقليل سرعة وحجم التهوية الدنيا (Minimum Ventilation) قليلاً إن لزم الأمر مع الحفاظ على تجديد الأكسجين.',
    ],
  ),
  ChickDistributionProblem(
    status: ChickStatus.heatStress,
    title: 'الإجهاد الحراري (احتباس حراري)',
    image: 'assets/poultry_management/images/heat_stress_chicks.jpg',
    icon: Icons.wb_sunny_rounded,
    color: Colors.redAccent,
    cause: 'ارتفاع درجة الحرارة عن الحد المطلوب، أو ضعف التهوية وعدم القدرة على طرد الحرارة.',
    desc: 'الكتاكيت تبتعد عن مصادر الحرارة وتنتشر قرب الجدران، مع ظهور اللهاث.',
    recommendation: 'زيادة معدل التهوية فوراً، والتأكد من توفر مياه باردة للشرب.',
    solutions: [
      'زيادة معدل التهوية فوراً عبر تشغيل شفاط إضافي لرفع سرعة تدفق الهواء وتجديده.',
      'تشغيل خلايا التبريد (Cooling Pads) بحذر وبتوقيتات متقطعة لتجنب صدمات الرطوبة والبرد للكتاكيت الصغيرة.',
      'توفير مياه شرب باردة (بدرجة حرارة 18-20 مئوية) لخفض حرارة جسم الطائر الداخلية، ويمكن إضافة فيتامين C لتقليل الإجهاد.',
      'إيقاف أو خفض درجات التدفئة فوراً والتحقق من عدم وجود مصادر حرارية مستمرة بالخطأ.',
      'التأكد من عدم تكدس العلف ورفع خطوط المياه قليلاً لتسهيل حركة وتشتت الطيور.',
    ],
  ),
  ChickDistributionProblem(
    status: ChickStatus.drafts,
    title: 'تيارات هواء مباشرة (Drafts)',
    image: 'assets/poultry_management/images/air_draft_chicks.jpg',
    icon: Icons.storm_rounded,
    color: Colors.purpleAccent,
    cause: 'فتح الشبابيك بزاوية خاطئة أو ضغط سلبي ضعيف يؤدي لسقوط هواء بارد.',
    desc: 'الكتاكيت تتجنب مناطق معينة وتتجمع بعيداً عن مسار تيار الهواء البارد.',
    recommendation: 'اضبط فتحة الشبابيك والضغط السلبي لضمان توجيه الهواء نحو السقف.',
    solutions: [
      'ضبط وتعديل فتحات الهواء الجانبية (Inlets) لتوجيه الهواء بزاوية 45 درجة للأعلى نحو سقف العنبر.',
      'زيادة الضغط السالب (Static Pressure) عن طريق إغلاق بعض الفتحات جزئياً لزيادة سرعة اندفاع الهواء الخارجي ومنع سقوطه المباشر.',
      'التأكد من أن جميع النوافذ تفتح بشكل متماثل ومتزامن لتجنب تفاوت مسارات الهواء.',
      'تثبيت مصدات هواء (Baffles) أمام الفتحات إذا كانت غير قابلة للتعديل لتوجيه مسار التدفق لأعلى.',
    ],
  ),
];
