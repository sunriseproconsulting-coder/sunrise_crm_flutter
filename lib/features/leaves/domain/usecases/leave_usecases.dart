import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../entities/leave.dart';
import '../repositories/leave_repository.dart';

/// Get leaves use case
class GetLeaves {
  final LeaveRepository repository;

  GetLeaves(this.repository);

  Future<Either<Failure, List<Leave>>> call({
    LeaveFilter? filter,
    int page = 1,
    int limit = 20,
  }) {
    return repository.getLeaves(filter: filter, page: page, limit: limit);
  }
}

/// Get team leaves use case
class GetTeamLeaves {
  final LeaveRepository repository;

  GetTeamLeaves(this.repository);

  Future<Either<Failure, List<Leave>>> call({
    LeaveFilter? filter,
    int page = 1,
    int limit = 20,
  }) {
    return repository.getTeamLeaves(filter: filter, page: page, limit: limit);
  }
}

/// Get leave by ID use case
class GetLeaveById {
  final LeaveRepository repository;

  GetLeaveById(this.repository);

  Future<Either<Failure, Leave>> call(int id) {
    return repository.getLeaveById(id);
  }
}

/// Apply leave use case
class ApplyLeave {
  final LeaveRepository repository;

  ApplyLeave(this.repository);

  Future<Either<Failure, Leave>> call({
    required String leaveType,
    required DateTime startDate,
    required DateTime endDate,
    required String reason,
  }) {
    return repository.applyLeave(
      leaveType: leaveType,
      startDate: startDate,
      endDate: endDate,
      reason: reason,
    );
  }
}

/// Approve leave use case
class ApproveLeave {
  final LeaveRepository repository;

  ApproveLeave(this.repository);

  Future<Either<Failure, Leave>> call(int leaveId) {
    return repository.approveLeave(leaveId);
  }
}

/// Reject leave use case
class RejectLeave {
  final LeaveRepository repository;

  RejectLeave(this.repository);

  Future<Either<Failure, Leave>> call({
    required int leaveId,
    required String reason,
  }) {
    return repository.rejectLeave(leaveId: leaveId, reason: reason);
  }
}

/// Cancel leave use case
class CancelLeave {
  final LeaveRepository repository;

  CancelLeave(this.repository);

  Future<Either<Failure, Leave>> call(int leaveId) {
    return repository.cancelLeave(leaveId);
  }
}

/// Get leave balance use case
class GetLeaveBalance {
  final LeaveRepository repository;

  GetLeaveBalance(this.repository);

  Future<Either<Failure, List<LeaveBalance>>> call() {
    return repository.getLeaveBalance();
  }
}

/// Get leave types use case
class GetLeaveTypes {
  final LeaveRepository repository;

  GetLeaveTypes(this.repository);

  Future<Either<Failure, List<LeaveType>>> call() {
    return repository.getLeaveTypes();
  }
}
