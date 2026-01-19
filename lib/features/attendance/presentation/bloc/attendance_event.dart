import 'package:equatable/equatable.dart';

abstract class AttendanceEvent extends Equatable {
  const AttendanceEvent();

  @override
  List<Object?> get props => [];
}

/// Load today's attendance
class LoadTodayAttendance extends AttendanceEvent {
  const LoadTodayAttendance();
}

/// Check in with location
class CheckInEvent extends AttendanceEvent {
  final double latitude;
  final double longitude;
  final String? address;

  const CheckInEvent({
    required this.latitude,
    required this.longitude,
    this.address,
  });

  @override
  List<Object?> get props => [latitude, longitude, address];
}

/// Check out with location
class CheckOutEvent extends AttendanceEvent {
  final double latitude;
  final double longitude;
  final String? address;

  const CheckOutEvent({
    required this.latitude,
    required this.longitude,
    this.address,
  });

  @override
  List<Object?> get props => [latitude, longitude, address];
}

/// Load attendance history
class LoadAttendanceHistory extends AttendanceEvent {
  final int month;
  final int year;

  const LoadAttendanceHistory({
    required this.month,
    required this.year,
  });

  @override
  List<Object?> get props => [month, year];
}

/// Load attendance summary
class LoadAttendanceSummary extends AttendanceEvent {
  final int month;
  final int year;

  const LoadAttendanceSummary({
    required this.month,
    required this.year,
  });

  @override
  List<Object?> get props => [month, year];
}

/// Load team attendance (for managers)
class LoadTeamAttendance extends AttendanceEvent {
  final DateTime date;

  const LoadTeamAttendance(this.date);

  @override
  List<Object?> get props => [date];
}

/// Mark attendance (for admin)
class MarkAttendanceEvent extends AttendanceEvent {
  final int userId;
  final DateTime date;
  final String status;
  final String? notes;

  const MarkAttendanceEvent({
    required this.userId,
    required this.date,
    required this.status,
    this.notes,
  });

  @override
  List<Object?> get props => [userId, date, status, notes];
}
