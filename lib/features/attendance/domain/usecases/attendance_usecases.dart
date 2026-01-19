import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';

import '../../../../core/error/failures.dart';
import '../entities/attendance.dart';
import '../repositories/attendance_repository.dart';

/// Use case to get today's attendance
class GetTodayAttendance {
  final AttendanceRepository repository;

  GetTodayAttendance(this.repository);

  Future<Either<Failure, Attendance?>> call() async {
    return await repository.getTodayAttendance();
  }
}

/// Use case to check in
class CheckIn {
  final AttendanceRepository repository;

  CheckIn(this.repository);

  Future<Either<Failure, Attendance>> call(CheckInParams params) async {
    return await repository.checkIn(
      latitude: params.latitude,
      longitude: params.longitude,
      address: params.address,
    );
  }
}

/// Parameters for check in
class CheckInParams extends Equatable {
  final double latitude;
  final double longitude;
  final String? address;

  const CheckInParams({
    required this.latitude,
    required this.longitude,
    this.address,
  });

  @override
  List<Object?> get props => [latitude, longitude, address];
}

/// Use case to check out
class CheckOut {
  final AttendanceRepository repository;

  CheckOut(this.repository);

  Future<Either<Failure, Attendance>> call(CheckOutParams params) async {
    return await repository.checkOut(
      latitude: params.latitude,
      longitude: params.longitude,
      address: params.address,
    );
  }
}

/// Parameters for check out
class CheckOutParams extends Equatable {
  final double latitude;
  final double longitude;
  final String? address;

  const CheckOutParams({
    required this.latitude,
    required this.longitude,
    this.address,
  });

  @override
  List<Object?> get props => [latitude, longitude, address];
}

/// Use case to get attendance history
class GetAttendanceHistory {
  final AttendanceRepository repository;

  GetAttendanceHistory(this.repository);

  Future<Either<Failure, List<Attendance>>> call(AttendanceHistoryParams params) async {
    return await repository.getAttendanceHistory(
      month: params.month,
      year: params.year,
    );
  }
}

/// Parameters for attendance history
class AttendanceHistoryParams extends Equatable {
  final int month;
  final int year;

  const AttendanceHistoryParams({
    required this.month,
    required this.year,
  });

  @override
  List<Object?> get props => [month, year];
}

/// Use case to get attendance summary
class GetAttendanceSummary {
  final AttendanceRepository repository;

  GetAttendanceSummary(this.repository);

  Future<Either<Failure, AttendanceSummary>> call(AttendanceSummaryParams params) async {
    return await repository.getAttendanceSummary(
      month: params.month,
      year: params.year,
    );
  }
}

/// Parameters for attendance summary
class AttendanceSummaryParams extends Equatable {
  final int month;
  final int year;

  const AttendanceSummaryParams({
    required this.month,
    required this.year,
  });

  @override
  List<Object?> get props => [month, year];
}

/// Use case to get team attendance
class GetTeamAttendance {
  final AttendanceRepository repository;

  GetTeamAttendance(this.repository);

  Future<Either<Failure, List<Attendance>>> call(DateTime date) async {
    return await repository.getTeamAttendance(date: date);
  }
}

/// Use case to mark attendance (admin)
class MarkAttendance {
  final AttendanceRepository repository;

  MarkAttendance(this.repository);

  Future<Either<Failure, Attendance>> call(MarkAttendanceParams params) async {
    return await repository.markAttendance(
      userId: params.userId,
      date: params.date,
      status: params.status,
      notes: params.notes,
    );
  }
}

/// Parameters for marking attendance
class MarkAttendanceParams extends Equatable {
  final int userId;
  final DateTime date;
  final String status;
  final String? notes;

  const MarkAttendanceParams({
    required this.userId,
    required this.date,
    required this.status,
    this.notes,
  });

  @override
  List<Object?> get props => [userId, date, status, notes];
}
