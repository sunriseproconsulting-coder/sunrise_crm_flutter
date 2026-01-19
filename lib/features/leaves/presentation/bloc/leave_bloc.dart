import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/leave.dart';
import '../../domain/usecases/leave_usecases.dart';
import 'leave_event.dart';
import 'leave_state.dart';

class LeaveBloc extends Bloc<LeaveEvent, LeaveState> {
  final GetLeaves getLeaves;
  final GetTeamLeaves getTeamLeaves;
  final GetLeaveById getLeaveById;
  final ApplyLeave applyLeave;
  final ApproveLeave approveLeave;
  final RejectLeave rejectLeave;
  final CancelLeave cancelLeave;
  final GetLeaveBalance getLeaveBalance;
  final GetLeaveTypes getLeaveTypes;

  LeaveFilter? _currentFilter;
  int _currentPage = 1;
  bool _isTeamView = false;

  LeaveBloc({
    required this.getLeaves,
    required this.getTeamLeaves,
    required this.getLeaveById,
    required this.applyLeave,
    required this.approveLeave,
    required this.rejectLeave,
    required this.cancelLeave,
    required this.getLeaveBalance,
    required this.getLeaveTypes,
  }) : super(LeaveInitial()) {
    on<LoadLeaves>(_onLoadLeaves);
    on<LoadMoreLeaves>(_onLoadMoreLeaves);
    on<LoadTeamLeaves>(_onLoadTeamLeaves);
    on<GetLeaveDetail>(_onGetLeaveDetail);
    on<ApplyLeaveEvent>(_onApplyLeave);
    on<ApproveLeaveEvent>(_onApproveLeave);
    on<RejectLeaveEvent>(_onRejectLeave);
    on<CancelLeaveEvent>(_onCancelLeave);
    on<LoadLeaveBalance>(_onLoadLeaveBalance);
    on<LoadLeaveTypes>(_onLoadLeaveTypes);
    on<RefreshLeaves>(_onRefreshLeaves);
  }

  Future<void> _onLoadLeaves(
    LoadLeaves event,
    Emitter<LeaveState> emit,
  ) async {
    emit(LeaveLoading());
    _currentFilter = event.filter;
    _currentPage = 1;
    _isTeamView = false;

    final result = await getLeaves(filter: event.filter, page: 1);

    result.fold(
      (failure) => emit(LeaveError(message: failure.message)),
      (leaves) => emit(LeaveLoaded(
        leaves: leaves,
        currentPage: 1,
        hasMore: leaves.length >= 20,
        currentFilter: event.filter,
        isTeamView: false,
      )),
    );
  }

  Future<void> _onLoadMoreLeaves(
    LoadMoreLeaves event,
    Emitter<LeaveState> emit,
  ) async {
    final currentState = state;
    if (currentState is! LeaveLoaded || !currentState.hasMore) return;

    emit(LeaveLoadingMore(currentLeaves: currentState.leaves));

    final nextPage = currentState.currentPage + 1;
    final result = _isTeamView
        ? await getTeamLeaves(filter: _currentFilter, page: nextPage)
        : await getLeaves(filter: _currentFilter, page: nextPage);

    result.fold(
      (failure) => emit(currentState),
      (newLeaves) {
        if (newLeaves.isEmpty) {
          emit(currentState.copyWith(hasMore: false));
        } else {
          emit(LeaveLoaded(
            leaves: [...currentState.leaves, ...newLeaves],
            currentPage: nextPage,
            hasMore: newLeaves.length >= 20,
            currentFilter: _currentFilter,
            isTeamView: _isTeamView,
          ));
        }
      },
    );
  }

  Future<void> _onLoadTeamLeaves(
    LoadTeamLeaves event,
    Emitter<LeaveState> emit,
  ) async {
    emit(LeaveLoading());
    _currentFilter = event.filter;
    _currentPage = 1;
    _isTeamView = true;

    final result = await getTeamLeaves(filter: event.filter, page: 1);

    result.fold(
      (failure) => emit(LeaveError(message: failure.message)),
      (leaves) => emit(LeaveLoaded(
        leaves: leaves,
        currentPage: 1,
        hasMore: leaves.length >= 20,
        currentFilter: event.filter,
        isTeamView: true,
      )),
    );
  }

