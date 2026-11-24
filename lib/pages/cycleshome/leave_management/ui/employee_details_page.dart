import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../logic/leave_provider.dart';
import '../data/models/employee.dart';
import '../data/models/leave_record.dart'; // Ensure this model is exported or available
import '../data/models/work_record.dart';
import '../data/leave_database_helper.dart'; // For fetching records

import '../pdf/leave_pdf_service.dart';

class EmployeeDetailsPage extends StatefulWidget {
  final int employeeId;

  const EmployeeDetailsPage({super.key, required this.employeeId});

  @override
  State<EmployeeDetailsPage> createState() => _EmployeeDetailsPageState();
}

class _EmployeeDetailsPageState extends State<EmployeeDetailsPage> {
  List<LeaveRecord> _leaveHistory = [];
  List<WorkRecord> _workHistory = [];

  @override
  void initState() {
    super.initState();
    _loadHistory();
  }

  Future<void> _loadHistory() async {
    final leaveRecords = await LeaveDatabaseHelper.instance
        .getRecordsForEmployee(widget.employeeId);
    final workRecords = await LeaveDatabaseHelper.instance
        .getWorkRecordsForEmployee(widget.employeeId);
    if (mounted) {
      setState(() {
        _leaveHistory = leaveRecords;
        _workHistory = workRecords;
      });
    }
  }

