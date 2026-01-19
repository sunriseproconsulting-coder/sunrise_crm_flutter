import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../entities/leave.dart';

abstract class LeaveRepository {
  /// Get all leaves with optional filters
  Future<Either<Failure, List<Leave>>> getLeaves({
    LeaveFilter? filter,
    int page = 1,
    int limit = 20,
  });

  /// Get team leaves (for managers)
  Future<Either<Failure, List<Leave>>> getTeamLeaves({
    LeaveFilter? filter,
    int page = 1,
    int limit = 20,
  });

  /// Get a single leave by ID
  Future<Either<Failure, Leave>> getLeaveById(int id);

  /// Apply for leave
  Future<Either<Failure, Leave>> applyLeave({
    required String leaveType,
    required DateTime startDate,
    required DateTime endDate,
    required String reason,
  });

  /// Approve leave (for managers)
  Future<Either<Failure, Leave>> approveLeave(int leaveId);

  /// Reject leave (for managers)
  Future<Either<Failure, Leave>> rejectLeave({
    required int leaveId,
    required String reason,
  });

  /// Cancel leave
  Future<Either<Failure, Leave>> cancelLeave(int leaveId);

  /// Get leave balance
  Future<Either<Failure, List<LeaveBalance>>> getLeaveBalance();

  /// Get leave types
  Future<Either<Failure, List<LeaveType>>> getLeaveTypes();
}
