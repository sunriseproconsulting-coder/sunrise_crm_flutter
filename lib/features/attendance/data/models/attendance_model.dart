import '../../domain/entities/attendance.dart';

/// Attendance model for serialization/deserialization
class AttendanceModel extends Attendance {
  const AttendanceModel({
    required super.id,
    required super.userId,
    super.userName,
    required super.date,
    super.checkIn,
    super.checkOut,
    super.checkInLatitude,
    super.checkInLongitude,
    super.checkInAddress,
    super.checkOutLatitude,
    super.checkOutLongitude,
    super.checkOutAddress,
    required super.status,
    super.workingMinutes,
    super.notes,
    required super.createdAt,
  });

  factory AttendanceModel.fromJson(Map<String, dynamic> json) {
    return AttendanceModel(
      id: _parseInt(json['id']),
      userId: _parseInt(json['user_id'] ?? json['userId']),
      userName: json['user_name'] ?? json['userName'],
      date: _parseDate(json['date']),
      checkIn: json['check_in'] != null || json['checkIn'] != null
          ? _parseDateTime(json['check_in'] ?? json['checkIn'])
          : null,
      checkOut: json['check_out'] != null || json['checkOut'] != null
          ? _parseDateTime(json['check_out'] ?? json['checkOut'])
          : null,
      checkInLatitude: _parseDouble(json['check_in_latitude'] ?? json['checkInLatitude']),
      checkInLongitude: _parseDouble(json['check_in_longitude'] ?? json['checkInLongitude']),
      checkInAddress: json['check_in_address'] ?? json['checkInAddress'],
      checkOutLatitude: _parseDouble(json['check_out_latitude'] ?? json['checkOutLatitude']),
      checkOutLongitude: _parseDouble(json['check_out_longitude'] ?? json['checkOutLongitude']),
      checkOutAddress: json['check_out_address'] ?? json['checkOutAddress'],
      status: json['status'] ?? AttendanceStatus.present,
      workingMinutes: json['working_minutes'] != null
          ? _parseInt(json['working_minutes'])
          : null,
      notes: json['notes'],
      createdAt: _parseDateTime(json['created_at'] ?? json['createdAt']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'user_name': userName,
      'date': '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}',
      'check_in': checkIn?.toIso8601String(),
      'check_out': checkOut?.toIso8601String(),
      'check_in_latitude': checkInLatitude,
      'check_in_longitude': checkInLongitude,
      'check_in_address': checkInAddress,
      'check_out_latitude': checkOutLatitude,
      'check_out_longitude': checkOutLongitude,
      'check_out_address': checkOutAddress,
      'status': status,
      'working_minutes': workingMinutes,
      'notes': notes,
    };
  }

  factory AttendanceModel.fromEntity(Attendance attendance) {
    return AttendanceModel(
      id: attendance.id,
      userId: attendance.userId,
      userName: attendance.userName,
      date: attendance.date,
      checkIn: attendance.checkIn,
      checkOut: attendance.checkOut,
      checkInLatitude: attendance.checkInLatitude,
      checkInLongitude: attendance.checkInLongitude,
      checkInAddress: attendance.checkInAddress,
      checkOutLatitude: attendance.checkOutLatitude,
      checkOutLongitude: attendance.checkOutLongitude,
      checkOutAddress: attendance.checkOutAddress,
      status: attendance.status,
      workingMinutes: attendance.workingMinutes,
      notes: attendance.notes,
      createdAt: attendance.createdAt,
    );
  }
}

/// Attendance summary model
class AttendanceSummaryModel extends AttendanceSummary {
  const AttendanceSummaryModel({
    required super.userId,
    required super.month,
    required super.year,
    required super.presentDays,
    required super.absentDays,
    required super.halfDays,
    required super.leaveDays,
    required super.lateDays,
    required super.totalWorkingDays,
    required super.totalWorkingMinutes,
  });

  factory AttendanceSummaryModel.fromJson(Map<String, dynamic> json) {
    return AttendanceSummaryModel(
      userId: _parseInt(json['user_id'] ?? json['userId']),
      month: _parseInt(json['month']),
      year: _parseInt(json['year']),
      presentDays: _parseInt(json['present_days'] ?? json['presentDays']),
      absentDays: _parseInt(json['absent_days'] ?? json['absentDays']),
      halfDays: _parseInt(json['half_days'] ?? json['halfDays']),
      leaveDays: _parseInt(json['leave_days'] ?? json['leaveDays']),
      lateDays: _parseInt(json['late_days'] ?? json['lateDays']),
      totalWorkingDays: _parseInt(json['total_working_days'] ?? json['totalWorkingDays']),
      totalWorkingMinutes: _parseInt(json['total_working_minutes'] ?? json['totalWorkingMinutes']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'user_id': userId,
      'month': month,
      'year': year,
      'present_days': presentDays,
      'absent_days': absentDays,
      'half_days': halfDays,
      'leave_days': leaveDays,
      'late_days': lateDays,
      'total_working_days': totalWorkingDays,
      'total_working_minutes': totalWorkingMinutes,
    };
  }
}

// Helper functions
int _parseInt(dynamic value) {
  if (value == null) return 0;
  if (value is int) return value;
  if (value is double) return value.toInt();
  if (value is String) return int.tryParse(value) ?? 0;
  return 0;
}

double? _parseDouble(dynamic value) {
  if (value == null) return null;
  if (value is double) return value;
  if (value is int) return value.toDouble();
  if (value is String) return double.tryParse(value);
  return null;
}

DateTime _parseDateTime(dynamic value) {
  if (value == null) return DateTime.now();
  if (value is DateTime) return value;
  if (value is String) return DateTime.tryParse(value) ?? DateTime.now();
  return DateTime.now();
}

DateTime _parseDate(dynamic value) {
  if (value == null) return DateTime.now();
  if (value is DateTime) return value;
  if (value is String) {
    final parsed = DateTime.tryParse(value);
    if (parsed != null) return DateTime(parsed.year, parsed.month, parsed.day);
  }
  return DateTime.now();
}
