class WorkRecord {
  final int? id;
  final int employeeId;
  final DateTime startDate;
  final DateTime endDate;
  final double totalDays;
  final String? notes;

  WorkRecord({
    this.id,
    required this.employeeId,
    required this.startDate,
    required this.endDate,
    required this.totalDays,
    this.notes,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'employee_id': employeeId,
      'start_date': startDate.toIso8601String(),
      'end_date': endDate.toIso8601String(),
      'total_days': totalDays,
      'notes': notes,
    };
  }

  factory WorkRecord.fromMap(Map<String, dynamic> map) {
    return WorkRecord(
      id: map['id'],
      employeeId: map['employee_id'],
      startDate: DateTime.parse(map['start_date']),
      endDate: DateTime.parse(map['end_date']),
      totalDays: map['total_days'],
      notes: map['notes'],
    );
  }
}
