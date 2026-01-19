import 'package:equatable/equatable.dart';

/// Attendance status types
class AttendanceStatus {
  static const String present = 'present';
  static const String absent = 'absent';
  static const String halfDay = 'half_day';
  static const String onLeave = 'on_leave';
  static const String weekOff = 'week_off';
  static const String holiday = 'holiday';
  static const String late = 'late';

  static const List<String> values = [
    present,
    absent,
    halfDay,
    onLeave,
    weekOff,
    holiday,
    late,
  ];
}

/// Attendance entity
class Attendance extends Equatable {
  final int id;
  final int userId;
  final String? userName;
  final DateTime date;
  final DateTime? checkIn;
  final DateTime? checkOut;
  final double? checkInLatitude;
  final double? checkInLongitude;
  final String? checkInAddress;
  final double? checkOutLatitude;
  final double? checkOutLongitude;
  final String? checkOutAddress;
  final String status;
  final int? workingMinutes;
  final String? notes;
  final DateTime createdAt;

  const Attendance({
    required this.id,
    required this.userId,
    this.userName,
    required this.date,
    this.checkIn,
    this.checkOut,
    this.checkInLatitude,
    this.checkInLongitude,
    this.checkInAddress,
    this.checkOutLatitude,
    this.checkOutLongitude,
    this.checkOutAddress,
    required this.status,
    this.workingMinutes,
    this.notes,
    required this.createdAt,
  });

  /// Check if user has checked in today
  bool get hasCheckedIn => checkIn != null;

  /// Check if user has checked out today
  bool get hasCheckedOut => checkOut != null;

  /// Check if check-in has location
  bool get hasCheckInLocation =>
      checkInLatitude != null && checkInLongitude != null;

  /// Check if check-out has location
  bool get hasCheckOutLocation =>
      checkOutLatitude != null && checkOutLongitude != null;

  /// Get formatted check-in time
  String? get formattedCheckIn {
    if (checkIn == null) return null;
    return '${checkIn!.hour.toString().padLeft(2, '0')}:${checkIn!.minute.toString().padLeft(2, '0')}';
  }

  /// Get formatted check-out time
  String? get formattedCheckOut {
    if (checkOut == null) return null;
    return '${checkOut!.hour.toString().padLeft(2, '0')}:${checkOut!.minute.toString().padLeft(2, '0')}';
  }

  /// Get formatted working hours
  String? get formattedWorkingHours {
    if (workingMinutes == null) return null;
    final hours = workingMinutes! ~/ 60;
    final minutes = workingMinutes! % 60;
    if (hours > 0) {
      return '${hours}h ${minutes}m';
    }
    return '${minutes}m';
  }

  /// Get display status
  String get displayStatus {
    switch (status) {
      case AttendanceStatus.present:
        return 'Present';
      case AttendanceStatus.absent:
        return 'Absent';
      case AttendanceStatus.halfDay:
        return 'Half Day';
      case AttendanceStatus.onLeave:
        return 'On Leave';
      case AttendanceStatus.weekOff:
        return 'Week Off';
      case AttendanceStatus.holiday:
        return 'Holiday';
      case AttendanceStatus.late:
        return 'Late';
      default:
        return status;
    }
  }

  @override
  List<Object?> get props => [
        id,
        userId,
        userName,
        date,
        checkIn,
        checkOut,
        checkInLatitude,
        checkInLongitude,
        checkInAddress,
        checkOutLatitude,
        checkOutLongitude,
        checkOutAddress,
        status,
        workingMinutes,
        notes,
        createdAt,
      ];
}

/// Monthly attendance summary
class AttendanceSummary extends Equatable {
  final int userId;
  final int month;
  final int year;
  final int presentDays;
  final int absentDays;
  final int halfDays;
  final int leaveDays;
  final int lateDays;
  final int totalWorkingDays;
  final int totalWorkingMinutes;

  const AttendanceSummary({
    required this.userId,
    required this.month,
    required this.year,
    required this.presentDays,
    required this.absentDays,
    required this.halfDays,
    required this.leaveDays,
    required this.lateDays,
    required this.totalWorkingDays,
    required this.totalWorkingMinutes,
  });

  /// Get attendance percentage
  double get attendancePercentage {
    if (totalWorkingDays == 0) return 0;
    return ((presentDays + halfDays * 0.5) / totalWorkingDays) * 100;
  }

  /// Get formatted total working hours
  String get formattedTotalHours {
    final hours = totalWorkingMinutes ~/ 60;
    final minutes = totalWorkingMinutes % 60;
    return '${hours}h ${minutes}m';
  }

  @override
  List<Object?> get props => [
        userId,
        month,
        year,
        presentDays,
        absentDays,
        halfDays,
        leaveDays,
        lateDays,
        totalWorkingDays,
        totalWorkingMinutes,
      ];
}
