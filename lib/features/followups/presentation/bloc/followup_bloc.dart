import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/followup.dart';
import '../../domain/usecases/followup_usecases.dart';
import 'followup_event.dart';
import 'followup_state.dart';

class FollowupBloc extends Bloc<FollowupEvent, FollowupState> {
  final GetFollowups getFollowups;
  final GetTodayFollowups getTodayFollowups;
  final GetOverdueFollowups getOverdueFollowups;
  final GetUpcomingFollowups getUpcomingFollowups;
  final GetLeadFollowups getLeadFollowups;
  final GetFollowupCounts getFollowupCounts;
  final CreateFollowup createFollowup;
  final UpdateFollowup updateFollowup;
  final CompleteFollowup completeFollowup;
  final CancelFollowup cancelFollowup;
  final SnoozeFollowup snoozeFollowup;
  final DeleteFollowup deleteFollowup;

  // Track current filter state for pagination
  String? _currentStatus;
  String? _currentType;
  String? _currentPriority;
  int _currentPage = 1;
  List<Followup> _allFollowups = [];
  Map<String, int>? _counts;

  FollowupBloc({
    required this.getFollowups,
    required this.getTodayFollowups,
    required this.getOverdueFollowups,
    required this.getUpcomingFollowups,
    required this.getLeadFollowups,
    required this.getFollowupCounts,
    required this.createFollowup,
    required this.updateFollowup,
    required this.completeFollowup,
    required this.cancelFollowup,
    required this.snoozeFollowup,
    required this.deleteFollowup,
  }) : super(const FollowupInitial()) {
    on<LoadFollowups>(_onLoadFollowups);
    on<LoadMoreFollowups>(_onLoadMoreFollowups);
    on<LoadTodayFollowups>(_onLoadTodayFollowups);
    on<LoadOverdueFollowups>(_onLoadOverdueFollowups);
    on<LoadUpcomingFollowups>(_onLoadUpcomingFollowups);
    on<LoadLeadFollowups>(_onLoadLeadFollowups);
    on<LoadFollowupCounts>(_onLoadFollowupCounts);
    on<CreateFollowupEvent>(_onCreateFollowup);
    on<UpdateFollowupEvent>(_onUpdateFollowup);
    on<CompleteFollowupEvent>(_onCompleteFollowup);
    on<CancelFollowupEvent>(_onCancelFollowup);
    on<SnoozeFollowupEvent>(_onSnoozeFollowup);
    on<DeleteFollowupEvent>(_onDeleteFollowup);
    on<RefreshFollowups>(_onRefreshFollowups);
    on<ClearFollowupError>(_onClearError);
  }

  Future<void> _onLoadFollowups(
    LoadFollowups event,
    Emitter<FollowupState> emit,
  ) async {
    final currentState = state;

    // If already have data, show it with subtle refresh indicator (not full loading)
    if (currentState is FollowupsLoaded && !event.refresh) {
      // Keep showing existing data with refresh indicator
      emit(currentState.copyWith(isRefreshing: true));
    } else if (currentState is FollowupsLoaded && event.refresh) {
      // On explicit refresh, show data with refresh indicator
      emit(currentState.copyWith(isRefreshing: true));
    } else {
      // Only show full loading on first load (no data yet)
      emit(const FollowupLoading());
    }

    // Reset pagination on new load
    _currentPage = event.page;
    _currentStatus = event.status;
    _currentType = event.type;
    _currentPriority = event.priority;
    _allFollowups = [];

    final filter = FollowupFilter(
      status: event.status,
      type: event.type,
      priority: event.priority,
    );

    final result = await getFollowups(GetFollowupsParams(
      page: event.page,
      filter: filter,
    ));

    result.fold(
      (failure) {
        // If we had data, keep showing it (graceful degradation)
        if (currentState is FollowupsLoaded) {
          emit(currentState.copyWith(isRefreshing: false));
        } else {
          emit(FollowupError(failure.message));
        }
      },
      (followups) {
        _allFollowups = followups;
        emit(FollowupsLoaded(
          followups: followups,
          currentPage: event.page,
          hasMore: followups.length >= 20,
          counts: _counts,
          isRefreshing: false,
        ));
      },
    );
  }

  Future<void> _onLoadMoreFollowups(
    LoadMoreFollowups event,
    Emitter<FollowupState> emit,
  ) async {
    final currentState = state;
    if (currentState is! FollowupsLoaded || currentState.isLoadingMore || !currentState.hasMore) {
      return;
    }

    emit(currentState.copyWith(isLoadingMore: true));

    final filter = FollowupFilter(
      status: _currentStatus,
      type: _currentType,
      priority: _currentPriority,
    );

    final result = await getFollowups(GetFollowupsParams(
      page: _currentPage + 1,
      filter: filter,
    ));

    result.fold(
      (failure) => emit(currentState.copyWith(isLoadingMore: false)),
      (followups) {
        _currentPage++;
        _allFollowups = [..._allFollowups, ...followups];
        emit(FollowupsLoaded(
          followups: _allFollowups,
          currentPage: _currentPage,
          hasMore: followups.length >= 20,
          isLoadingMore: false,
          counts: _counts,
        ));
      },
    );
  }

