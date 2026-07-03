import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../logic/leave_provider.dart';

class AddEmployeePage extends StatefulWidget {
  const AddEmployeePage({super.key});

  @override
  State<AddEmployeePage> createState() => _AddEmployeePageState();
}

class _AddEmployeePageState extends State<AddEmployeePage> {
  final _nameController = TextEditingController();
  final _initialBalanceController = TextEditingController(text: '0');

  String _selectedJob = 'عامل'; // Default
  final List<String> _jobOptions = ['عامل', 'مهندس'];

  DateTime _startDate = DateTime.now();
  final _formKey = GlobalKey<FormState>();

  // Egyptian Arabic month names
  static const _arabicMonths = [
    'يناير',
    'فبراير',
    'مارس',
    'أبريل',
    'مايو',
    'يونيو',
    'يوليو',
    'أغسطس',
    'سبتمبر',
    'أكتوبر',
    'نوفمبر',
    'ديسمبر',
  ];

  String _formatDateArabic(DateTime date) {
    return '${date.day} ${_arabicMonths[date.month - 1]} ${date.year}';
  }

  Future<DateTime?> _showEgyptianDatePicker() async {
    DateTime tempDate = _startDate;

    return showModalBottomSheet<DateTime>(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Container(
              height: 350,
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  // Header
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      TextButton(
                        onPressed: () => Navigator.pop(ctx),
                        child: Text(
                          'إلغاء',
                          style: GoogleFonts.ibmPlexSansArabic(color: Colors.red),
                        ),
                      ),
                      Text(
                        'اختر تاريخ بداية العمل',
                        style: GoogleFonts.ibmPlexSansArabic(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                      TextButton(
                        onPressed: () => Navigator.pop(ctx, tempDate),
                        child: Text(
                          'تأكيد',
                          style: GoogleFonts.ibmPlexSansArabic(color: Colors.green),
                        ),
                      ),
                    ],
                  ),
                  const Divider(),
                  // Pickers
                  Expanded(
                    child: Row(
                      children: [
                        // Day Picker
                        Expanded(
                          child: CupertinoPicker(
                            scrollController: FixedExtentScrollController(
                              initialItem: tempDate.day - 1,
                            ),
                            itemExtent: 40,
                            onSelectedItemChanged: (index) {
                              setModalState(() {
                                final maxDay = DateTime(
                                  tempDate.year,
                                  tempDate.month + 1,
                                  0,
                                ).day;
                                final newDay = (index + 1).clamp(1, maxDay);
                                tempDate = DateTime(
                                  tempDate.year,
                                  tempDate.month,
                                  newDay,
                                );
                              });
                            },
                            children: List.generate(
                              31,
                              (i) => Center(
                                child: Text(
                                  '${i + 1}',
                                  style: GoogleFonts.ibmPlexSansArabic(fontSize: 18),
                                ),
                              ),
                            ),
                          ),
                        ),
                        // Month Picker
                        Expanded(
                          flex: 2,
                          child: CupertinoPicker(
                            scrollController: FixedExtentScrollController(
                              initialItem: tempDate.month - 1,
                            ),
                            itemExtent: 40,
                            onSelectedItemChanged: (index) {
                              setModalState(() {
                                final maxDay = DateTime(
                                  tempDate.year,
                                  index + 2,
                                  0,
                                ).day;
                                final newDay = tempDate.day.clamp(1, maxDay);
                                tempDate = DateTime(
                                  tempDate.year,
                                  index + 1,
                                  newDay,
                                );
                              });
                            },
                            children: _arabicMonths
                                .map(
                                  (m) => Center(
                                    child: Text(
                                      m,
                                      style: GoogleFonts.ibmPlexSansArabic(fontSize: 18),
                                    ),
                                  ),
                                )
                                .toList(),
                          ),
                        ),
                        // Year Picker
                        Expanded(
                          child: CupertinoPicker(
                            scrollController: FixedExtentScrollController(
                              initialItem: tempDate.year - 2000,
                            ),
                            itemExtent: 40,
                            onSelectedItemChanged: (index) {
                              setModalState(() {
                                final newYear = 2000 + index;
                                final maxDay = DateTime(
                                  newYear,
                                  tempDate.month + 1,
                                  0,
                                ).day;
                                final newDay = tempDate.day.clamp(1, maxDay);
                                tempDate = DateTime(
                                  newYear,
                                  tempDate.month,
                                  newDay,
                                );
                              });
                            },
                            children: List.generate(
                              100,
                              (i) => Center(
                                child: Text(
                                  '${2000 + i}',
                                  style: GoogleFonts.ibmPlexSansArabic(fontSize: 18),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('إضافة موظف جديد', style: GoogleFonts.ibmPlexSansArabic()),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 0,
        centerTitle: true,
      ),
      backgroundColor: Colors.white,
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            // Name Field
            TextFormField(
              controller: _nameController,
              decoration: InputDecoration(
                labelText: 'الاسم الكامل',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              validator: (v) => v!.isEmpty ? 'مطلوب' : null,
            ),
            const SizedBox(height: 16),

            // Job Dropdown
            DropdownButtonFormField<String>(
              value: _selectedJob,
              decoration: InputDecoration(
                labelText: 'المسمى الوظيفي',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              items: _jobOptions
                  .map(
                    (job) => DropdownMenuItem(
                      value: job,
                      child: Text(job, style: GoogleFonts.ibmPlexSansArabic()),
                    ),
                  )
                  .toList(),
              onChanged: (val) {
                if (val != null) setState(() => _selectedJob = val);
              },
            ),
            const SizedBox(height: 16),

            // Start Date
            ListTile(
              title: Text('تاريخ بداية العمل', style: GoogleFonts.ibmPlexSansArabic()),
              subtitle: Text(_formatDateArabic(_startDate)),
              trailing: const Icon(Icons.calendar_today),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
                side: BorderSide(color: Colors.grey[400]!),
              ),
              onTap: () async {
                var date = await _showEgyptianDatePicker();
                if (date != null) setState(() => _startDate = date);
              },
            ),
            const SizedBox(height: 24),

            // Divider
            const Divider(),
            Text(
              'بيانات ابتدائية (اختياري)',
              style: GoogleFonts.ibmPlexSansArabic(
                fontWeight: FontWeight.bold,
                color: Colors.grey[700],
              ),
            ),
            const SizedBox(height: 16),

            // Initial Leave Balance
            TextFormField(
              controller: _initialBalanceController,
              keyboardType: const TextInputType.numberWithOptions(
                signed: true,
                decimal: true,
              ),
              decoration: InputDecoration(
                labelText: 'رصيد الإجازات الابتدائي',
                hintText: 'مثلاً: 5 أو -3',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                helperText: 'يمكن أن يكون بالسالب إذا كان عليه عجز سابق',
              ),
            ),

            const SizedBox(height: 32),

            // Save Button
            ElevatedButton(
              onPressed: () {
                if (_formKey.currentState!.validate()) {
                  final initialBalance =
                      double.tryParse(_initialBalanceController.text) ?? 0;

                  Provider.of<LeaveProvider>(
                    context,
                    listen: false,
                  ).addEmployee(
                    _nameController.text,
                    _selectedJob,
                    _startDate,
                    initialBalance: initialBalance,
                  );
                  Navigator.pop(context);
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF2C3E50),
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: Text(
                'حفظ',
                style: GoogleFonts.ibmPlexSansArabic(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
