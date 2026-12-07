import 'package:flutter/material.dart';

/// صندوق تنبيه وإخلاء مسؤولية بيطري مختصر يُعرض في نتائج التشخيص وتفاصيل المرض.
class VeterinaryDisclaimerBox extends StatelessWidget {
  /// حاشية خارجية اختيارية للصندوق.
  final EdgeInsetsGeometry margin;

  /// ينشئ صندوق التنبيه البيطري الاسترشادي.
  const VeterinaryDisclaimerBox({
    super.key,
    this.margin = EdgeInsets.zero,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: margin,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.amber.shade50,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.amber.shade300),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            Icons.info_outline_rounded,
            size: 20,
            color: Colors.amber.shade900,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'تنبيه بيطري استرشادي',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                    color: Colors.amber.shade900,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'التشخيص والعلاج المعروضان استرشاديان فقط ولا يغنيان عن استشارة الطبيب البيطري المختص وإجراء الفحص المعملي (PCR / اختبار الحساسية) والالتزام التام بفترة السحب الدوائي.',
                  style: TextStyle(
                    fontSize: 12,
                    height: 1.5,
                    color: Colors.brown.shade900,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