  Future<void> _onLoadTodayFollowups(
    LoadTodayFollowups event,
    Emitter<FollowupState> emit,
  ) async {
    emit(const FollowupLoading());

    final result = await getTodayFollowups();

    result.fold(
      (failure) => emit(FollowupError(failure.message)),
      (followups) => emit(TodayFollowupsLoaded(
        followups: followups,
        counts: _counts,
      )),
    );
  }

  Future<void> _onLoadOverdueFollowups(
    LoadOverdueFollowups event,
    Emitter<FollowupState> emit,
  ) async {
    emit(const FollowupLoading());

    final result = await getOverdueFollowups();

    result.fold(
      (failure) => emit(FollowupError(failure.message)),
      (followups) => emit(OverdueFollowupsLoaded(
        followups: followups,
        counts: _counts,
      )),
    );
  }

  Future<void> _onLoadUpcomingFollowups(
    LoadUpcomingFollowups event,
    Emitter<FollowupState> emit,
  ) async {
    emit(const FollowupLoading());

    final result = await getUpcomingFollowups();

    result.fold(
      (failure) => emit(FollowupError(failure.message)),
      (followups) => emit(UpcomingFollowupsLoaded(
        followups: followups,
        counts: _counts,
      )),
    );
  }

  Future<void> _onLoadLeadFollowups(
    LoadLeadFollowups event,
    Emitter<FollowupState> emit,
  ) async {
    emit(const FollowupLoading());

    final result = await getLeadFollowups(event.leadId);

    result.fold(
      (failure) => emit(FollowupError(failure.message)),
      (followups) => emit(LeadFollowupsLoaded(
        leadId: event.leadId,
        followups: followups,
      )),
    );
  }

  Future<void> _onLoadFollowupCounts(
    LoadFollowupCounts event,
    Emitter<FollowupState> emit,
  ) async {
    final result = await getFollowupCounts();

    result.fold(
      (failure) => null, // Silently fail for counts
      (counts) {
        _counts = counts;
        emit(FollowupCountsLoaded(counts));
      },
    );
  }

  Future<void> _onCreateFollowup(
    CreateFollowupEvent event,
    Emitter<FollowupState> emit,
  ) async {
    emit(const FollowupOperationInProgress('Creating follow-up...'));

    final result = await createFollowup(CreateFollowupParams(
      leadId: event.leadId,
      scheduledAt: event.scheduledAt,
      type: event.type,
      priority: event.priority,
      notes: event.notes,
    ));

    result.fold(
      (failure) => emit(FollowupError(failure.message)),
      (followup) => emit(FollowupCreated(followup)),
    );
  }

  Future<void> _onUpdateFollowup(
    UpdateFollowupEvent event,
    Emitter<FollowupState> emit,
  ) async {
    emit(const FollowupOperationInProgress('Updating follow-up...'));

    final result = await updateFollowup(UpdateFollowupParams(
      id: event.id,
      scheduledAt: event.scheduledAt,
      type: event.type,
      priority: event.priority,
      notes: event.notes,
    ));

    result.fold(
      (failure) => emit(FollowupError(failure.message)),
      (followup) => emit(FollowupUpdated(followup)),
    );
  }

  Future<void> _onCompleteFollowup(
    CompleteFollowupEvent event,
    Emitter<FollowupState> emit,
  ) async {
    emit(const FollowupOperationInProgress('Completing follow-up...'));

    final result = await completeFollowup(
      id: event.id,
      completionNotes: event.completionNotes,
    );

    result.fold(
      (failure) => emit(FollowupError(failure.message)),
      (followup) => emit(FollowupCompleted(followup)),
    );
  }

  Future<void> _onCancelFollowup(
    CancelFollowupEvent event,
    Emitter<FollowupState> emit,
  ) async {
    emit(const FollowupOperationInProgress('Cancelling follow-up...'));

    final result = await cancelFollowup(event.id);

    result.fold(
      (failure) => emit(FollowupError(failure.message)),
      (followup) => emit(FollowupCancelled(followup)),
    );
  }

  Future<void> _onSnoozeFollowup(
    SnoozeFollowupEvent event,
    Emitter<FollowupState> emit,
  ) async {
    emit(const FollowupOperationInProgress('Snoozing follow-up...'));

    final result = await snoozeFollowup(
      id: event.id,
      snoozeUntil: event.snoozeUntil,
    );

    result.fold(
      (failure) => emit(FollowupError(failure.message)),
      (followup) => emit(FollowupSnoozed(followup)),
    );
  }

  Future<void> _onDeleteFollowup(
    DeleteFollowupEvent event,
    Emitter<FollowupState> emit,
  ) async {
    emit(const FollowupOperationInProgress('Deleting follow-up...'));

    final result = await deleteFollowup(event.id);

    result.fold(
      (failure) => emit(FollowupError(failure.message)),
      (_) => emit(FollowupDeleted(event.id)),
    );
  }

  Future<void> _onRefreshFollowups(
    RefreshFollowups event,
    Emitter<FollowupState> emit,
  ) async {
    // Reload with current filters
    add(LoadFollowups(
      page: 1,
      status: _currentStatus,
      type: _currentType,
      priority: _currentPriority,
      refresh: true,
    ));
  }

  void _onClearError(
    ClearFollowupError event,
    Emitter<FollowupState> emit,
  ) {
    emit(const FollowupInitial());
  }
}
