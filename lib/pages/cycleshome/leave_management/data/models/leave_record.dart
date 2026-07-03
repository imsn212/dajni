class LeaveRecord {
  final int? id;
  final int employeeId; // New Field
  final String type;
  final DateTime startDate;
  final DateTime? endDate;
  final double? daysUsed;
  final String? notes;
  final int? priorWorkDays;

  LeaveRecord({
    this.id,
    required this.employeeId,
    this.type = 'leave',
    required this.startDate,
    this.endDate,
    this.daysUsed,
    this.notes,
    this.priorWorkDays,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'employee_id': employeeId,
      'type': type,
      'start_date': startDate.toIso8601String(),
      'end_date': endDate?.toIso8601String(),
      'days_used': daysUsed,
      'notes': notes,
      'prior_work_days': priorWorkDays,
    };
  }

  factory LeaveRecord.fromMap(Map<String, dynamic> map) {
    return LeaveRecord(
      id: map['id'],
      employeeId: map['employee_id'],
      type: map['type'],
      startDate: DateTime.parse(map['start_date']),
      endDate: map['end_date'] != null ? DateTime.parse(map['end_date']) : null,
      daysUsed: map['days_used'],
      notes: map['notes'],
      priorWorkDays: map['prior_work_days'],
    );
  }
}
