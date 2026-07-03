import 'package:flutter/material.dart';
import '../data/leave_database_helper.dart';
import '../data/models/leave_settings.dart';
import '../data/models/employee.dart';
import '../data/models/leave_record.dart';
import '../data/models/work_record.dart';

class LeaveProvider with ChangeNotifier {
  LeaveSettings _settings = LeaveSettings.defaults();
  List<Employee> _employees = [];

  // Cache balances to avoid calling calculation constantly in build
  final Map<int, double> _balances = {};

  LeaveSettings get settings => _settings;
  List<Employee> get employees => _employees;

  // --- Loading ---
  Future<void> loadData() async {
    _settings = await LeaveDatabaseHelper.instance.getSettings();
    await loadEmployees();
  }

  Future<void> loadEmployees() async {
    _employees = await LeaveDatabaseHelper.instance.getAllEmployees();
    for (var emp in _employees) {
      if (emp.id != null) {
        _balances[emp.id!] = _calculateBalance(emp);
      }
    }
    notifyListeners();
  }

  // --- Settings ---
  Future<void> updateSettings(double attendanceDays, double rewardDays) async {
    final newSettings = LeaveSettings(
      id: _settings.id,
      attendanceDaysPerLeave: attendanceDays,
      leaveRewardDays: rewardDays,
    );
    await LeaveDatabaseHelper.instance.updateSettings(newSettings);
    _settings = newSettings;
    await loadEmployees(); // Recalculate balances
  }

  // --- Employee Management ---
  Future<void> addEmployee(
    String name,
    String jobTitle,
    DateTime startDate, {
    double initialBalance = 0,
  }) async {
    final newEmp = Employee(
      name: name,
      jobTitle: jobTitle,
      startDate: startDate,
      initialAttendanceDays: 0,
      manualAdjustments:
          initialBalance, // Use manualAdjustments for initial balance
    );
    await LeaveDatabaseHelper.instance.addEmployee(newEmp);
    await loadEmployees();
  }

  Future<void> deleteEmployee(int id) async {
    await LeaveDatabaseHelper.instance.deleteEmployee(id);
    await loadEmployees();
  }

  // --- Leave Logic ---

  // 1. Calculate Balance
  double _calculateBalance(Employee emp) {
    if (emp.id == null) return 0.0;

    // Rule: actualWorkingDays = today - startDate - totalDaysOfLeave
    // Earned = (actualWorkingDays / attendanceDays) * leaveRewardDays
    // Balance = Earned + Adjustments - DaysSpentOnLeave

    final now = DateTime.now();

    // Strip time to consider calendar days only
    final today = DateTime(now.year, now.month, now.day);
    final start = DateTime(
      emp.startDate.year,
      emp.startDate.month,
      emp.startDate.day,
    );

    // Raw days since start (including everything)
    // Add 1 to calculate total days inclusively (consistent with getCurrentWorkingDays)
    final totalDaysSinceStart = today.difference(start).inDays + 1;

    if (totalDaysSinceStart < 0) return 0.0; // Started in future?

    // Total days actually spent ON LEAVE
    // We use the field stored in Employee to allow caching,
    // AND if currently on leave, we add the current period.
    double daysSpentOnLeave = emp.totalDaysSpentOnLeave;

    // If currently ON LEAVE, add dynamic duration
    if (emp.currentStatus == 'onLeave' && emp.lastLeaveStartDate != null) {
      // قاعدة 12 ظهراً:
      // إذا تجاوزت الساعة 12 ظهراً، يحسب اليوم كيوم إجازة إضافي.
      // إذا لم تتجاوز 12 ظهراً، لا يحسب اليوم.

      final startDate = DateTime(
        emp.lastLeaveStartDate!.year,
        emp.lastLeaveStartDate!.month,
        emp.lastLeaveStartDate!.day,
      );
      final currentDate = DateTime(now.year, now.month, now.day);

      int diff = currentDate.difference(startDate).inDays;

      // إذا كانت الساعة >= 12، نضيف اليوم للحساب
      if (now.hour >= 12) {
        diff += 1;
      }

      if (diff > 0) {
        daysSpentOnLeave += diff;
      }
    }

    // Actual Working Days formula
    // "ActualWorkingDays = today - startDate - totalDaysOfLeave"
    double actualWorkingDays =
        totalDaysSinceStart - daysSpentOnLeave + emp.initialAttendanceDays;
    if (actualWorkingDays < 0) actualWorkingDays = 0;

    // Earned Leave
    // (Working / Ratio) * Reward
    double earnedLeave =
        (actualWorkingDays / _settings.attendanceDaysPerLeave) *
        _settings.leaveRewardDays;

    // Total Balance
    double totalBalance =
        earnedLeave + emp.manualAdjustments - daysSpentOnLeave;

    return totalBalance;
  }