  Future<void> _onGetLeaveDetail(
    GetLeaveDetail event,
    Emitter<LeaveState> emit,
  ) async {
    emit(LeaveDetailLoading());

    final result = await getLeaveById(event.leaveId);

    result.fold(
      (failure) => emit(LeaveError(message: failure.message)),
      (leave) => emit(LeaveDetailLoaded(leave: leave)),
    );
  }

  Future<void> _onApplyLeave(
    ApplyLeaveEvent event,
    Emitter<LeaveState> emit,
  ) async {
    emit(LeaveOperationInProgress());

    final result = await applyLeave(
      leaveType: event.leaveType,
      startDate: event.startDate,
      endDate: event.endDate,
      reason: event.reason,
    );

    result.fold(
      (failure) => emit(LeaveError(message: failure.message)),
      (leave) {
        emit(LeaveOperationSuccess(
          message: 'Leave application submitted successfully',
          leave: leave,
        ));
        add(const LoadLeaves());
      },
    );
  }

  Future<void> _onApproveLeave(
    ApproveLeaveEvent event,
    Emitter<LeaveState> emit,
  ) async {
    emit(LeaveOperationInProgress());

    final result = await approveLeave(event.leaveId);

    result.fold(
      (failure) => emit(LeaveError(message: failure.message)),
      (leave) {
        emit(LeaveOperationSuccess(
          message: 'Leave approved successfully',
          leave: leave,
        ));
        if (_isTeamView) {
          add(LoadTeamLeaves(filter: _currentFilter));
        } else {
          add(LoadLeaves(filter: _currentFilter));
        }
      },
    );
  }

  Future<void> _onRejectLeave(
    RejectLeaveEvent event,
    Emitter<LeaveState> emit,
  ) async {
    emit(LeaveOperationInProgress());

    final result = await rejectLeave(
      leaveId: event.leaveId,
      reason: event.reason,
    );

    result.fold(
      (failure) => emit(LeaveError(message: failure.message)),
      (leave) {
        emit(LeaveOperationSuccess(
          message: 'Leave rejected',
          leave: leave,
        ));
        if (_isTeamView) {
          add(LoadTeamLeaves(filter: _currentFilter));
        } else {
          add(LoadLeaves(filter: _currentFilter));
        }
      },
    );
  }

  Future<void> _onCancelLeave(
    CancelLeaveEvent event,
    Emitter<LeaveState> emit,
  ) async {
    emit(LeaveOperationInProgress());

    final result = await cancelLeave(event.leaveId);

    result.fold(
      (failure) => emit(LeaveError(message: failure.message)),
      (leave) {
        emit(LeaveOperationSuccess(
          message: 'Leave cancelled successfully',
          leave: leave,
        ));
        add(const LoadLeaves());
      },
    );
  }

  Future<void> _onLoadLeaveBalance(
    LoadLeaveBalance event,
    Emitter<LeaveState> emit,
  ) async {
    emit(LeaveLoading());

    final result = await getLeaveBalance();

    result.fold(
      (failure) => emit(LeaveError(message: failure.message)),
      (balances) => emit(LeaveBalanceLoaded(balances: balances)),
    );
  }

  Future<void> _onLoadLeaveTypes(
    LoadLeaveTypes event,
    Emitter<LeaveState> emit,
  ) async {
    final result = await getLeaveTypes();

    result.fold(
      (failure) => emit(LeaveError(message: failure.message)),
      (types) => emit(LeaveTypesLoaded(types: types)),
    );
  }

  Future<void> _onRefreshLeaves(
    RefreshLeaves event,
    Emitter<LeaveState> emit,
  ) async {
    if (_isTeamView) {
      add(LoadTeamLeaves(filter: _currentFilter));
    } else {
      add(LoadLeaves(filter: _currentFilter));
    }
  }
}
