import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../entities/attendance.dart';

/// Repository interface for attendance
abstract class AttendanceRepository {
  /// Get today's attendance for current user
  Future<Either<Failure, Attendance?>> getTodayAttendance();

  /// Check in
  Future<Either<Failure, Attendance>> checkIn({
    required double latitude,
    required double longitude,
    String? address,
  });

  /// Check out
  Future<Either<Failure, Attendance>> checkOut({
    required double latitude,
    required double longitude,
    String? address,
  });

  /// Get attendance history for current user
  Future<Either<Failure, List<Attendance>>> getAttendanceHistory({
    required int month,
    required int year,
  });

  /// Get attendance summary for current user
  Future<Either<Failure, AttendanceSummary>> getAttendanceSummary({
    required int month,
    required int year,
  });

  /// Get team attendance (for managers)
  Future<Either<Failure, List<Attendance>>> getTeamAttendance({
    required DateTime date,
  });

  /// Get attendance by date for specific user
  Future<Either<Failure, Attendance?>> getAttendanceByDate({
    required int userId,
    required DateTime date,
  });

  /// Mark attendance (for admin)
  Future<Either<Failure, Attendance>> markAttendance({
    required int userId,
    required DateTime date,
    required String status,
    String? notes,
  });
}