  double getBalance(int empId) {
    // Calculcate on the fly to ensure fresh data (hot reload safe)
    try {
      final emp = _employees.firstWhere((e) => e.id == empId);
      return _calculateBalance(emp);
    } catch (e) {
      return 0.0;
    }
  }

  // --- حساب أيام العمل الحالية ---

  /// الحصول على بداية يوم العمل (الساعة 5 صباحاً)
  DateTime _getWorkDayStart(DateTime date) {
    return DateTime(date.year, date.month, date.day, 5, 0, 0);
  }

  /// الحصول على التاريخ الفعلي للحساب (مع مراعاة أن اليوم يبدأ من الساعة 5 صباحاً)
  DateTime _getEffectiveDate(DateTime date) {
    final workDayStart = _getWorkDayStart(date);
    // إذا الوقت قبل الساعة 5 صباحاً، نعتبره اليوم السابق
    if (date.isBefore(workDayStart)) {
      return date.subtract(const Duration(days: 1));
    }
    return date;
  }

  /// حساب أيام العمل الحالية (من آخر إجازة أو من بداية العمل)
  int getCurrentWorkingDays(Employee emp) {
    if (emp.currentStatus != 'working') return 0;

    final now = DateTime.now();
    final effectiveNow = _getEffectiveDate(now);
    final effectiveDay = DateTime(
      effectiveNow.year,
      effectiveNow.month,
      effectiveNow.day,
    );

    DateTime fromDate;
    if (emp.lastLeaveEndDate != null) {
      // حساب من تاريخ العودة من آخر إجازة
      fromDate = emp.lastLeaveEndDate!;
    } else {
      // لم يأخذ إجازة من قبل، حساب من تاريخ البداية
      fromDate = emp.startDate;
    }

    final fromStart = DateTime(fromDate.year, fromDate.month, fromDate.day);
    final daysDiff = effectiveDay.difference(fromStart).inDays;

    // إضافة أيام الحضور الابتدائية (إن وجدت)
    // ونضيف 1 لأن daysDiff يحسب الفرق الزمني (Nights passed)، ونحن نريد عدد الأيام شاملة اليوم الحالي
    return daysDiff + 1 + emp.initialAttendanceDays.toInt();
  }

  // 2. Start Leave
  /// countTodayAsWork: إذا كان true، يوم النزول يحسب كيوم عمل (الإجازة تبدأ من الغد)
  Future<void> startLeave(
    Employee emp,
    DateTime startDate, {
    bool countTodayAsWork = false,
  }) async {
    if (emp.currentStatus == 'onLeave') return;

    // 1. حساب وتحزين أيام العمل الحالية قبل تغيير الحالة
    final currentWorkDays = getCurrentWorkingDays(emp);

    // 2. إنشاء سجل حضور (فترة العمل المنتهية)
    DateTime workStartDate;
    if (emp.lastLeaveEndDate != null) {
      workStartDate = emp.lastLeaveEndDate!;
    } else {
      workStartDate = emp.startDate;
    }

    DateTime workEndDate;
    if (countTodayAsWork) {
      // الإجازة تبدأ غداً، إذن العمل ينتهي اليوم
      workEndDate = startDate;
    } else {
      // الإجازة تبدأ اليوم، إذن العمل انتهى الأمس
      workEndDate = startDate.subtract(const Duration(days: 1));
    }

    // تأكد من أن تاريخ النهاية بعد أو يساوي البداية لضمان المنطق
    if (workEndDate.isBefore(workStartDate)) {
      workEndDate = workStartDate;
    }

    // إنشاء السجل
    final workRecord = WorkRecord(
      employeeId: emp.id!,
      startDate: workStartDate,
      endDate: workEndDate,
      totalDays: currentWorkDays.toDouble(),
      notes: "فترة عمل قبل إجازة ${startDate.toString().split(' ')[0]}",
    );
    await LeaveDatabaseHelper.instance.addWorkRecord(workRecord);

    // 3. تحديث الموظف وبدء الإجازة
    final actualLeaveStart = countTodayAsWork
        ? startDate.add(const Duration(days: 1))
        : startDate;

    final updatedEmp = Employee(
      id: emp.id,
      name: emp.name,
      jobTitle: emp.jobTitle,
      startDate: emp.startDate,
      currentStatus: 'onLeave',
      manualAdjustments: emp.manualAdjustments,
      lastLeaveStartDate: actualLeaveStart, // حفظ تاريخ بدء الإجازة الفعلي
      lastLeaveEndDate: null,
      totalDaysSpentOnLeave: emp.totalDaysSpentOnLeave,
      initialAttendanceDays: emp.initialAttendanceDays,
      lastWorkDaysCache:
          currentWorkDays, // تخزين أيام العمل لاستخدامها في سجل الإجازة
    );

    await LeaveDatabaseHelper.instance.updateEmployee(updatedEmp);
    await loadEmployees();
  }

