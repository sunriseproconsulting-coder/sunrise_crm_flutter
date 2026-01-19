import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';

import '../../../../services/startup_data_service.dart';
import '../../domain/entities/dashboard_stats.dart';
import '../../domain/usecases/get_dashboard_stats.dart';
import '../../domain/usecases/get_recent_activities.dart';

part 'dashboard_event.dart';
part 'dashboard_state.dart';

/// Dashboard BLoC
class DashboardBloc extends Bloc<DashboardEvent, DashboardState> {
  final GetDashboardStats getDashboardStats;
  final GetRecentActivities getRecentActivities;

  DashboardBloc({
    required this.getDashboardStats,
    required this.getRecentActivities,
  }) : super(DashboardInitial()) {
    on<DashboardLoadRequested>(_onLoadRequested);
    on<DashboardRefreshRequested>(_onRefreshRequested);
    on<DashboardLoadMoreActivities>(_onLoadMoreActivities);
  }

  Future<void> _onLoadRequested(
    DashboardLoadRequested event,
    Emitter<DashboardState> emit,
  ) async {
    final currentState = state;

    // If we have data, show it with refresh indicator (not full loading)
    if (currentState is DashboardLoaded) {
      emit(currentState.copyWith(isRefreshing: true));
    } else {
      // Only show full loading on first load
      emit(DashboardLoading());
    }

    // Check for cached startup data first (from /auth/startup endpoint)
    final startupService = StartupDataService();
    final cachedStats = startupService.getDashboardStats();
    final cachedActivities = startupService.getRecentActivities();

    if (cachedStats != null) {
      // Use cached data from startup - no API call needed!
      emit(DashboardLoaded(
        stats: cachedStats,
        recentActivities: cachedActivities ?? [],
        isRefreshing: false,
      ));
      return;
    }

    // No cached data - fetch from API
    // Fetch stats and activities in parallel
    final statsResult = await getDashboardStats();
    final activitiesResult = await getRecentActivities(limit: 10);

    DashboardStats? stats;
    List<RecentActivity> activities = [];
    String? error;

    statsResult.fold(
      (failure) => error = failure.message,
      (data) => stats = data,
    );

    activitiesResult.fold(
      (failure) => error ??= failure.message,
      (data) => activities = data,
    );

    if (stats != null) {
      emit(DashboardLoaded(
        stats: stats!,
        recentActivities: activities,
        isRefreshing: false,
      ));
    } else if (currentState is DashboardLoaded) {
      // On error, keep showing existing data
      emit(currentState.copyWith(isRefreshing: false));
    } else {
      emit(DashboardError(message: error ?? 'Failed to load dashboard'));
    }
  }

  Future<void> _onRefreshRequested(
    DashboardRefreshRequested event,
    Emitter<DashboardState> emit,
  ) async {
    final currentState = state;

    // Show refreshing indicator while keeping current data
    if (currentState is DashboardLoaded) {
      emit(DashboardLoaded(
        stats: currentState.stats,
        recentActivities: currentState.recentActivities,
        isRefreshing: true,
      ));
    }

    // Fetch fresh data
    final statsResult = await getDashboardStats.refresh();
    final activitiesResult = await getRecentActivities(limit: 10);

    DashboardStats? stats;
    List<RecentActivity> activities = [];

    statsResult.fold(
      (failure) {
        if (currentState is DashboardLoaded) {
          stats = currentState.stats;
        }
      },
      (data) => stats = data,
    );

    activitiesResult.fold(
      (failure) {
        if (currentState is DashboardLoaded) {
          activities = currentState.recentActivities;
        }
      },
      (data) => activities = data,
    );

    if (stats != null) {
      emit(DashboardLoaded(
        stats: stats!,
        recentActivities: activities,
        isRefreshing: false,
      ));
    }
  }

  Future<void> _onLoadMoreActivities(
    DashboardLoadMoreActivities event,
    Emitter<DashboardState> emit,
  ) async {
    final currentState = state;
    if (currentState is! DashboardLoaded) return;
    if (currentState.hasReachedMax) return;

    emit(currentState.copyWith(isLoadingMore: true));

    final result = await getRecentActivities(
      limit: 10,
      offset: currentState.recentActivities.length,
    );

    result.fold(
      (failure) {
        emit(currentState.copyWith(isLoadingMore: false));
      },
      (newActivities) {
        emit(currentState.copyWith(
          recentActivities: [...currentState.recentActivities, ...newActivities],
          hasReachedMax: newActivities.isEmpty || newActivities.length < 10,
          isLoadingMore: false,
        ));
      },
    );
  }
}
