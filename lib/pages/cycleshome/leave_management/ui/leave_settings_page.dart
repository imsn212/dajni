import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../logic/leave_provider.dart';

class LeaveSettingsPage extends StatefulWidget {
  const LeaveSettingsPage({super.key});

  @override
  State<LeaveSettingsPage> createState() => _LeaveSettingsPageState();
}

class _LeaveSettingsPageState extends State<LeaveSettingsPage> {
  final _attendanceController = TextEditingController();
  final _rewardController = TextEditingController(); // New

  bool _isInit = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_isInit) {
      _isInit = true;
      final settings = Provider.of<LeaveProvider>(
        context,
        listen: false,
      ).settings;
      _attendanceController.text = settings.attendanceDaysPerLeave.toString();
      _rewardController.text = settings.leaveRewardDays.toString();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('إعدادات الإجازات', style: GoogleFonts.cairo()),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 0,
        centerTitle: true,
      ),
      backgroundColor: Colors.white,
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'سياسة الإجازات',
              style: GoogleFonts.cairo(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'حدد معادلة استحقاق الإجازة. مثلاً: كل 3.5 أيام عمل تمنح يوم إجازة واحد.',
              style: GoogleFonts.cairo(color: Colors.grey[600]),
            ),
            const SizedBox(height: 30),

            // Attendance Days Input
            Text(
              'عدد أيام الحضور المطلوبة:',
              style: GoogleFonts.cairo(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _attendanceController,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              decoration: InputDecoration(
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                suffixText: 'أيام',
                hintText: 'مثلاً 3.5',
              ),
            ),

            const SizedBox(height: 20),

            // Reward Days Input
            Text(
              'مقابل عدد أيام إجازة:',
              style: GoogleFonts.cairo(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _rewardController,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              decoration: InputDecoration(
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                suffixText: 'أيام',
                hintText: 'مثلاً 1.0',
              ),
            ),

            const Spacer(),

            SizedBox(
              width: double.infinity,
              height: 55,
              child: ElevatedButton(
                onPressed: () {
                  final attendance = double.tryParse(
                    _attendanceController.text,
                  );
                  final reward = double.tryParse(_rewardController.text);

                  if (attendance != null && reward != null && attendance > 0) {
                    Provider.of<LeaveProvider>(
                      context,
                      listen: false,
                    ).updateSettings(attendance, reward);
                    Navigator.pop(context);
                  } else {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          'الرجاء إدخال أرقام صحيحة',
                          style: GoogleFonts.cairo(),
                        ),
                      ),
                    );
                  }
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF2C3E50),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: Text(
                  'حفظ التغييرات',
                  style: GoogleFonts.cairo(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