  // 3. End Leave
  Future<void> endLeave(Employee emp, DateTime returnDate) async {
    if (emp.currentStatus != 'onLeave' || emp.lastLeaveStartDate == null) {
      return;
    }

    // استرجاع أيام العمل السابقة من الكاش
    final priorWorkDays = emp.lastWorkDaysCache;

    // قاعدة المستخدم الجديدة:
    // عند العودة للعمل، يحسب اليوم الذي عاد فيه كيوم عمل "مهما كانت الساعة".
    // "يصبح عداد العامل واحد صحيح عدد ايام حضور".

    // إذن: أيام الإجازة = الفرق بين تاريخ العودة وتاريخ بدء الإجازة فقط.
    // تاريخ بداية العمل الجديد = تاريخ العودة نفسه (لأن اليوم عمل).

    final startYMD = DateTime(
      emp.lastLeaveStartDate!.year,
      emp.lastLeaveStartDate!.month,
      emp.lastLeaveStartDate!.day,
    );
    final returnYMD = DateTime(
      returnDate.year,
      returnDate.month,
      returnDate.day,
    );

    // الفرق بالأيام (تاريخ العودة - تاريخ البدء)
    // مثال: بدأ 1 يناير، عاد 5 يناير.
    // الفرق = 4 أيام (1, 2, 3, 4). يوم 5 هو يوم العودة (عمل).
    int daysDifference = returnYMD.difference(startYMD).inDays;

    double daysTaken = daysDifference.toDouble();

    // تاريخ بداية العمل الجديد هو تاريخ العودة نفسه
    DateTime effectiveWorkStartDate = returnYMD;

    if (daysTaken < 0) {
      daysTaken = 0;
    }

    // Update Total Days Spent and Status
    final updatedEmp = Employee(
      id: emp.id,
      name: emp.name,
      jobTitle: emp.jobTitle,
      startDate: emp.startDate,
      currentStatus: 'working',
      manualAdjustments: emp.manualAdjustments,
      lastLeaveStartDate: emp.lastLeaveStartDate,
      lastLeaveEndDate:
          effectiveWorkStartDate, // تخزين تاريخ بداية العمل الجديد
      totalDaysSpentOnLeave: emp.totalDaysSpentOnLeave + daysTaken,
      initialAttendanceDays: emp.initialAttendanceDays,
      lastWorkDaysCache: 0, // تصفير الكاش
    );

    // Create Record
    final record = LeaveRecord(
      employeeId: emp.id!,
      startDate: emp.lastLeaveStartDate!,
      endDate: returnDate,
      daysUsed: daysTaken,
      notes: "عودة للعمل",
      priorWorkDays: priorWorkDays, // حفظ أيام العمل السابقة في السجل
    );

    await LeaveDatabaseHelper.instance.updateEmployee(updatedEmp);
    await LeaveDatabaseHelper.instance.addRecord(record);
    await loadEmployees();
  }

  // 4. Manual Adjustment
  Future<void> adjustBalance(Employee emp, double amount) async {
    final updatedEmp = Employee(
      id: emp.id,
      name: emp.name,
      jobTitle: emp.jobTitle,
      startDate: emp.startDate,
      currentStatus: emp.currentStatus,
      manualAdjustments: emp.manualAdjustments + amount,
      lastLeaveStartDate: emp.lastLeaveStartDate,
      lastLeaveEndDate: emp.lastLeaveEndDate,
      totalDaysSpentOnLeave: emp.totalDaysSpentOnLeave,
    );
    await LeaveDatabaseHelper.instance.updateEmployee(updatedEmp);
    await loadEmployees();
  }

  // Helper for Deficit Text
  String getDeficitMessage(int empId) {
    double bal = getBalance(empId);
    if (bal >= 0) return '';

    // "Required to return to zero = abs(bal) * attendanceSays"
    double needed = bal.abs() * _settings.attendanceDaysPerLeave;
    return 'مطلوب حضور ${needed.toStringAsFixed(1)} يوم لسداد العجز';
  }

  // --- التقارير ---
  Future<List<LeaveRecord>> getEmployeeRecords(int empId) async {
    return await LeaveDatabaseHelper.instance.getRecordsForEmployee(empId);
  }

  Future<List<WorkRecord>> getEmployeeWorkRecords(int empId) async {
    return await LeaveDatabaseHelper.instance.getWorkRecordsForEmployee(empId);
  }
}
