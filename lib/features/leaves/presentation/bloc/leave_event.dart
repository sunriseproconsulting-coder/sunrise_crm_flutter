import 'package:equatable/equatable.dart';

import '../../domain/entities/leave.dart';

abstract class LeaveEvent extends Equatable {
  const LeaveEvent();

  @override
  List<Object?> get props => [];
}

class LoadLeaves extends LeaveEvent {
  final LeaveFilter? filter;

  const LoadLeaves({this.filter});

  @override
  List<Object?> get props => [filter];
}

class LoadMoreLeaves extends LeaveEvent {
  const LoadMoreLeaves();
}

class LoadTeamLeaves extends LeaveEvent {
  final LeaveFilter? filter;

  const LoadTeamLeaves({this.filter});

  @override
  List<Object?> get props => [filter];
}

class GetLeaveDetail extends LeaveEvent {
  final int leaveId;

  const GetLeaveDetail(this.leaveId);

  @override
  List<Object?> get props => [leaveId];
}

class ApplyLeaveEvent extends LeaveEvent {
  final String leaveType;
  final DateTime startDate;
  final DateTime endDate;
  final String reason;

  const ApplyLeaveEvent({
    required this.leaveType,
    required this.startDate,
    required this.endDate,
    required this.reason,
  });

  @override
  List<Object?> get props => [leaveType, startDate, endDate, reason];
}

class ApproveLeaveEvent extends LeaveEvent {
  final int leaveId;

  const ApproveLeaveEvent(this.leaveId);

  @override
  List<Object?> get props => [leaveId];
}

class RejectLeaveEvent extends LeaveEvent {
  final int leaveId;
  final String reason;

  const RejectLeaveEvent({
    required this.leaveId,
    required this.reason,
  });

  @override
  List<Object?> get props => [leaveId, reason];
}

class CancelLeaveEvent extends LeaveEvent {
  final int leaveId;

  const CancelLeaveEvent(this.leaveId);

  @override
  List<Object?> get props => [leaveId];
}

class LoadLeaveBalance extends LeaveEvent {
  const LoadLeaveBalance();
}

class LoadLeaveTypes extends LeaveEvent {
  const LoadLeaveTypes();
}

class RefreshLeaves extends LeaveEvent {
  const RefreshLeaves();
}
