import 'package:flutter/material.dart';
import '../models/pharmaceutical_model.dart';

class PharmaceuticalCardWidget extends StatelessWidget {
  final PharmaceuticalModel pharmaceutical;

  const PharmaceuticalCardWidget({
    super.key,
    required this.pharmaceutical,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: InkWell(
        onTap: () => _showPharmaceuticalDetails(context),
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // أيقونة الدواء
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: _getCategoryColor(pharmaceutical.categoryAr).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  _getCategoryIcon(pharmaceutical.categoryAr),
                  color: _getCategoryColor(pharmaceutical.categoryAr),
                  size: 28,
                ),
              ),
              const SizedBox(width: 16),
              // معلومات الدواء
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      pharmaceutical.nameAr,
                      style: const TextStyle(
                        fontFamily: 'Cairo',
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: _getCategoryColor(pharmaceutical.categoryAr).withOpacity(0.1),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        pharmaceutical.categoryAr,
                        style: TextStyle(
                          fontFamily: 'Cairo',
                          fontSize: 12,
                          color: _getCategoryColor(pharmaceutical.categoryAr),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    if (pharmaceutical.usedFor.isNotEmpty) ...[
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(
                            Icons.healing,
                            size: 16,
                            color: Colors.grey.shade600,
                          ),
                          const SizedBox(width: 4),
                          Expanded(
                            child: Text(
                              pharmaceutical.usedFor.first,
                              style: TextStyle(
                                fontFamily: 'Cairo',
                                fontSize: 13,
                                color: Colors.grey.shade700,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ],
                    if (pharmaceutical.form.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          Icon(
                            Icons.medical_services_outlined,
                            size: 16,
                            color: Colors.grey.shade600,
                          ),
                          const SizedBox(width: 4),
                          Expanded(
                            child: Text(
                              pharmaceutical.form,
                              style: TextStyle(
                                fontFamily: 'Cairo',
                                fontSize: 13,
                                color: Colors.grey.shade700,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ],
                    if (pharmaceutical.withdrawalPeriod.isNotEmpty) ...[
                      const SizedBox(height: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: pharmaceutical.isProhibited
                              ? Colors.red.shade50
                              : Colors.amber.shade50,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: pharmaceutical.isProhibited
                                ? Colors.red.shade200
                                : Colors.amber.shade300,
                          ),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              pharmaceutical.isProhibited
                                  ? Icons.block
                                  : Icons.schedule,
                              size: 15,
                              color: pharmaceutical.isProhibited
                                  ? Colors.red.shade700
                                  : Colors.amber.shade900,
                            ),
                            const SizedBox(width: 6),
                            Expanded(
                              child: Text(
                                pharmaceutical.isProhibited
                                    ? pharmaceutical.withdrawalPeriod
                                    : 'فترة السحب: ${pharmaceutical.withdrawalPeriod}',
                                style: TextStyle(
                                  fontFamily: 'Cairo',
                                  fontSize: 12,
                                  fontWeight: pharmaceutical.isProhibited
                                      ? FontWeight.bold
                                      : FontWeight.w600,
                                  color: pharmaceutical.isProhibited
                                      ? Colors.red.shade800
                                      : Colors.amber.shade900,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              // سهم للمزيد
              Icon(
                Icons.arrow_forward_ios,
                color: Colors.grey.shade400,
                size: 16,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Color _getCategoryColor(String category) {
    switch (category) {
      case 'مضادات حيوية':
        return Colors.teal.shade600;
      case 'مضادات الطفيليات':
        return Colors.orange.shade700;
      case 'مضادات الفطريات':
        return Colors.pink.shade600;
      case 'فيتامينات ومعادن':
        return Colors.green.shade700;
      case 'مطهرات':
        return Colors.deepPurple.shade600;
      case 'أحماض أمينية ومكملات':
        return Colors.indigo.shade600;
      case 'معادن':
        return Colors.amber.shade800;
      default:
        return Colors.blueGrey.shade600;
    }
  }

  IconData _getCategoryIcon(String category) {
    switch (category) {
      case 'مضادات حيوية':
        return Icons.shield;
      case 'مضادات الطفيليات':
        return Icons.bug_report;
      case 'مضادات الفطريات':
        return Icons.spa;
      case 'فيتامينات ومعادن':
        return Icons.energy_savings_leaf;
      case 'مطهرات':
        return Icons.cleaning_services;
      case 'أحماض أمينية ومكملات':
        return Icons.science;
      case 'معادن':
        return Icons.diamond;
      default:
        return Icons.medication;
    }
  }

  void _showPharmaceuticalDetails(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        height: MediaQuery.of(context).size.height * 0.75,
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(25),
            topRight: Radius.circular(25),
          ),
        ),
        child: Column(
          children: [
            // مقبض الشيت
            Container(
              margin: const EdgeInsets.only(top: 12),
              width: 50,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey.shade300,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            // رأس الشيت
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: _getCategoryColor(pharmaceutical.category).withOpacity(0.05),
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(25),
                  topRight: Radius.circular(25),
                ),
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: _getCategoryColor(pharmaceutical.category).withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      _getCategoryIcon(pharmaceutical.category),
                      color: _getCategoryColor(pharmaceutical.category),
                      size: 32,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          pharmaceutical.name,
                          style: const TextStyle(
                            fontFamily: 'Cairo',
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: _getCategoryColor(pharmaceutical.categoryAr),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            pharmaceutical.categoryAr,
                            style: const TextStyle(
                              fontFamily: 'Cairo',
                              fontSize: 12,
                              color: Colors.white,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            // محتوى الشيت
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // الوصف
                    if (pharmaceutical.description.isNotEmpty) ...[
                      _buildSectionTitle('الوصف', Icons.description),
                      const SizedBox(height: 8),
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.blue.shade50,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: Colors.blue.shade200),
                        ),
                        child: Text(
                          pharmaceutical.description,
                          style: TextStyle(
                            fontFamily: 'Cairo',
                            fontSize: 14,
                            color: Colors.blue.shade900,
                          ),
                        ),
                      ),
                      const SizedBox(height: 20),
                    ],

                    // الاستخدامات
                    if (pharmaceutical.usedFor.isNotEmpty) ...[
                      _buildSectionTitle('الاستخدامات', Icons.medical_services),
                      const SizedBox(height: 8),
                      ...pharmaceutical.usedFor.map((use) => Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              margin: const EdgeInsets.only(top: 6),
                              width: 6,
                              height: 6,
                              decoration: BoxDecoration(
                                color: Colors.grey.shade600,
                                shape: BoxShape.circle,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                use,
                                style: const TextStyle(
                                  fontFamily: 'Cairo',
                                  fontSize: 14,
                                ),
                              ),
                            ),
                          ],
                        ),
                      )),
                      const SizedBox(height: 20),
                    ],

                    // شكل الدواء
                    if (pharmaceutical.form.isNotEmpty) ...[
                      _buildSectionTitle('شكل الدواء', Icons.medication),
                      const SizedBox(height: 8),
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.green.shade50,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: Colors.green.shade200),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              Icons.medical_services_outlined,
                              color: Colors.green.shade700,
                              size: 20,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                pharmaceutical.form,
                                style: TextStyle(
                                  fontFamily: 'Cairo',
                                  fontSize: 14,
                                  color: Colors.green.shade800,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 20),
                    ],

                    // الجرعة
                    if (pharmaceutical.dosage.isNotEmpty) ...[
                      _buildSectionTitle('الجرعة', Icons.medication_liquid),
                      const SizedBox(height: 8),
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.orange.shade50,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: Colors.orange.shade200),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              Icons.medication,
                              color: Colors.orange.shade700,
                              size: 20,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                pharmaceutical.dosage,
                                style: TextStyle(
                                  fontFamily: 'Cairo',
                                  fontSize: 14,
                                  color: Colors.orange.shade800,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 20),
                    ],

                    // فترة السحب / المنع التام
                    if (pharmaceutical.withdrawalPeriod.isNotEmpty) ...[
                      _buildSectionTitle(
                        pharmaceutical.isProhibited ? 'تنبيه المنع التام' : 'فترة السحب',
                        pharmaceutical.isProhibited ? Icons.block : Icons.schedule,
                      ),
                      const SizedBox(height: 8),
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: pharmaceutical.isProhibited
                              ? Colors.red.shade50
                              : Colors.amber.shade50,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: pharmaceutical.isProhibited
                                ? Colors.red.shade300
                                : Colors.amber.shade300,
                            width: pharmaceutical.isProhibited ? 1.5 : 1,
                          ),
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Icon(
                              pharmaceutical.isProhibited
                                  ? Icons.block
                                  : Icons.hourglass_bottom,
                              color: pharmaceutical.isProhibited
                                  ? Colors.red.shade700
                                  : Colors.amber.shade900,
                              size: 20,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                pharmaceutical.withdrawalPeriod,
                                style: TextStyle(
                                  fontFamily: 'Cairo',
                                  fontSize: 14,
                                  fontWeight: pharmaceutical.isProhibited
                                      ? FontWeight.bold
                                      : FontWeight.w600,
                                  color: pharmaceutical.isProhibited
                                      ? Colors.red.shade900
                                      : Colors.amber.shade900,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 20),
                    ],

                    // الأسماء التجارية
                    if (pharmaceutical.commercialNames.isNotEmpty) ...[
                      _buildSectionTitle('الأسماء التجارية', Icons.store),
                      const SizedBox(height: 8),
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.purple.shade50,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: Colors.purple.shade200),
                        ),
                        child: Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: pharmaceutical.commercialNames.map((product) {
                            return Chip(
                              label: Text(
                                product,
                                style: TextStyle(
                                  fontFamily: 'Cairo',
                                  fontSize: 13,
                                  color: Colors.purple.shade800,
                                ),
                              ),
                              backgroundColor: Colors.purple.shade50,
                              side: BorderSide(color: Colors.purple.shade300),
                            );
                          }).toList(),
                        ),
                      ),
                      const SizedBox(height: 20),
                    ],

                    // ملاحظات وتحذيرات
                    if (pharmaceutical.notes.isNotEmpty) ...[
                      _buildSectionTitle('ملاحظات وتحذيرات', Icons.warning),
                      const SizedBox(height: 8),
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.red.shade50,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: Colors.red.shade200),
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Icon(
                              Icons.warning_amber,
                              color: Colors.red.shade700,
                              size: 20,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                pharmaceutical.notes,
                                style: TextStyle(
                                  fontFamily: 'Cairo',
                                  fontSize: 14,
                                  color: Colors.red.shade800,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title, IconData icon) {
    return Row(
      children: [
        Icon(
          icon,
          size: 20,
          color: Colors.grey.shade700,
        ),
        const SizedBox(width: 8),
        Text(
          title,
          style: const TextStyle(
            fontFamily: 'Cairo',
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }
}
