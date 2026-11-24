import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:provider/provider.dart';
import '../../logic/leave_provider.dart';
import '../../data/models/employee.dart';

class EmployeeCard extends StatelessWidget {
  final Employee employee;
  final VoidCallback onTap;

  const EmployeeCard({super.key, required this.employee, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<LeaveProvider>(context);
    final balance = provider.getBalance(employee.id!);
    final isWorking = employee.currentStatus == 'working';
    final isDeficit = balance < 0;

    // Calculate stats - Current period only
    final now = DateTime.now();

    double currentPeriodAttendance = 0;
    double currentPeriodLeave = 0;

    if (isWorking) {
      // If working: show days since last return (or start date)
      // Use helper from provider for consistency (+1 logic included there)
      currentPeriodAttendance = provider
          .getCurrentWorkingDays(employee)
          .toDouble();
      currentPeriodLeave = 0; // Reset leave days when working
    } else {
      // If on leave: show days since leave started
      if (employee.lastLeaveStartDate != null) {
        // Strip time to calculate calendar days difference
        final nowYMD = DateTime(now.year, now.month, now.day);
        final startYMD = DateTime(
          employee.lastLeaveStartDate!.year,
          employee.lastLeaveStartDate!.month,
          employee.lastLeaveStartDate!.day,
        );

        // Add 1 to include the start day itself
        currentPeriodLeave = nowYMD.difference(startYMD).inDays.toDouble() + 1;
        if (currentPeriodLeave < 0) currentPeriodLeave = 0;
      }
      currentPeriodAttendance = 0; // Reset attendance when on leave
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: isWorking
              ? [Colors.white, const Color(0xFFF1F8E9)]
              : [Colors.white, const Color(0xFFFFF3E0)],
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: (isWorking ? Colors.green : Colors.orange).withOpacity(0.15),
            blurRadius: 15,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(20),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                // Header Row
                Row(
                  children: [
                    // Avatar
                    Container(
                      width: 56,
                      height: 56,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: isWorking
                              ? [
                                  const Color(0xFF4CAF50),
                                  const Color(0xFF81C784),
                                ]
                              : [
                                  const Color(0xFFFF9800),
                                  const Color(0xFFFFB74D),
                                ],
                        ),
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: (isWorking ? Colors.green : Colors.orange)
                                .withOpacity(0.3),
                            blurRadius: 8,
                            offset: const Offset(0, 3),
                          ),
                        ],
                      ),
                      child: Icon(
                        isWorking
                            ? LucideIcons.briefcase
                            : LucideIcons.palmtree,
                        color: Colors.white,
                        size: 26,
                      ),
                    ),
                    const SizedBox(width: 14),

                    // Name and Job
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            employee.name,
                            style: GoogleFonts.ibmPlexSansArabic(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: const Color(0xFF2C3E50),
                            ),
                          ),
                          const SizedBox(height: 2),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.grey.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Text(
                              employee.jobTitle,
                              style: GoogleFonts.ibmPlexSansArabic(
                                fontSize: 12,
                                color: Colors.grey[600],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                    // Toggle Switch
                    _buildStatusToggle(context, provider, isWorking),
                  ],
                ),

                const SizedBox(height: 16),

                // Stats Row
                Row(
                  children: [
                    // Attendance Days
                    Expanded(
                      child: _buildStatCard(
                        icon: LucideIcons.calendarCheck,
                        label: 'أيام الحضور',
                        value: currentPeriodAttendance.toStringAsFixed(0),
                        color: const Color(0xFF4CAF50),
                        bgColor: const Color(0xFFE8F5E9),
                      ),
                    ),
                    const SizedBox(width: 12),

                    // Leave Days
                    Expanded(
                      child: _buildStatCard(
                        icon: LucideIcons.calendarX,
                        label: 'أيام الإجازة',
                        value: currentPeriodLeave.toStringAsFixed(0),
                        color: const Color(0xFFF44336),
                        bgColor: const Color(0xFFFFEBEE),
                      ),
                    ),
                    const SizedBox(width: 12),

                    // Balance
                    Expanded(
                      child: _buildStatCard(
                        icon: LucideIcons.wallet,
                        label: 'الرصيد',
                        value: balance.toStringAsFixed(1),
                        color: isDeficit
                            ? const Color(0xFFF44336)
                            : const Color(0xFF2196F3),
                        bgColor: isDeficit
                            ? const Color(0xFFFFEBEE)
                            : const Color(0xFFE3F2FD),
                      ),
                    ),
                  ],
                ),