  Future<void> _exportPdf() async {
    try {
      final provider = Provider.of<LeaveProvider>(context, listen: false);
      final employee = provider.employees.firstWhere(
        (e) => e.id == widget.employeeId,
        orElse: () => throw Exception('Employee not found'),
      );

      final records = await provider.getEmployeeRecords(widget.employeeId);
      final workRecords = await provider.getEmployeeWorkRecords(
        widget.employeeId,
      );
      final balance = provider.getBalance(widget.employeeId);

      final path = await LeavePdfService.generateAndPrintLeaveReport(
        employee: employee,
        records: records,
        workRecords: workRecords,
        balance: balance,
      );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'تم حفظ التقرير بنجاح في:\n$path',
              style: GoogleFonts.cairo(),
            ),
            backgroundColor: Colors.green,
            duration: const Duration(seconds: 5),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('خطأ في تصدير الملف: $e', style: GoogleFonts.cairo()),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<LeaveProvider>(
      builder: (context, provider, child) {
        // Find employee object
        final employee = provider.employees.firstWhere(
          (e) => e.id == widget.employeeId,
          orElse: () => Employee(
            id: -1,
            name: 'Error',
            jobTitle: '',
            startDate: DateTime.now(),
          ),
        );

        if (employee.id == -1) {
          return const Scaffold(
            body: Center(child: Text('Employee not found')),
          );
        }

        final balance = provider.getBalance(employee.id!);
        final isWorking = employee.currentStatus == 'working';

        return DefaultTabController(
          length: 2,
          child: Scaffold(
            appBar: AppBar(
              title: Text(employee.name, style: GoogleFonts.cairo()),
              actions: [
                IconButton(
                  icon: const Icon(Icons.edit),
                  onPressed: () {
                    _showAdjustmentDialog(context, provider, employee);
                  },
                  tooltip: 'تعديل الرصيد يدويًا',
                ),
                IconButton(
                  icon: const Icon(LucideIcons.printer),
                  onPressed: _exportPdf,
                  tooltip: 'تصدير تقرير',
                ),
                IconButton(
                  icon: const Icon(Icons.delete, color: Colors.red),
                  onPressed: () =>
                      _confirmDeleteEmployee(context, provider, employee),
                  tooltip: 'حذف الموظف',
                ),
              ],
              backgroundColor: Colors.white,
              foregroundColor: Colors.black,
              elevation: 0,
            ),
            backgroundColor: Colors.white,
            body: Padding(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Header Card
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Colors.grey[50],
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: Colors.grey[200]!),
                    ),
                    child: Row(
                      children: [
                        CircleAvatar(
                          radius: 30,
                          backgroundColor: isWorking
                              ? Colors.green[100]
                              : Colors.red[100],
                          child: Icon(
                            isWorking
                                ? LucideIcons.briefcase
                                : LucideIcons.palmtree,
                            color: isWorking ? Colors.green : Colors.red,
                            size: 30,
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                employee.jobTitle,
                                style: GoogleFonts.cairo(color: Colors.grey),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'الرصيد: ${balance.toStringAsFixed(2)} يوم',
                                style: GoogleFonts.cairo(
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold,
                                  color: balance < 0 ? Colors.red : Colors.blue,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 24),

                  // Action Buttons
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton(
                      onPressed: isWorking
                          ? () =>
                                _confirmStartLeave(context, provider, employee)
                          : () => _confirmEndLeave(provider, employee),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: isWorking
                            ? Colors.orange
                            : Colors.green,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: Text(
                        isWorking ? 'تسجيل بدء إجازة' : 'تسجيل عودة للعمل',
                        style: GoogleFonts.cairo(
                          fontSize: 16,
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 24),

                  // Tabs
                  Container(
                    decoration: BoxDecoration(
                      color: Colors.grey[100],
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: TabBar(
                      labelColor: Colors.blue,
                      unselectedLabelColor: Colors.grey,
                      indicatorSize: TabBarIndicatorSize.tab,
                      indicator: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.05),
                            blurRadius: 4,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      tabs: [
                        Tab(
                          child: Text(
                            'سجل الإجازات',
                            style: GoogleFonts.cairo(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        Tab(
                          child: Text(
                            'سجل الحضور',
                            style: GoogleFonts.cairo(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),

                  // Tab Views
                  Expanded(
                    child: TabBarView(
                      children: [
                        // 1. Leave History
                        _leaveHistory.isEmpty
                            ? Center(
                                child: Text(
                                  'لا يوجد سجلات إجازة',
                                  style: GoogleFonts.cairo(color: Colors.grey),
                                ),
                              )
                            : ListView.builder(
                                itemCount: _leaveHistory.length,
                                itemBuilder: (context, index) {
                                  final record = _leaveHistory[index];
                                  return Card(
                                    elevation: 0,
                                    color: Colors.grey[50],
                                    margin: const EdgeInsets.only(bottom: 8),
                                    child: ListTile(
                                      leading: const Icon(
                                        LucideIcons.calendarCheck,
                                        color: Colors.blueGrey,
                                      ),
                                      title: Text(
                                        '${record.daysUsed?.toStringAsFixed(0) ?? 0} أيام إجازة',
                                        style: GoogleFonts.cairo(
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                      subtitle: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            '${record.startDate.toString().split(' ')[0]} - ${record.endDate?.toString().split(' ')[0] ?? "..."}',
                                            style: GoogleFonts.cairo(),
                                          ),
                                          if (record.priorWorkDays != null &&
                                              record.priorWorkDays! > 0)
                                            Text(
                                              'أيام عمل سابقة: ${record.priorWorkDays}',
                                              style: GoogleFonts.cairo(
                                                color: Colors.green,
                                                fontSize: 12,
                                              ),
                                            ),
                                        ],
                                      ),
                                    ),
                                  );
                                },
                              ),

                        // 2. Work History
                        _workHistory.isEmpty
                            ? Center(
                                child: Text(
                                  'لا يوجد سجلات حضور',
                                  style: GoogleFonts.cairo(color: Colors.grey),
                                ),
                              )
                            : ListView.builder(
                                itemCount: _workHistory.length,
                                itemBuilder: (context, index) {
                                  final record = _workHistory[index];
                                  return Card(
                                    elevation: 0,
                                    color: Colors.grey[50],
                                    margin: const EdgeInsets.only(bottom: 8),
                                    child: ListTile(
                                      leading: const Icon(
                                        LucideIcons.briefcase,
                                        color: Colors.green,
                                      ),
                                      title: Text(
                                        '${record.totalDays.toStringAsFixed(0)} أيام عمل',
                                        style: GoogleFonts.cairo(
                                          fontWeight: FontWeight.bold,
                                          color: Colors.green[700],
                                        ),
                                      ),
                                      subtitle: Text(
                                        '${record.startDate.toString().split(' ')[0]} - ${record.endDate.toString().split(' ')[0]}',
                                        style: GoogleFonts.cairo(),
                                      ),
                                      trailing: record.notes != null
                                          ? Tooltip(
                                              message: record.notes!,
                                              child: const Icon(
                                                Icons.info_outline,
                                              ),
                                            )
                                          : null,
                                    ),
                                  );
                                },
                              ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  void _confirmStartLeave(
    BuildContext context,
    LeaveProvider provider,
    Employee emp,
  ) {
    // حساب أيام العمل الحالية
    final currentWorkDays = provider.getCurrentWorkingDays(emp);
    final countTodayAsWork = currentWorkDays >= 11;

    // DEBUG: عرض تفاصيل الحساب
    debugPrint('=== حساب أيام العمل ===');
    debugPrint('تاريخ البداية: ${emp.startDate}');
    debugPrint('آخر إجازة: ${emp.lastLeaveEndDate}');
    debugPrint('أيام الحضور الابتدائية: ${emp.initialAttendanceDays}');
    debugPrint('أيام العمل الحالية: $currentWorkDays');
    debugPrint('اليوم يحسب عمل: $countTodayAsWork');

    final message = countTodayAsWork
        ? '✅ أيام العمل: $currentWorkDays يوم\n\n اليوم سيُحسب كيوم عمل.\nالإجازة تبدأ من الغد.'
        : '⚠️ أيام العمل: $currentWorkDays يوم فقط\n(أقل من 11 يوم)\n\n اليوم سيُحسب كيوم إجازة.';

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('بدء إجازة', style: GoogleFonts.cairo()),
        content: Text(message, style: GoogleFonts.cairo()),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text('إلغاء', style: GoogleFonts.cairo()),
          ),
          ElevatedButton(
            onPressed: () {
              provider.startLeave(
                emp,
                DateTime.now(),
                countTodayAsWork: countTodayAsWork,
              );
              Navigator.pop(ctx);
            },
            child: Text('تأكيد', style: GoogleFonts.cairo()),
          ),
        ],
      ),
    );
  }

  void _confirmEndLeave(LeaveProvider provider, Employee emp) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('تسجيل عودة للعمل', style: GoogleFonts.cairo()),
        content: Text(
          'أنت تقوم بتسجيل عودة الموظف من الإجازة.\n✅ سيتم احتساب هذا اليوم كيوم عمل.\n(زيادة في أيام الحضور)',
          style: GoogleFonts.cairo(),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text('إلغاء', style: GoogleFonts.cairo()),
          ),
          ElevatedButton(
            onPressed: () async {
              await provider.endLeave(emp, DateTime.now());
              if (mounted) {
                _loadHistory(); // Refresh history
                Navigator.of(context).pop();
              }
            },
            child: Text('تأكيد', style: GoogleFonts.cairo()),
          ),
        ],
      ),
    );
  }

  void _showAdjustmentDialog(
    BuildContext context,
    LeaveProvider provider,
    Employee emp,
  ) {
    final controller = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('تعديل يدوي للرصيد', style: GoogleFonts.cairo()),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'أدخل قيمة الإضافة (أو بالسالب للخصم):',
              style: GoogleFonts.cairo(),
            ),
            TextField(
              controller: controller,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(hintText: 'مثلاً: 5 أو -2'),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text('إلغاء', style: GoogleFonts.cairo()),
          ),
          ElevatedButton(
            onPressed: () {
              final val = double.tryParse(controller.text);
              if (val != null) {
                provider.adjustBalance(emp, val);
              }
              Navigator.pop(ctx);
            },
            child: Text('حفظ', style: GoogleFonts.cairo()),
          ),
        ],
      ),
    );
  }

  void _confirmDeleteEmployee(
    BuildContext context,
    LeaveProvider provider,
    Employee emp,
  ) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('حذف الموظف', style: GoogleFonts.cairo(color: Colors.red)),
        content: Text(
          'هل أنت متأكد من حذف ${emp.name}؟ هذا الإجراء لا يمكن التراجع عنه وسيتم حذف جميع سجلاته.',
          style: GoogleFonts.cairo(),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text('إلغاء', style: GoogleFonts.cairo()),
          ),
          ElevatedButton(
            onPressed: () async {
              await provider.deleteEmployee(emp.id!);
              if (context.mounted) {
                Navigator.pop(ctx); // Close dialog
                Navigator.pop(context); // Go back to list
              }
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: Text(
              'حذف',
              style: GoogleFonts.cairo(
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
