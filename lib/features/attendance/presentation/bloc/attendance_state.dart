import 'package:equatable/equatable.dart';

import '../../domain/entities/attendance.dart';

abstract class AttendanceState extends Equatable {
  const AttendanceState();

  @override
  List<Object?> get props => [];
}

/// Initial state
class AttendanceInitial extends AttendanceState {
  const AttendanceInitial();
}

/// Loading state
class AttendanceLoading extends AttendanceState {
  const AttendanceLoading();
}

/// Today's attendance loaded
class TodayAttendanceLoaded extends AttendanceState {
  final Attendance? attendance;

  const TodayAttendanceLoaded(this.attendance);

  @override
  List<Object?> get props => [attendance];
}

/// Check in/out in progress
class AttendanceOperationInProgress extends AttendanceState {
  final String operation;

  const AttendanceOperationInProgress(this.operation);

  @override
  List<Object?> get props => [operation];
}

/// Check in/out success
class AttendanceOperationSuccess extends AttendanceState {
  final String message;
  final Attendance attendance;

  const AttendanceOperationSuccess({
    required this.message,
    required this.attendance,
  });

  @override
  List<Object?> get props => [message, attendance];
}

/// Attendance history loaded
class AttendanceHistoryLoaded extends AttendanceState {
  final List<Attendance> history;
  final int month;
  final int year;

  const AttendanceHistoryLoaded({
    required this.history,
    required this.month,
    required this.year,
  });

  @override
  List<Object?> get props => [history, month, year];
}

/// Attendance summary loaded
class AttendanceSummaryLoaded extends AttendanceState {
  final AttendanceSummary summary;

  const AttendanceSummaryLoaded(this.summary);

  @override
  List<Object?> get props => [summary];
}

/// Team attendance loaded
class TeamAttendanceLoaded extends AttendanceState {
  final List<Attendance> teamAttendance;
  final DateTime date;

  const TeamAttendanceLoaded({
    required this.teamAttendance,
    required this.date,
  });

  @override
  List<Object?> get props => [teamAttendance, date];
}

/// Attendance error
class AttendanceError extends AttendanceState {
  final String message;

  const AttendanceError(this.message);

  @override
  List<Object?> get props => [message];
}
