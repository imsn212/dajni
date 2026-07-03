class LeaveSettings {
  final int id;
  // How many days of attendance equal...
  final double attendanceDaysPerLeave;
  // ... how many reward days?
  final double leaveRewardDays;

  LeaveSettings({
    this.id = 1,
    required this.attendanceDaysPerLeave,
    this.leaveRewardDays = 1.0,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'attendance_days_per_leave': attendanceDaysPerLeave,
      'leave_reward_days': leaveRewardDays,
    };
  }

  factory LeaveSettings.fromMap(Map<String, dynamic> map) {
    return LeaveSettings(
      id: map['id'],
      attendanceDaysPerLeave: map['attendance_days_per_leave'],
      leaveRewardDays: map['leave_reward_days']?.toDouble() ?? 1.0,
    );
  }

  // Default settings: 3.5 days work = 1 day leave
  factory LeaveSettings.defaults() {
    return LeaveSettings(attendanceDaysPerLeave: 3.5, leaveRewardDays: 1.0);
  }
}
