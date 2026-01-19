import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/activity.dart';
import '../../domain/usecases/activity_usecases.dart';
import 'activity_event.dart';
import 'activity_state.dart';

class ActivityBloc extends Bloc<ActivityEvent, ActivityState> {
  final GetActivities getActivities;
  final GetLeadActivities getLeadActivities;
  final GetTodayActivities getTodayActivities;
  final LogCall logCall;
  final LogWhatsApp logWhatsApp;
  final LogSms logSms;
  final LogEmail logEmail;
  final LogSiteVisit logSiteVisit;
  final LogMeeting logMeeting;
  final LogNote logNote;
  final DeleteActivity deleteActivity;

  static const int _pageLimit = 20;

  ActivityBloc({
    required this.getActivities,
    required this.getLeadActivities,
    required this.getTodayActivities,
    required this.logCall,
    required this.logWhatsApp,
    required this.logSms,
    required this.logEmail,
    required this.logSiteVisit,
    required this.logMeeting,
    required this.logNote,
    required this.deleteActivity,
  }) : super(const ActivityInitial()) {
    on<LoadActivities>(_onLoadActivities);
    on<LoadMoreActivities>(_onLoadMoreActivities);
    on<RefreshActivities>(_onRefreshActivities);
    on<LoadLeadActivities>(_onLoadLeadActivities);
    on<LoadTodayActivities>(_onLoadTodayActivities);
    on<LogCallActivity>(_onLogCall);
    on<LogWhatsAppActivity>(_onLogWhatsApp);
    on<LogSmsActivity>(_onLogSms);
    on<LogEmailActivity>(_onLogEmail);
    on<LogSiteVisitActivity>(_onLogSiteVisit);
    on<LogMeetingActivity>(_onLogMeeting);
    on<LogNoteActivity>(_onLogNote);
    on<DeleteActivityEvent>(_onDeleteActivity);
  }

  Future<void> _onLoadActivities(
    LoadActivities event,
    Emitter<ActivityState> emit,
  ) async {
    final currentState = state;

    // If already have data, show it with subtle refresh indicator (not full loading)
    if (currentState is ActivityLoaded && !event.refresh) {
      // Keep showing existing data with refresh indicator
      emit(currentState.copyWith(isRefreshing: true));
    } else if (currentState is ActivityLoaded && event.refresh) {
      // On explicit refresh, show data with refresh indicator
      emit(currentState.copyWith(isRefreshing: true));
    } else {
      // Only show full loading on first load (no data yet)
      emit(const ActivityLoading());
    }

    final result = await getActivities(GetActivitiesParams(
      page: event.page,
      limit: _pageLimit,
      filter: event.filter,
    ));

    result.fold(
      (failure) {
        // If we had data, keep showing it (graceful degradation)
        if (currentState is ActivityLoaded) {
          emit(currentState.copyWith(isRefreshing: false));
        } else {
          emit(ActivityError(message: failure.message));
        }
      },
      (activities) => emit(ActivityLoaded(
        activities: activities,
        currentPage: event.page,
        hasMore: activities.length >= _pageLimit,
        filter: event.filter,
        isRefreshing: false,
      )),
    );
  }

  Future<void> _onLoadMoreActivities(
    LoadMoreActivities event,
    Emitter<ActivityState> emit,
  ) async {
    final currentState = state;
    if (currentState is! ActivityLoaded || !currentState.hasMore) return;

    emit(ActivityLoadingMore(
      currentActivities: currentState.activities,
      filter: currentState.filter,
    ));

    final nextPage = currentState.currentPage + 1;
    final result = await getActivities(GetActivitiesParams(
      page: nextPage,
      limit: _pageLimit,
      filter: currentState.filter,
    ));

    result.fold(
      (failure) => emit(ActivityError(
        message: failure.message,
        previousActivities: currentState.activities,
      )),
      (newActivities) => emit(ActivityLoaded(
        activities: [...currentState.activities, ...newActivities],
        currentPage: nextPage,
        hasMore: newActivities.length >= _pageLimit,
        filter: currentState.filter,
      )),
    );
  }

  Future<void> _onRefreshActivities(
    RefreshActivities event,
    Emitter<ActivityState> emit,
  ) async {
    final currentState = state;
    ActivityFilter? filter;
    if (currentState is ActivityLoaded) {
      filter = currentState.filter;
    }

    add(LoadActivities(page: 1, filter: filter, refresh: true));
  }

  Future<void> _onLoadLeadActivities(
    LoadLeadActivities event,
    Emitter<ActivityState> emit,
  ) async {
    emit(const ActivityLoading());

    final result = await getLeadActivities(event.leadId);

    result.fold(
      (failure) => emit(ActivityError(message: failure.message)),
      (activities) => emit(LeadActivityLoaded(
        leadId: event.leadId,
        activities: activities,
      )),
    );
  }