                // Deficit Warning
                if (isDeficit) ...[
                  const SizedBox(height: 12),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          Colors.orange.withOpacity(0.1),
                          Colors.red.withOpacity(0.1),
                        ],
                      ),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.orange.withOpacity(0.3)),
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          LucideIcons.alertTriangle,
                          color: Colors.deepOrange,
                          size: 20,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            provider.getDeficitMessage(employee.id!),
                            style: GoogleFonts.ibmPlexSansArabic(
                              fontSize: 12,
                              color: Colors.deepOrange,
                              fontWeight: FontWeight.w500,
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
      ),
    );
  }

  Widget _buildStatCard({
    required IconData icon,
    required String label,
    required String value,
    required Color color,
    required Color bgColor,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(height: 4),
          Text(
            value,
            style: GoogleFonts.ibmPlexSansArabic(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          Text(
            label,
            style: GoogleFonts.ibmPlexSansArabic(fontSize: 10, color: Colors.grey[600]),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildStatusToggle(
    BuildContext context,
    LeaveProvider provider,
    bool isWorking,
  ) {
    return GestureDetector(
      onTap: () => _showStatusChangeDialog(context, provider, isWorking),
      child: Container(
        width: 70,
        height: 36,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(18),
          gradient: LinearGradient(
            colors: isWorking
                ? [const Color(0xFF4CAF50), const Color(0xFF81C784)]
                : [const Color(0xFFFF9800), const Color(0xFFFFB74D)],
          ),
          boxShadow: [
            BoxShadow(
              color: (isWorking ? Colors.green : Colors.orange).withOpacity(
                0.3,
              ),
              blurRadius: 6,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Stack(
          children: [
            AnimatedPositioned(
              duration: const Duration(milliseconds: 200),
              left: isWorking ? 36 : 4,
              top: 4,
              child: Container(
                width: 28,
                height: 28,
                decoration: const BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  isWorking ? LucideIcons.check : LucideIcons.palmtree,
                  size: 16,
                  color: isWorking ? Colors.green : Colors.orange,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showStatusChangeDialog(
    BuildContext context,
    LeaveProvider provider,
    bool isWorking,
  ) {
    // 1. حساب القيم والرسائل قبل عرض الـ Dialog
    String title = '';
    String message = '';
    bool countTodayAsWork = false;

    if (isWorking) {
      // التحويل من عمل -> إجازة
      final currentWorkDays = provider.getCurrentWorkingDays(employee);
      countTodayAsWork = currentWorkDays >= 11;

      title = 'بدء إجازة';
      message = countTodayAsWork
          ? '✅ أيام العمل: $currentWorkDays يوم\n\n اليوم سيُحسب كيوم عمل.\nالإجازة تبدأ من الغد.'
          : '⚠️ أيام العمل: $currentWorkDays يوم فقط\n(أقل من 11 يوم)\n\n اليوم سيُحسب كيوم إجازة.';
    } else {
      // التحويل من إجازة -> عمل
      title = 'تسجيل عودة للعمل';
      message =
          'أنت تقوم بتسجيل عودة الموظف من الإجازة.\n✅ سيتم احتساب هذا اليوم كيوم عمل.\n(زيادة في أيام الحضور)';
    }

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Row(
          children: [
            Icon(
              isWorking ? LucideIcons.palmtree : LucideIcons.briefcase,
              color: isWorking ? Colors.orange : Colors.green,
            ),
            const SizedBox(width: 8),
            Text(title, style: GoogleFonts.ibmPlexSansArabic(fontWeight: FontWeight.bold)),
          ],
        ),
        content: Text(message, style: GoogleFonts.ibmPlexSansArabic()),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text('إلغاء', style: GoogleFonts.ibmPlexSansArabic(color: Colors.grey)),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(ctx);
              if (isWorking) {
                // تمرير countTodayAsWork
                await provider.startLeave(
                  employee,
                  DateTime.now(),
                  countTodayAsWork: countTodayAsWork,
                );
              } else {
                await provider.endLeave(employee, DateTime.now());
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: isWorking ? Colors.orange : Colors.green,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: Text(
              'تأكيد',
              style: GoogleFonts.ibmPlexSansArabic(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
