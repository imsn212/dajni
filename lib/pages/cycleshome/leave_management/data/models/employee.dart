class Employee {
  final int? id;
  final String name;
  final String jobTitle;
  final DateTime startDate; // Contract/Farm Start Date
  final String currentStatus; // 'working' or 'onLeave'

  // Stored calculated fields (optional, but good for caching if DB becomes large)
  // For now we will calculate dynamically, but storing 'manualAdjustments' is crucial.
  final double manualAdjustments;

  // Tracking last leave state to help with "Start/End" logic
  final DateTime? lastLeaveStartDate;
  final DateTime? lastLeaveEndDate;

  // Total days spent on leave historically (to avoid recalculating from 0 every time)
  // Or we can recalculate from records. Let's start with recalculating from records for accuracy,
  // but if we want to "archive" old years, we might need this.
  // Requirement says "Total balance = earned ... - daysSpentOnLeave".
  // Let's store "daysSpentOnLeave" as a cache or calculate it.
  // We'll store it to make the "view" fast.
  final double totalDaysSpentOnLeave;

  // Initial attendance days (for employees who worked before being added to system)
  final double initialAttendanceDays;

  // Cache for work days before current leave
  final int lastWorkDaysCache;

  Employee({
    this.id,
    required this.name,
    required this.jobTitle,
    required this.startDate,
    this.currentStatus = 'working',
    this.manualAdjustments = 0.0,
    this.lastLeaveStartDate,
    this.lastLeaveEndDate,
    this.totalDaysSpentOnLeave = 0.0,
    this.initialAttendanceDays = 0.0,
    this.lastWorkDaysCache = 0,
  });

  Map<String, dynamic> toMap() {
    final map = <String, dynamic>{
      'name': name,
      'job_title': jobTitle,
      'start_date': startDate.toIso8601String(),
      'current_status': currentStatus,
      'manual_adjustments': manualAdjustments,
      'last_leave_start_date': lastLeaveStartDate?.toIso8601String(),
      'last_leave_end_date': lastLeaveEndDate?.toIso8601String(),
      'total_days_spent_on_leave': totalDaysSpentOnLeave,
      'initial_attendance_days': initialAttendanceDays,
      'last_work_days_cache': lastWorkDaysCache,
    };
    if (id != null) {
      map['id'] = id;
    }
    return map;
  }

  factory Employee.fromMap(Map<String, dynamic> map) {
    return Employee(
      id: map['id'],
      name: map['name'],
      jobTitle: map['job_title'],
      startDate: DateTime.parse(map['start_date']),
      currentStatus: map['current_status'],
      manualAdjustments: map['manual_adjustments']?.toDouble() ?? 0.0,
      lastLeaveStartDate: map['last_leave_start_date'] != null
          ? DateTime.parse(map['last_leave_start_date'])
          : null,
      lastLeaveEndDate: map['last_leave_end_date'] != null
          ? DateTime.parse(map['last_leave_end_date'])
          : null,
      totalDaysSpentOnLeave:
          map['total_days_spent_on_leave']?.toDouble() ?? 0.0,
      initialAttendanceDays: map['initial_attendance_days']?.toDouble() ?? 0.0,
      lastWorkDaysCache: map['last_work_days_cache'] ?? 0,
    );
  }
}