  Future<void> _onLoadTodayActivities(
    LoadTodayActivities event,
    Emitter<ActivityState> emit,
  ) async {
    emit(const ActivityLoading());

    final result = await getTodayActivities();

    result.fold(
      (failure) => emit(ActivityError(message: failure.message)),
      (activities) => emit(TodayActivityLoaded(activities)),
    );
  }

  Future<void> _onLogCall(
    LogCallActivity event,
    Emitter<ActivityState> emit,
  ) async {
    emit(const ActivityOperationInProgress('Logging call...'));

    final result = await logCall(LogCallParams(
      leadId: event.leadId,
      duration: event.duration,
      outcome: event.outcome,
      notes: event.notes,
    ));

    result.fold(
      (failure) => emit(ActivityError(message: failure.message)),
      (activity) => emit(ActivityOperationSuccess(
        message: 'Call logged successfully',
        activity: activity,
      )),
    );
  }

  Future<void> _onLogWhatsApp(
    LogWhatsAppActivity event,
    Emitter<ActivityState> emit,
  ) async {
    emit(const ActivityOperationInProgress('Logging WhatsApp...'));

    final result = await logWhatsApp(
      leadId: event.leadId,
      notes: event.notes,
    );

    result.fold(
      (failure) => emit(ActivityError(message: failure.message)),
      (activity) => emit(ActivityOperationSuccess(
        message: 'WhatsApp logged successfully',
        activity: activity,
      )),
    );
  }

  Future<void> _onLogSms(
    LogSmsActivity event,
    Emitter<ActivityState> emit,
  ) async {
    emit(const ActivityOperationInProgress('Logging SMS...'));

    final result = await logSms(
      leadId: event.leadId,
      notes: event.notes,
    );

    result.fold(
      (failure) => emit(ActivityError(message: failure.message)),
      (activity) => emit(ActivityOperationSuccess(
        message: 'SMS logged successfully',
        activity: activity,
      )),
    );
  }

  Future<void> _onLogEmail(
    LogEmailActivity event,
    Emitter<ActivityState> emit,
  ) async {
    emit(const ActivityOperationInProgress('Logging email...'));

    final result = await logEmail(
      leadId: event.leadId,
      notes: event.notes,
    );

    result.fold(
      (failure) => emit(ActivityError(message: failure.message)),
      (activity) => emit(ActivityOperationSuccess(
        message: 'Email logged successfully',
        activity: activity,
      )),
    );
  }

  Future<void> _onLogSiteVisit(
    LogSiteVisitActivity event,
    Emitter<ActivityState> emit,
  ) async {
    emit(const ActivityOperationInProgress('Logging site visit...'));

    final result = await logSiteVisit(LogSiteVisitParams(
      leadId: event.leadId,
      notes: event.notes,
      location: event.location,
      latitude: event.latitude,
      longitude: event.longitude,
      images: event.images,
    ));

    result.fold(
      (failure) => emit(ActivityError(message: failure.message)),
      (activity) => emit(ActivityOperationSuccess(
        message: 'Site visit logged successfully',
        activity: activity,
      )),
    );
  }

  Future<void> _onLogMeeting(
    LogMeetingActivity event,
    Emitter<ActivityState> emit,
  ) async {
    emit(const ActivityOperationInProgress('Logging meeting...'));

    final result = await logMeeting(
      leadId: event.leadId,
      notes: event.notes,
      location: event.location,
    );

    result.fold(
      (failure) => emit(ActivityError(message: failure.message)),
      (activity) => emit(ActivityOperationSuccess(
        message: 'Meeting logged successfully',
        activity: activity,
      )),
    );
  }

  Future<void> _onLogNote(
    LogNoteActivity event,
    Emitter<ActivityState> emit,
  ) async {
    emit(const ActivityOperationInProgress('Adding note...'));

    final result = await logNote(
      leadId: event.leadId,
      notes: event.notes,
    );

    result.fold(
      (failure) => emit(ActivityError(message: failure.message)),
      (activity) => emit(ActivityOperationSuccess(
        message: 'Note added successfully',
        activity: activity,
      )),
    );
  }

  Future<void> _onDeleteActivity(
    DeleteActivityEvent event,
    Emitter<ActivityState> emit,
  ) async {
    emit(const ActivityOperationInProgress('Deleting activity...'));

    final result = await deleteActivity(event.id);

    result.fold(
      (failure) => emit(ActivityError(message: failure.message)),
      (_) => emit(const ActivityOperationSuccess(
        message: 'Activity deleted successfully',
      )),
    );
  }
}
