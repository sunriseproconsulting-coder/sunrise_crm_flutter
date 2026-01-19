import 'package:equatable/equatable.dart';

import '../../domain/entities/leave.dart';

abstract class LeaveState extends Equatable {
  const LeaveState();

  @override
  List<Object?> get props => [];
}

class LeaveInitial extends LeaveState {}

class LeaveLoading extends LeaveState {}

class LeaveLoaded extends LeaveState {
  final List<Leave> leaves;
  final int currentPage;
  final bool hasMore;
  final LeaveFilter? currentFilter;
  final bool isTeamView;

  const LeaveLoaded({
    required this.leaves,
    this.currentPage = 1,
    this.hasMore = true,
    this.currentFilter,
    this.isTeamView = false,
  });

  @override
  List<Object?> get props => [leaves, currentPage, hasMore, currentFilter, isTeamView];

  LeaveLoaded copyWith({
    List<Leave>? leaves,
    int? currentPage,
    bool? hasMore,
    LeaveFilter? currentFilter,
    bool? isTeamView,
  }) {
    return LeaveLoaded(
      leaves: leaves ?? this.leaves,
      currentPage: currentPage ?? this.currentPage,
      hasMore: hasMore ?? this.hasMore,
      currentFilter: currentFilter ?? this.currentFilter,
      isTeamView: isTeamView ?? this.isTeamView,
    );
  }
}

class LeaveLoadingMore extends LeaveState {
  final List<Leave> currentLeaves;

  const LeaveLoadingMore({required this.currentLeaves});

  @override
  List<Object?> get props => [currentLeaves];
}

class LeaveDetailLoading extends LeaveState {}

class LeaveDetailLoaded extends LeaveState {
  final Leave leave;

  const LeaveDetailLoaded({required this.leave});

  @override
  List<Object?> get props => [leave];
}

class LeaveBalanceLoaded extends LeaveState {
  final List<LeaveBalance> balances;

  const LeaveBalanceLoaded({required this.balances});

  @override
  List<Object?> get props => [balances];
}

class LeaveTypesLoaded extends LeaveState {
  final List<LeaveType> types;

  const LeaveTypesLoaded({required this.types});

  @override
  List<Object?> get props => [types];
}

class LeaveOperationInProgress extends LeaveState {}

class LeaveOperationSuccess extends LeaveState {
  final String message;
  final Leave? leave;

  const LeaveOperationSuccess({
    required this.message,
    this.leave,
  });

  @override
  List<Object?> get props => [message, leave];
}

class LeaveError extends LeaveState {
  final String message;

  const LeaveError({required this.message});

  @override
  List<Object?> get props => [message];
}
